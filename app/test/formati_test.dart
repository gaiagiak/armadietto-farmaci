import 'package:flutter_test/flutter_test.dart';

import 'package:armadietto/ui/formati.dart';

void main() {
  test('data estesa in italiano', () {
    expect(dataEstesa(DateTime(2026, 12, 29)), '29 dicembre 2026');
    expect(dataEstesa(DateTime(2027, 1, 5)), '5 gennaio 2027');
  });

  test('data breve con due cifre', () {
    expect(dataBreve(DateTime(2028, 3, 5)), '05/03/2028');
  });
}