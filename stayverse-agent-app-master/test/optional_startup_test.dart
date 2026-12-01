import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:stayvers_agent/core/brimEngine/optional_startup.dart';

void main() {
  test('optional service success is reported', () async {
    expect(await runOptionalStartupTask(() async {}), isTrue);
  });
  test('optional plugin failure does not propagate into startup', () async {
    expect(await runOptionalStartupTask(() async { throw StateError('plugin unavailable'); }), isFalse);
  });
  test('a hung optional service releases startup at its deadline', () async {
    final hung = Completer<void>();
    expect(await runOptionalStartupTask(() => hung.future, timeout: const Duration(milliseconds: 10)), isFalse);
    hung.complete();
  });
}
