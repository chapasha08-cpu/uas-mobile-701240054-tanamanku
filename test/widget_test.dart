import 'package:flutter_test/flutter_test.dart';
import 'package:tanamanku/main.dart';

void main() {
  test('TanamankuApp berhasil dibuat', () {
    const app = TanamankuApp();

    expect(app, isA<TanamankuApp>());
  });
}
