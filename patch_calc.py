import os

file_path = 'lib/main.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Add import
if "import 'package:math_expressions/math_expressions.dart';" not in content:
    content = content.replace("import 'package:path/path.dart' as p;", "import 'package:path/path.dart' as p;\nimport 'package:math_expressions/math_expressions.dart';")

# Replace Amount Field
target = """                TextFormField(
                decoration: comicDecoration('Jumlah'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Masukkan jumlah';
                  return null;
                },
                onSaved: (value) => _amount = double.parse(value!),
              ),"""

replacement = """                TextFormField(
                decoration: comicDecoration('Jumlah (bisa hitung: 50000+20000)'),
                keyboardType: TextInputType.text,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Masukkan jumlah';
                  try {
                    Parser p = Parser();
                    Expression exp = p.parse(value.replaceAll('x', '*').replaceAll(':', '/').replaceAll(' ', ''));
                    exp.evaluate(EvaluationType.REAL, ContextModel());
                  } catch (e) {
                    return 'Format angka/hitungan salah';
                  }
                  return null;
                },
                onSaved: (value) {
                  try {
                    Parser p = Parser();
                    Expression exp = p.parse(value!.replaceAll('x', '*').replaceAll(':', '/').replaceAll(' ', ''));
                    _amount = exp.evaluate(EvaluationType.REAL, ContextModel());
                  } catch (e) {
                    _amount = 0.0;
                  }
                },
              ),"""

content = content.replace(target, replacement)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)
