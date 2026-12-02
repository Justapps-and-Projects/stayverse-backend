import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stayvers_agent/core/data/server_respond.dart';
import 'package:stayvers_agent/feature/wallet/controller/withdrawal_controller.dart';
import 'package:stayvers_agent/feature/wallet/model/data/bank_response.dart';
import 'package:stayvers_agent/feature/wallet/model/data/verify_bank_request.dart';
import 'package:stayvers_agent/feature/wallet/model/data/withdrawal_request.dart';
import 'package:stayvers_agent/feature/wallet/model/dataSource/wallet_network_service.dart';

class _Network extends Mock implements WalletNetworkService {}

ServerResponse account(String name) => ServerResponse.fromJson({
      'statusCode': 200,
      'message': 'OK',
      'data': {
        'account_name': name,
        'account_number': '0123456789',
        'bank_id': 1
      }
    });

void main() {
  setUpAll(() {
    registerFallbackValue(VerifyBankRequest());
    registerFallbackValue(WithdrawalRequest());
  });
  late _Network network;
  late WithdrawalFormNotifier controller;
  late List<String> errors;
  setUp(() {
    network = _Network();
    errors = [];
    controller = WithdrawalFormNotifier(network,
        reportError: errors.add, reportSubmitted: () {});
    addTearDown(controller.dispose);
    controller.selectBank(Bank(name: 'Synthetic bank', code: '001'));
  });
  final request = WithdrawalRequest(
      accountNumber: '0123456789',
      bankCode: '001',
      fullName: 'Synthetic holder',
      amount: 1000,
      password: 'synthetic-password');
  Future<void> verified() async {
    when(() => network.verifyBankAccount(any()))
        .thenAnswer((_) async => account('Synthetic holder'));
    await controller.verifyBankAccount(
        VerifyBankRequest(accountNumber: '0123456789', bankCode: '001'));
  }

  test('stale verification cannot overwrite the newly selected bank account',
      () async {
    final old = Completer<ServerResponse?>();
    var call = 0;
    when(() => network.verifyBankAccount(any())).thenAnswer(
        (_) => call++ == 0 ? old.future : Future.value(account('New holder')));
    final first = controller.verifyBankAccount(
        VerifyBankRequest(accountNumber: '1111111111', bankCode: '001'));
    controller.selectBank(Bank(name: 'Other bank', code: '002'));
    await controller.verifyBankAccount(
        VerifyBankRequest(accountNumber: '0123456789', bankCode: '002'));
    old.complete(account('Stale holder'));
    await first;
    expect(controller.state.accountName, 'New holder');
    expect(controller.state.isFetchingName, isFalse);
  });
  test('changing account input invalidates confirmation', () async {
    await verified();
    controller.clearAccountVerification();
    expect(await controller.withdraw(request), isFalse);
    verifyNever(() => network.withdraw(any()));
    expect(errors.single, contains('verify'));
  });
  test(
      'server KYC refusal is visible and never treated as a successful withdrawal',
      () async {
    await verified();
    when(() => network.withdraw(any()))
        .thenAnswer((_) async => ServerResponse.fromJson(const {
              'statusCode': 400,
              'message': 'Verify your account before withdrawing',
              'data': null
            }));
    expect(await controller.withdraw(request), isFalse);
    expect(errors.single, contains('Verify your account'));
    expect(controller.state.isBusy, isFalse);
  });
  test('confirmation sends a single request while a previous one is pending',
      () async {
    await verified();
    final pending = Completer<ServerResponse?>();
    when(() => network.withdraw(any())).thenAnswer((_) => pending.future);
    final first = controller.withdraw(request);
    expect(await controller.withdraw(request), isFalse);
    verify(() => network.withdraw(any())).called(1);
    pending.complete(ServerResponse.fromJson(
        const {'statusCode': 201, 'message': 'Accepted', 'data': {}}));
    expect(await first, isTrue);
    expect(controller.state.isBusy, isFalse);
  });
}
