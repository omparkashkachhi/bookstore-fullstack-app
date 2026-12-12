import 'package:flutter_test/flutter_test.dart';
import 'package:book_store/core/utils/validators.dart';

void main() {
  test('email validator', () {
    expect(Validators.email('a@b.com'), isNull);
    expect(Validators.email('bad'), isNotNull);
  });
  test('password validator', () {
    expect(Validators.password('123456'), isNull);
    expect(Validators.password('123'), isNotNull);
  });
}
