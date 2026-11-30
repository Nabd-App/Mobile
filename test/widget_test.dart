import 'package:flutter_test/flutter_test.dart';
import 'package:nabd/core/utils/validators.dart';

void main() {
  test('فحص البريد وكلمة المرور ورقم الهاتف', () {
    expect(Validators.email('sara@example.com'), isNull);
    expect(Validators.email('sara'), isNotNull);
    expect(Validators.password('1234567'), isNotNull);
    expect(Validators.password('12345678'), isNull);
    expect(Validators.phone('059 123 4567'), isNull);
    expect(Validators.phone('12345'), isNotNull);
  });
}
