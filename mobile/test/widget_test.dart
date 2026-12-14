import 'package:flutter_test/flutter_test.dart';
import 'package:smart_driver_safety/local_server.dart';

void main() {
  test('local server uses a fixed loopback origin (localStorage survives restarts)', () {
    expect(LocalServer().origin, 'http://127.0.0.1:47821');
  });
}
