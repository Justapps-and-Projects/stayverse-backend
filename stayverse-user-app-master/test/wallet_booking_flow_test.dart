import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:stayverse/feature/apartmentDetails/service/wallet_booking_flow.dart';

void main() {
  late List<String> events;
  late List<double?> balances;
  late bool verified;
  late bool completed;
  late CheckoutSession? session;
  late WalletBookingFlow flow;
  setUp(() {
    events = [];
    balances = [0, 1000];
    verified = true;
    completed = true;
    session = const CheckoutSession(
        url: 'https://checkout.paystack.com/synthetic', reference: 'synthetic');
    flow = WalletBookingFlow(balance: () async {
      events.add('balance');
      return balances.removeAt(0);
    }, initialize: (amount) async {
      events.add('initialize:$amount');
      return session;
    }, checkout: (_) async {
      events.add('checkout');
      return completed;
    }, verify: (_) async {
      events.add('verify');
      return verified;
    }, book: () async {
      events.add('book');
      return true;
    });
  });
  test(
      'existing funds go straight to booking without creating another checkout',
      () async {
    balances = [1000];
    expect(await flow.run(1000), isTrue);
    expect(events, ['balance', 'book']);
  });
  test('top-up must be verified and reflected in wallet before booking',
      () async {
    expect(await flow.run(1000), isTrue);
    expect(events, [
      'balance',
      'initialize:1000.0',
      'checkout',
      'verify',
      'balance',
      'book'
    ]);
  });
  test('failed checkout initialization cannot book', () async {
    session = null;
    expect(await flow.run(1000), isFalse);
    expect(events, ['balance', 'initialize:1000.0']);
  });
  test('cancelled checkout cannot verify or book', () async {
    completed = false;
    expect(await flow.run(1000), isFalse);
    expect(events, isNot(contains('verify')));
    expect(events, isNot(contains('book')));
  });
  test('failed verification cannot book', () async {
    verified = false;
    expect(await flow.run(1000), isFalse);
    expect(events, isNot(contains('book')));
  });
  test('delayed wallet credit stops instead of charging or booking again',
      () async {
    balances = [0, 0];
    await expectLater(flow.run(1000), throwsStateError);
    expect(events.where((x) => x.startsWith('initialize')).length, 1);
    expect(events, isNot(contains('book')));
  });
  test('missing wallet data cannot initialize payment', () async {
    balances = [null];
    await expectLater(flow.run(1000), throwsStateError);
    expect(events, ['balance']);
  });
  test('duplicate submission does not start a second checkout', () async {
    final pending = Completer<CheckoutSession?>();
    var calls = 0;
    final subject = WalletBookingFlow(
        balance: () async => 0,
        initialize: (_) {
          calls++;
          return pending.future;
        },
        checkout: (_) async => true,
        verify: (_) async => true,
        book: () async => true);
    final first = subject.run(1000);
    await Future<void>.delayed(Duration.zero);
    expect(await subject.run(1000), isFalse);
    expect(calls, 1);
    pending.complete(null);
    expect(await first, isFalse);
  });
}
