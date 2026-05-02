import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/provider.dart';
import '../models/transaction.dart' as tx;

// ─────────────────────────────────────────────────────────────────────
// SMART SCAN SHEET — Real camera + OCR
// ─────────────────────────────────────────────────────────────────────
// ─── Model hasil parse struk ───────────────────────────────────────────
class _ReceiptResult {
  final double totalBelanja;   // jumlah yang benar-benar dibayar (pengeluaran)
  final double uangBayar;      // uang yang diberikan ke kasir
  final double kembalian;      // kembalian (BUKAN pengeluaran)
  final List<_ReceiptItem> items;
  final String category;       // 'Food' atau 'Shopping'
  final String description;    // nama-nama item

  const _ReceiptResult({
    required this.totalBelanja,
    required this.uangBayar,
    required this.kembalian,
    required this.items,
    required this.category,
    required this.description,
  });
}

class _ReceiptItem {
  final String name;
  final double price;
  const _ReceiptItem(this.name, this.price);
}

// ─── Parser logika OCR struk ────────────────────────────────────────────
class _ReceiptParser {
  static final _totalKw  = RegExp(r'\btotal\b|\bsubtotal\b|\bjumlah\b', caseSensitive: false);
  static final _bayarKw  = RegExp(r'\btunai\b|\bcash\b|\bbayar\b|\bpayment\b|\btender\b', caseSensitive: false);
  static final _kembalKw = RegExp(r'\bkembali\b|\bchange\b|\bkembalian\b', caseSensitive: false);
  // Pola baris qty: "2 x 31000= 62.000"
  static final _qtyRe    = RegExp(r'^\d+\s*[xX×]\s*[\d.,]');
  // Angka berformat ribuan (62.000) atau tanpa format (62000) atau dengan spasi (62 000)
  static final _numRe    = RegExp(r'\d{1,3}(?:[., ]\d{3})+|\d+');
  // Kata satuan pada baris nama item
  static final _unitRe   = RegExp(
    r'\b(KARTON|KTN|PCS|LUSIN|DUS|BOX|BTL|BOTOL|KG|GR|LTR|EA|UNIT|SACHET|PACK|BKS)\b',
    caseSensitive: false,
  );
  // Kata header/footer struk yang bukan nama item
  static final _headerRe = RegExp(
    r'jl |telp|fax|ksr|pel:|sal:|no\.|admin|umum|mart|mary|setia|toko|raya|barang|dibeli|dikembalikan|perjanjian|kembali|tunai|total',
    caseSensitive: false,
  );
  static final _foodKw   = RegExp(
    r'nasi|mie|ayam|soto|bakso|sate|rendang|kopi|teh|susu|jus|soda|fanta|'
    r'cola|sprite|indomie|pucuk|snack|keripik|biskuit|wafer|coklat|permen|'
    r'es |ice|makan|food|resto|warung|cafe|bakery|minuman|air putih',
    caseSensitive: false,
  );

  static double _parseNum(String s) =>
      double.tryParse(s.replaceAll(RegExp(r'[., ]'), '')) ?? 0;

  static double _findValue(String text, RegExp kw) {
    double best = 0;
    for (final m in kw.allMatches(text)) {
      final after = text.substring(m.end);
      // Batasi pencarian hanya di teks yang dekat (maks 3 baris ke depan)
      final searchArea = after.split('\n').take(3).join('\n');
      final numMatch = _numRe.firstMatch(searchArea);
      if (numMatch != null && numMatch.start <= 50) {
        final v = _parseNum(numMatch.group(0)!);
        if (v > best && v < 100000000) best = v;
      }
    }
    return best;
  }

  static double _extractLast(String line) {
    final all = _numRe.allMatches(line).toList();
    return all.isEmpty ? 0 : _parseNum(all.last.group(0)!);
  }

  static _ReceiptResult parse(String rawText) {
    // 1. Ekstrak Total, Bayar, Kembalian dengan mencari angka pertama di baris yang sama/terdekat
    double totalBelanja = _findValue(rawText, _totalKw);
    double uangBayar    = _findValue(rawText, _bayarKw);
    double kembalian    = _findValue(rawText, _kembalKw);

    // 2. Fallback Super Tangguh: Mathematical Verification (Bayar - Total = Kembali)
    List<double> allNumbers = [];
    for (final m in _numRe.allMatches(rawText)) {
      final val = _parseNum(m.group(0)!);
      if (val >= 500 && val <= 100000000) {
        allNumbers.add(val);
      }
    }

    double mathTotal = 0, mathBayar = 0, mathKembali = 0;
    for (int b = 0; b < allNumbers.length; b++) {
      for (int t = 0; t < allNumbers.length; t++) {
        if (b == t) continue;
        final bayar = allNumbers[b];
        final total = allNumbers[t];
        if (bayar <= total) continue;
        
        final diff = bayar - total;
        if (allNumbers.contains(diff)) {
          // Hindari kombinasi palsu (seperti 120.000 - 60.000 = 60.000 dari subtotal 2 item)
          if (diff == total && allNumbers.length > 3) continue;

          // Pilih total terbesar jika ada beberapa kombinasi (misal Subtotal vs Total)
          if (total > mathTotal) {
            mathTotal = total;
            mathBayar = bayar;
            mathKembali = diff;
          }
        }
      }
    }

    // Gunakan Math Logic JIKA:
    // 1. Keyword gagal menemukan totalBelanja (0)
    // 2. ATAU Math Logic memverifikasi total yang sama (mathTotal == totalBelanja) atau menemukan total yang lebih besar (mathTotal > totalBelanja)
    // 3. ATAU keyword gagal menemukan uang bayar (0)
    if (mathTotal > 0 && mathBayar > 0) {
      if (totalBelanja == 0 || mathTotal >= totalBelanja || uangBayar == 0) {
        totalBelanja = mathTotal;
        uangBayar = mathBayar;
        kembalian = mathKembali;
      }
    }

    // Jika tetap 0, gunakan angka terbesar sebagai total
    if (totalBelanja == 0 && allNumbers.isNotEmpty) {
      double maxRemaining = 0;
      for (final val in allNumbers) {
        if (val == uangBayar || val == kembalian) continue;
        if (val > maxRemaining) maxRemaining = val;
      }
      if (maxRemaining > 0) totalBelanja = maxRemaining;
    }

    // 3. Ekstrak Item dan Kategori Makanan
    final lines = rawText.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    final List<_ReceiptItem> items = [];
    bool hasFood = false;
    String? pendingName;

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      final lower = line.toLowerCase();

      if (_kembalKw.hasMatch(lower) || _bayarKw.hasMatch(lower) || _totalKw.hasMatch(lower)) {
        pendingName = null;
        continue;
      }

      // Coba temukan makanan walau struk berantakan (nama makanan terpisah dari harga)
      final clean = line.replaceAll(_unitRe, '').trim();
      if (clean.length >= 2 && RegExp(r'[a-zA-Z]').hasMatch(clean) && !_headerRe.hasMatch(lower)) {
        if (_foodKw.hasMatch(clean.toLowerCase())) {
          hasFood = true;
          // Cari angka terdekat di baris-baris setelahnya
          double price = 0;
          for (int j = i + 1; j < i + 5 && j < lines.length; j++) {
             final nums = _numRe.allMatches(lines[j]);
             if (nums.isNotEmpty) {
                final v = _parseNum(nums.last.group(0)!);
                if (v >= 500 && v <= totalBelanja && v != totalBelanja && v != uangBayar) {
                   price = v;
                   break;
                }
             }
          }
          items.add(_ReceiptItem(clean, price));
          continue; // Langsung ke baris berikutnya
        }
      }

      // Logika normal jika item dan harga sebaris (fallback)
      if (_qtyRe.hasMatch(line)) {
        final subtotal = _extractLast(line);
        if (subtotal >= 500 && pendingName != null) {
          items.add(_ReceiptItem(pendingName, subtotal));
        }
        pendingName = null;
        continue;
      }

      final nums = _numRe.allMatches(line).toList();
      if (nums.isEmpty) {
        final clean = line.replaceAll(_unitRe, '').trim();
        if (clean.length >= 2 && RegExp(r'[a-zA-Z]').hasMatch(clean) && !_headerRe.hasMatch(lower)) {
          pendingName = clean;
        } else {
          pendingName = null;
        }
        continue;
      }

      final lastVal = _parseNum(nums.last.group(0)!);
      if (lastVal >= 500 && lastVal <= 5000000) {
        final nameRaw = line.substring(0, nums.last.start)
            .replaceAll(_unitRe, '')
            .replaceAll(RegExp(r'[^a-zA-Z0-9\s\-\/]'), '')
            .trim();
        if (nameRaw.length >= 2 && RegExp(r'[a-zA-Z]{2,}').hasMatch(nameRaw)) {
          items.add(_ReceiptItem(nameRaw, lastVal));
          if (_foodKw.hasMatch(nameRaw.toLowerCase())) hasFood = true;
          pendingName = null;
        }
      }
    }

    final category = hasFood ? 'Food' : 'Shopping';
    String desc = items.map((i) => i.name).take(5).join(', ');
    if (desc.isEmpty && hasFood) desc = 'Makanan / Minuman';

    return _ReceiptResult(
      totalBelanja: totalBelanja,
      uangBayar: uangBayar,
      kembalian: kembalian,
      items: items,
      category: category,
      description: desc.isNotEmpty ? desc : 'Dari scan struk',
    );
  }
}

// ─── SmartScanSheet Widget ──────────────────────────────────────────────

class SmartScanSheet extends StatefulWidget {
  const SmartScanSheet({super.key});
  @override
  State<SmartScanSheet> createState() => _SmartScanSheetState();
}

class _SmartScanSheetState extends State<SmartScanSheet> {
  bool _isScanning = false;
  bool _done = false;
  String _statusMsg = 'Tekan tombol kamera untuk memindai struk';
  File? _image;
  _ReceiptResult? _result;

  // ── Jalankan OCR + parser ────────────────────────────────────────────
  Future<void> _runOcr(String imagePath) async {
    setState(() { _isScanning = true; _statusMsg = 'AI sedang membaca struk...'; });
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognizer  = TextRecognizer(script: TextRecognitionScript.latin);
      final recognized  = await recognizer.processImage(inputImage);
      await recognizer.close();

      // Kumpulkan semua baris dari semua blok
      final allLines = recognized.blocks.expand((b) => b.lines).toList();
      
      // Urutkan berdasarkan vertikal (Y). Jika sejajar (selisih < 15px), urutkan horizontal (X)
      allLines.sort((a, b) {
        final diffY = a.boundingBox.top - b.boundingBox.top;
        if (diffY.abs() < 15) {
          return a.boundingBox.left.compareTo(b.boundingBox.left);
        }
        return diffY.toInt();
      });

      // Gabungkan baris yang sejajar menjadi satu string
      List<String> combinedLines = [];
      if (allLines.isNotEmpty) {
        String currentLine = allLines.first.text;
        double currentY = allLines.first.boundingBox.top;

        for (int i = 1; i < allLines.length; i++) {
          final line = allLines[i];
          if ((line.boundingBox.top - currentY).abs() < 15) {
            currentLine += ' ${line.text}';
          } else {
            combinedLines.add(currentLine);
            currentLine = line.text;
            currentY = line.boundingBox.top;
          }
        }
        combinedLines.add(currentLine);
      }

      final rawText = combinedLines.join('\n');

      debugPrint('=== RAW OCR TEXT START ===');
      debugPrint(rawText);
      debugPrint('=== RAW OCR TEXT END ===');

      final parsed = _ReceiptParser.parse(rawText);

      setState(() {
        _isScanning = false;
        _result = parsed;
        if (parsed.totalBelanja > 0) {
          _done = true;
          _statusMsg = 'Struk berhasil dibaca! ${parsed.items.length} item terdeteksi.';
        } else {
          _statusMsg = 'Tidak ada angka ditemukan. Coba foto ulang.';
        }
      });
    } catch (e) {
      setState(() { _isScanning = false; _statusMsg = 'Gagal membaca struk: $e'; });
    }
  }

  Future<void> _scanReceipt() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (picked == null) return;
    setState(() => _image = File(picked.path));
    await _runOcr(picked.path);
  }

  // ── Simpan — hanya totalBelanja (BUKAN kembalian) ────────────────────
  void _saveTransaction(BuildContext context) {
    final res = _result;
    if (res == null || res.totalBelanja <= 0) return;
    final provider = Provider.of<FinanceProvider>(context, listen: false);

    // Cari kategori yang cocok (Food / Shopping / fallback ke pertama)
    String category = provider.categories.isNotEmpty
        ? provider.categories.first.name
        : 'Lainnya';
    for (final c in provider.categories) {
      if (c.name.toLowerCase() == res.category.toLowerCase()) {
        category = c.name;
        break;
      }
    }

    final transaction = tx.Transaction(
      id: DateTime.now().toString(),
      date: DateTime.now(),
      amount: res.totalBelanja,          // kembalian sudah dikecualikan
      category: category,
      description: res.description,
      isIncome: false,
      receiptPath: _image?.path,
    );
    provider.addTransaction(transaction);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pengeluaran Rp ${_fmt(res.totalBelanja)} disimpan! (${res.category})'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.positive,
      ),
    );
  }

  String _fmt(double v) =>
      v.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');

  // ── Build ────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(
              children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 20),
                Row(
                  children: [
                    ShaderMask(
                      shaderCallback: (b) => AppTheme.primaryGradient.createShader(b),
                      child: const Icon(Icons.document_scanner_rounded, size: 28, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Text('Smart Scan Struk', style: AppTheme.headlineMd.copyWith(color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface)),
                    const Spacer(),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: _isScanning
                      ? Center(
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            const CircularProgressIndicator(color: AppTheme.primary, strokeWidth: 3),
                            const SizedBox(height: 20),
                            Text(_statusMsg, style: AppTheme.bodyMd, textAlign: TextAlign.center),
                          ]),
                        )
                      : _done
                          ? _buildResult(isDark)
                          : _buildInitial(isDark),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInitial(bool isDark) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(gradient: AppTheme.primaryGradient, shape: BoxShape.circle, boxShadow: AppTheme.primaryGlow),
          child: const Icon(Icons.camera_alt_rounded, size: 48, color: Colors.white),
        ),
        const SizedBox(height: 24),
        Text('Foto Struk Belanja', style: AppTheme.headlineMd.copyWith(color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface)),
        const SizedBox(height: 8),
        Text(_statusMsg, style: AppTheme.bodyMd.copyWith(color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant), textAlign: TextAlign.center),
        const SizedBox(height: 32),
        PrimaryButton(label: 'BUKA KAMERA', icon: Icons.camera_alt_rounded, onPressed: _scanReceipt),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () async {
            final picker = ImagePicker();
            final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
            if (picked != null) {
              setState(() => _image = File(picked.path));
              await _runOcr(picked.path);
            }
          },
          icon: const Icon(Icons.photo_library_rounded, color: AppTheme.primary),
          label: const Text('Pilih dari Galeri', style: TextStyle(color: AppTheme.primary)),
        ),
      ],
    );
  }


  Widget _buildResult(bool isDark) {
    final res = _result!;
    final color = isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface;
    final sub   = isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant;
    final isFood = res.category == 'Food';

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppTheme.positive.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              const Icon(Icons.check_circle_rounded, color: AppTheme.positive, size: 26),
              const SizedBox(width: 10),
              Expanded(child: Text(_statusMsg, style: AppTheme.bodyMd.copyWith(color: AppTheme.positive, fontWeight: FontWeight.w600))),
            ]),
          ),
          const SizedBox(height: 16),

          // Preview gambar
          if (_image != null) ...[
            ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.file(_image!, height: 130, width: double.infinity, fit: BoxFit.cover)),
            const SizedBox(height: 16),
          ],

          // Kategori chip
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(isFood ? Icons.restaurant_rounded : Icons.shopping_bag_rounded, color: Colors.white, size: 14),
                const SizedBox(width: 6),
                Text(res.category, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
              ]),
            ),
            const SizedBox(width: 8),
            if (res.kembalian > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.positive.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.positive.withValues(alpha: 0.4)),
                ),
                child: Text('Ada Kembalian', style: TextStyle(color: AppTheme.positive, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
          ]),
          const SizedBox(height: 14),

          // Daftar item
          if (res.items.isNotEmpty) ...[
            Text('Item Terdeteksi', style: AppTheme.labelMd.copyWith(color: sub, fontSize: 12)),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkSurfaceHigh.withValues(alpha: 0.5) : Colors.grey.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.07) : Colors.grey.withValues(alpha: 0.15)),
              ),
              child: Column(
                children: res.items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Row(children: [
                    Expanded(child: Text(item.name, style: AppTheme.bodyMd.copyWith(color: color, fontSize: 13))),
                    Text('Rp ${_fmt(item.price)}', style: AppTheme.bodyMd.copyWith(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
                  ]),
                )).toList(),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Ringkasan keuangan
          _summaryRow('Total Belanja', _fmt(res.totalBelanja), color, isHighlight: true),
          if (res.uangBayar > 0)
            _summaryRow('Uang Bayar', _fmt(res.uangBayar), color),
          if (res.kembalian > 0)
            _summaryRow('Kembalian ⟵ tidak disimpan', _fmt(res.kembalian), AppTheme.positive),

          // Deskripsi
          const SizedBox(height: 10),
          Text('Deskripsi otomatis', style: AppTheme.labelMd.copyWith(color: sub, fontSize: 12)),
          const SizedBox(height: 4),
          Text(res.description, style: AppTheme.bodyMd.copyWith(color: color, fontStyle: FontStyle.italic)),

          const SizedBox(height: 20),
          PrimaryButton(label: 'SIMPAN TRANSAKSI', onPressed: () => _saveTransaction(context)),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => setState(() { _done = false; _result = null; _statusMsg = 'Tekan tombol kamera untuk memindai struk'; }),
            child: const Text('Scan Ulang', style: TextStyle(color: AppTheme.primary)),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, Color color, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: AppTheme.bodyMd.copyWith(color: color.withValues(alpha: isHighlight ? 1.0 : 0.7), fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w400)),
        Text('Rp $value', style: AppTheme.bodyMd.copyWith(color: color, fontWeight: FontWeight.w700, fontSize: isHighlight ? 16 : 14)),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────

// VOICE ASSISTANT SHEET — Real speech_to_text
// ─────────────────────────────────────────────────────────────────────
class VoiceAssistantSheet extends StatefulWidget {
  const VoiceAssistantSheet({super.key});
  @override
  State<VoiceAssistantSheet> createState() => _VoiceAssistantSheetState();
}

class _VoiceAssistantSheetState extends State<VoiceAssistantSheet> with TickerProviderStateMixin {
  final SpeechToText _speech = SpeechToText();
  bool _isListening = false;
  bool _isAvailable = false;
  bool _done = false;
  String _transcript = '';
  String _statusMsg = 'Ketuk mikrofon untuk mulai';
  double _parsedAmount = 0;
  bool _parsedIsIncome = false;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
    _initSpeech();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _speech.stop();
    super.dispose();
  }

  Future<void> _initSpeech() async {
    _isAvailable = await _speech.initialize(
      onStatus: (s) { if (s == 'done' || s == 'notListening') _onListenDone(); },
      onError: (e) => setState(() { _statusMsg = 'Error: ${e.errorMsg}'; _isListening = false; }),
    );
    setState(() {});
  }

  Future<void> _startListening() async {
    if (!_isAvailable) { setState(() => _statusMsg = 'Mikrofon tidak tersedia'); return; }
    setState(() { _isListening = true; _transcript = ''; _statusMsg = 'Sedang mendengarkan...'; _done = false; });
    await _speech.listen(
      onResult: (r) {
        setState(() => _transcript = r.recognizedWords);
        if (r.finalResult) _stopListening();
      },
      localeId: 'id_ID',
      listenFor: const Duration(seconds: 10),
      pauseFor: const Duration(seconds: 2),
    );
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    _onListenDone();
  }

  void _onListenDone() {
    if (!mounted || !_isListening) return;
    setState(() { _isListening = false; });
    if (_transcript.isEmpty) { setState(() => _statusMsg = 'Tidak ada suara terdeteksi'); return; }
    _parseTranscript();
  }

  void _parseTranscript() {
    final text = _transcript.toLowerCase();
    // Detect income or expense
    _parsedIsIncome = text.contains('terima') || text.contains('gaji') || text.contains('pemasukan') || text.contains('dapat');

    // Extract amount — match angka or kata angka
    final numRegex = RegExp(r'(\d+(?:[.,]\d+)*)\s*(ribu|rb|k|juta|jt|miliar|milyar|m|b)?\b');
    double totalAmount = 0;
    
    // We'll iterate through all matches and sum them up
    // Indonesian pattern: "1 juta 500 ribu" -> 1.000.000 + 500.000
    for (final m in numRegex.allMatches(text)) {
      String raw = m.group(1)!;
      // Hapus titik penanda ribuan (jika diikuti 3 angka)
      raw = raw.replaceAllMapped(RegExp(r'\.(?=\d{3}\b)'), (m) => '');
      // Ganti koma desimal menjadi titik
      raw = raw.replaceAll(',', '.');
      double val = double.tryParse(raw) ?? 0;

      final multiplier = m.group(2);
      if (multiplier != null) {
        if (RegExp(r'^(ribu|rb|k)$').hasMatch(multiplier)) {
          val *= 1000;
        } else if (RegExp(r'^(juta|jt)$').hasMatch(multiplier)) {
          val *= 1000000;
        } else if (RegExp(r'^(miliar|milyar|m|b)$').hasMatch(multiplier)) {
          val *= 1000000000;
        }
      }

      totalAmount += val;
    }

    setState(() {
      _parsedAmount = totalAmount;
      _done = true;
      if (totalAmount > 0) {
        _statusMsg = 'Berhasil diparsing: Rp ${totalAmount.toStringAsFixed(0)}';
      } else {
        _statusMsg = 'Gagal mendeteksi nominal. Coba sebutkan angkanya saja.';
      }
    });
  }

  void _saveTransaction(BuildContext context) {
    if (_parsedAmount <= 0) return;
    final provider = Provider.of<FinanceProvider>(context, listen: false);
    final transaction = tx.Transaction(
      id: DateTime.now().toString(),
      date: DateTime.now(),
      amount: _parsedAmount,
      category: provider.categories.isNotEmpty ? provider.categories.first.name : 'Lainnya',
      description: _transcript,
      isIncome: _parsedIsIncome,
      receiptPath: null,
    );
    provider.addTransaction(transaction);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_parsedIsIncome ? "Pemasukan" : "Pengeluaran"} Rp ${_parsedAmount.toStringAsFixed(0)} disimpan!'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: _parsedIsIncome ? AppTheme.positive : AppTheme.negative,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0B1326) : AppTheme.lightSurface;
    final onSurface = isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface;
    final onVariant = isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant;

    return Container(
      height: MediaQuery.of(context).size.height * 0.80,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(
              children: [
                // Handle bar
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 28),

                // Title
                Text(
                  'Saya mendengarkan...',
                  style: AppTheme.headlineMd.copyWith(color: onSurface, fontSize: 22, fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                // Hint quote
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.primary.withValues(alpha: _isListening ? 0.5 : 0.15)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.format_quote_rounded, color: onVariant, size: 18),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          _transcript.isEmpty
                              ? (_isListening ? 'Mendengarkan...' : "Katakan 'Makan siang 50 ribu'")
                              : '"$_transcript"',
                          style: AppTheme.bodyMd.copyWith(
                            color: _transcript.isEmpty ? onVariant : AppTheme.primaryLight,
                            fontStyle: FontStyle.italic,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Icon(Icons.format_quote_rounded, color: onVariant, size: 18),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Pulsing mic button
                GestureDetector(
                  onTap: _isListening ? _stopListening : _startListening,
                  child: AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, _) {
                      final pulse = _isListening ? _pulseController.value * 20 : 0.0;
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          if (_isListening) Container(
                            width: 120 + pulse, height: 120 + pulse,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppTheme.primary.withValues(alpha: 0.12),
                            ),
                          ),
                          Container(
                            width: 96, height: 96,
                            decoration: BoxDecoration(
                              gradient: _isListening ? AppTheme.expenseGradient : AppTheme.primaryGradient,
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(
                                color: (_isListening ? AppTheme.negative : AppTheme.primary).withValues(alpha: _isListening ? 0.55 : 0.40),
                                blurRadius: _isListening ? 32 : 20,
                                offset: const Offset(0, 8),
                              )],
                            ),
                            child: Icon(_isListening ? Icons.stop_rounded : Icons.mic_rounded, color: Colors.white, size: 40),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),

                // Status text
                Text(
                  _statusMsg,
                  style: AppTheme.labelSm.copyWith(
                    color: _statusMsg.contains('Berhasil') ? AppTheme.positive
                        : (_statusMsg.contains('Gagal') || _statusMsg.contains('tidak')
                            ? AppTheme.negative : onVariant),
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const Spacer(),

                // Result card
                if (_done && _parsedAmount > 0) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: (_parsedIsIncome ? AppTheme.positive : AppTheme.negative).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: (_parsedIsIncome ? AppTheme.positive : AppTheme.negative).withValues(alpha: 0.25)),
                    ),
                    child: Row(children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: (_parsedIsIncome ? AppTheme.positive : AppTheme.negative).withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _parsedIsIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                          color: _parsedIsIncome ? AppTheme.positive : AppTheme.negative,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(_parsedIsIncome ? 'Pemasukan' : 'Pengeluaran',
                            style: AppTheme.labelSm.copyWith(color: _parsedIsIncome ? AppTheme.positive : AppTheme.negative)),
                        Text('Rp ${_parsedAmount.toStringAsFixed(0)}',
                            style: AppTheme.headlineMd.copyWith(
                              color: _parsedIsIncome ? AppTheme.positive : AppTheme.negative,
                              fontSize: 22, fontWeight: FontWeight.w700,
                            )),
                      ])),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(label: 'SIMPAN TRANSAKSI', onPressed: () => _saveTransaction(context)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
