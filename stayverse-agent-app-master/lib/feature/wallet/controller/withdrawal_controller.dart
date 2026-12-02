import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stayvers_agent/core/commonLibs/common_libs.dart';
import 'package:stayvers_agent/core/data/server_error_catch.dart';
import 'package:stayvers_agent/core/data/typedefs.dart';
import 'package:stayvers_agent/core/exception/app_exceptions.dart';
import 'package:stayvers_agent/core/service/toast_service.dart';
import 'package:stayvers_agent/feature/wallet/model/data/bank_response.dart';
import 'package:stayvers_agent/feature/wallet/model/data/resolve_account_response.dart';
import 'package:stayvers_agent/feature/wallet/model/data/verify_bank_request.dart';
import 'package:stayvers_agent/feature/wallet/model/data/withdrawal_request.dart';
import 'package:stayvers_agent/feature/wallet/model/dataSource/wallet_network_service.dart';
import 'package:stayvers_agent/feature/wallet/view/ui_state/withdrawal_ui_state.dart';

class WithdrawalFormNotifier extends StateNotifier<WithdrawalUiState>
    with CheckForServerError {
  WithdrawalFormNotifier(this._walletNetworkService,
      {void Function(String)? reportError, void Function()? reportSubmitted})
      : _reportError =
            reportError ?? ((message) => BrimToast.showError(message)),
        _reportSubmitted = reportSubmitted ??
            (() => BrimToast.showSuccess('Withdrawal request submitted')),
        super(const WithdrawalUiState());

  final WalletNetworkService _walletNetworkService;
  final void Function(String) _reportError;
  final void Function() _reportSubmitted;
  int _lookupRevision = 0;
  String? _verifiedAccount;
  String? _verifiedBank;

  void clearAccountVerification() {
    _lookupRevision++;
    _verifiedAccount = null;
    _verifiedBank = null;
    state = state.copy(accountName: '', isFetchingName: false);
  }

  void selectBank(Bank bank) {
    clearAccountVerification();
    state = state.copy(selectedBank: bank);
  }

  Future<void> verifyBankAccount(VerifyBankRequest request) async {
    clearAccountVerification();
    final revision = _lookupRevision;
    state = state.copy(isFetchingName: true);
    try {
      final response = await _walletNetworkService.verifyBankAccount(request);
      if (!mounted || revision != _lookupRevision) return;
      if (response?.isSuccess != true) {
        _reportError(
            response?.defaultMessage ?? 'Unable to verify this bank account.');
        return;
      }
      final account =
          ResolveAccountResponse.fromJson(response!.payload as DynamicMap).data;
      final name = account?.accountName?.trim();
      if (name == null || name.isEmpty) {
        _reportError(
            'Account name could not be verified. Please check the bank and account number.');
        return;
      }
      _verifiedAccount = request.accountNumber;
      _verifiedBank = request.bankCode;
      state = state.copy(accountName: name);
    } on BrimAppException catch (error) {
      if (mounted && revision == _lookupRevision) {
        _reportError(error.toString());
      }
    } catch (_) {
      if (mounted && revision == _lookupRevision) {
        _reportError('Unable to verify this bank account. Please try again.');
      }
    } finally {
      if (mounted && revision == _lookupRevision) {
        state = state.copy(isFetchingName: false);
      }
    }
  }

  Future<bool> withdraw(WithdrawalRequest request) async {
    if (state.isBusy) return false;
    if (state.isFetchingName ||
        request.accountNumber != _verifiedAccount ||
        request.bankCode != _verifiedBank ||
        _verifiedAccount == null) {
      _reportError('Please verify the current bank account before confirming.');
      return false;
    }
    state = state.copy(isBusy: true);
    try {
      final response = await _walletNetworkService.withdraw(request);
      if (!mounted) return false;
      if (response?.isSuccess != true) {
        _reportError(
            response?.defaultMessage ?? 'Withdrawal could not be submitted.');
        return false;
      }
      _reportSubmitted();
      return true;
    } on BrimAppException catch (error) {
      if (mounted) _reportError(error.toString());
      return false;
    } catch (_) {
      if (mounted) {
        _reportError(
            'Withdrawal status is unknown. Check your transaction history before submitting again.');
      }
      return false;
    } finally {
      if (mounted) state = state.copy(isBusy: false);
    }
  }
}

final withdrawalController = StateNotifierProvider.autoDispose<
    WithdrawalFormNotifier,
    WithdrawalUiState>((ref) => WithdrawalFormNotifier(locator.get()));
