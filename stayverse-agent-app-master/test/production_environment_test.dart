import 'package:flutter_test/flutter_test.dart';
import 'package:stayvers_agent/core/config/evn/env.dart';

void main() {
  test('compiled production configuration uses the replacement HTTPS API', () {
    expect(Env.hostprod, 'https://stayverse-backend-v2.onrender.com');
    expect(Env.mode, 'prod');
  });
}
