import os

file_path = 'lib/main.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

if "import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';" not in content:
    content = content.replace("import 'package:path/path.dart' as p;", "import 'package:path/path.dart' as p;\nimport 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';")

state_target = """  String _category = '';
  String _description = '';
  File? _receiptImage;"""
state_replacement = """  String _category = '';
  String _description = '';
  File? _receiptImage;
  bool _isScanning = false;
  final TextEditingController _amountController = TextEditingController();
  
  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }"""
content = content.replace(state_target, state_replacement)

pick_target = """  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 80);
    if (pickedFile != null) {
      setState(() {
        _receiptImage = File(pickedFile.path);
      });
    }
  }"""
pick_replacement = """  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 80);
    if (pickedFile != null) {
      setState(() {
        _receiptImage = File(pickedFile.path);
        _isScanning = true;
      });
      
      try {
        final inputImage = InputImage.fromFilePath(pickedFile.path);
        final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
        final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
        
        double maxAmount = 0;
        final regExp = RegExp(r'[0-9]+([.,][0-9]{3})*');
        
        for (TextBlock block in recognizedText.blocks) {
          for (TextLine line in block.lines) {
            final matches = regExp.allMatches(line.text);
            for (final match in matches) {
              final rawStr = match.group(0) ?? '0';
              final cleanStr = rawStr.replaceAll('.', '').replaceAll(',', '');
              if (cleanStr.isNotEmpty) {
                final val = double.tryParse(cleanStr) ?? 0;
                if (val > maxAmount && val < 100000000) { 
                  maxAmount = val;
                }
              }
            }
          }
        }
        
        await textRecognizer.close();
        
        if (maxAmount > 0) {
          if (mounted) {
            setState(() {
              _amountController.text = maxAmount.toStringAsFixed(0);
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Pemindai AI menemukan: Rp ${_amountController.text}'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      } catch (e) {
        debugPrint('OCR Error: $e');
      } finally {
        if (mounted) {
          setState(() {
            _isScanning = false;
          });
        }
      }
    }
  }"""
content = content.replace(pick_target, pick_replacement)

amount_target = """                TextFormField(
                decoration: comicDecoration('Jumlah (bisa hitung: 50000+20000)'),"""
amount_replacement = """                TextFormField(
                controller: _amountController,
                decoration: comicDecoration('Jumlah (bisa hitung: 50000+20000)'),"""
content = content.replace(amount_target, amount_replacement)

ui_target = """                            Text(_receiptImage == null ? 'TAMBAH STRUK' : 'GANTI STRUK', style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.black)),
                          ],
                        ),"""
ui_replacement = """                            if (_isScanning)
                              const Padding(
                                padding: EdgeInsets.only(right: 8.0),
                                child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 3)),
                              ),
                            Text(_receiptImage == null ? 'TAMBAH STRUK' : (_isScanning ? 'MEMINDAI...' : 'GANTI STRUK'), style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.black)),
                          ],
                        ),"""
content = content.replace(ui_target, ui_replacement)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)
