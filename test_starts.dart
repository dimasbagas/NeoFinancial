void main() {
  print('juta'.startsWith(RegExp(r'^(juta|jt)\b')));
  print('juta'.startsWith(RegExp(r'(juta|jt)\b')));
}
