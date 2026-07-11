import 'package:flutter_test/flutter_test.dart';

import 'package:personalfinancemanager/services/ocr_service.dart';

void main() {
  test('OcrExpectedText matches case-insensitively by default', () {
    const expected = OcrExpectedText('TOTAL');
    expect(expected.matches('some total is here'), isTrue);
    expect(expected.matches('no match'), isFalse);
  });

  test('OcrExpectedText respects caseSensitive=true', () {
    const expected = OcrExpectedText('Total', caseSensitive: true);
    expect(expected.matches('Total: 12.00'), isTrue);
    expect(expected.matches('total: 12.00'), isFalse);
  });
}
