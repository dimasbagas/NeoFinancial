import os

file_path = 'lib/main.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Add imports
content = content.replace("import 'models/category.dart';", "import 'models/category.dart';\nimport 'dart:io';\nimport 'package:image_picker/image_picker.dart';\nimport 'package:path_provider/package:path_provider.dart';\nimport 'package:path/path.dart' as p;")

# Add state variables and pickImage function
state_target = "  String _description = '';\n\n  InputDecoration comicDecoration(String label) =>"
state_replacement = """  String _description = '';
  File? _receiptImage;
  
  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 80);
    if (pickedFile != null) {
      setState(() {
        _receiptImage = File(pickedFile.path);
      });
    }
  }

  InputDecoration comicDecoration(String label) =>"""
content = content.replace(state_target, state_replacement)

# Update _saveTransaction
save_target = """  void _saveTransaction(FinanceProvider provider, bool isIncome) async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final transaction = tx.Transaction(
        id: DateTime.now().toString(),
        date: _selectedDate,
        amount: _amount,
        category: _category,
        description: _description,
        isIncome: isIncome,
      );
      await provider.addTransaction(transaction);
      if (mounted) Navigator.pop(context);
    }
  }"""
save_replacement = """  void _saveTransaction(FinanceProvider provider, bool isIncome) async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      String? savedImagePath;
      if (_receiptImage != null) {
        try {
          final directory = await getApplicationDocumentsDirectory();
          final fileName = p.basename(_receiptImage!.path);
          final savedImage = await _receiptImage!.copy('${directory.path}/$fileName');
          savedImagePath = savedImage.path;
        } catch (e) {
          debugPrint("Failed to save image: $e");
        }
      }
      
      final transaction = tx.Transaction(
        id: DateTime.now().toString(),
        date: _selectedDate,
        amount: _amount,
        category: _category,
        description: _description,
        isIncome: isIncome,
        receiptPath: savedImagePath,
      );
      await provider.addTransaction(transaction);
      if (mounted) Navigator.pop(context);
    }
  }"""
content = content.replace(save_target, save_replacement)

# Add Camera Button UI
ui_target = """              const SizedBox(height: 40),
              // Tombol Tambah Pemasukan & Pengeluaran"""
ui_replacement = """              const SizedBox(height: 20),
              // Tombol Tambah Struk
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                          builder: (context) => SafeArea(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.camera_alt),
                                  title: const Text('Ambil dari Kamera', style: TextStyle(fontWeight: FontWeight.bold)),
                                  onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); },
                                ),
                                ListTile(
                                  leading: const Icon(Icons.photo_library),
                                  title: const Text('Pilih dari Galeri', style: TextStyle(fontWeight: FontWeight.bold)),
                                  onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.cyanAccent.shade100,
                          border: Border.all(color: Colors.black, width: 2.5),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(3, 3))],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.receipt_long, color: Colors.black),
                            const SizedBox(width: 8),
                            Text(_receiptImage == null ? 'TAMBAH STRUK' : 'GANTI STRUK', style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.black)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_receiptImage != null) ...[
                    const SizedBox(width: 12),
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black, width: 2),
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(image: FileImage(_receiptImage!), fit: BoxFit.cover),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 40),
              // Tombol Tambah Pemasukan & Pengeluaran"""
content = content.replace(ui_target, ui_replacement)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)
