import 'package:flutter_test/flutter_test.dart';
import 'package:yuk_sehat/app.dart';

void main() {
  test('Yuk Sehat application can be instantiated', () {
    const app = YukSehatApp();

    expect(app, isA<YukSehatApp>());
  });
}