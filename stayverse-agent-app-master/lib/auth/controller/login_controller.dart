import 'package:stayvers_agent/core/service/socialAuth/google_login_service.dart';
import 'package:stayvers_agent/core/data/server_respond.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stayvers_agent/auth/model/data/login_request.dart';
import 'package:stayvers_agent/auth/model/data/login_response.dart';
import 'package:stayvers_agent/auth/model/dataSource/network/auth_network_service.dart';
import 'package:stayvers_agent/auth/view/uistate/login_ui_state.dart';
import 'package:stayvers_agent/core/config/dependecies.dart';
import 'package:stayvers_agent/core/config/evn/env.dart';
import 'package:stayvers_agent/core/data/enum/enums.dart';
import 'package:stayvers_agent/core/data/server_error_catch.dart';
import 'package:stayvers_agent/core/event/brim_resgister.dart';
import 'package:stayvers_agent/core/event/evenList/route_history_event.dart';
import 'package:stayvers_agent/core/exception/app_exceptions.dart';
import 'package:stayvers_agent/core/service/brimAuth/brim_auth.dart';
import 'package:stayvers_agent/core/service/toast_service.dart';
import 'package:stayvers_agent/feature/dashboard/view/page/dashboard_page.dart';

class LoginController extends StateNotifier<LoginUiState>
    with CheckForServerError {
  LoginController(this._authNetworkService)
      : super(LoginUiState(isBusy: false));

  final AuthNetworkService _authNetworkService;

  Future<LoginRoute> login(LoginRequest request) =>
      _authenticate(() => _authNetworkService.login(request));

  Future<LoginRoute> loginWithGoogle() => _authenticate(() async {
        final token = await GoogleLoginService.instance.getIdToken();
        if (token == null) return null;
        return _authNetworkService.socialLogin(token);
      }, allowCancellation: true);

  Future<LoginRoute> _authenticate(Future<ServerResponse?> Function() request,
      {bool allowCancellation = false}) async {
    if (state.isBusy) return LoginRoute.failed;
    _isBusy(true);
    try {
      final serverResposne = await request();
      if (serverResposne == null && allowCancellation) return LoginRoute.failed;

      if (errorOccured(serverResposne)) {
        return LoginRoute.failed;
      }

      final payload = serverResposne?.data;
      if (payload is! Map) {
        BrimToast.showError('Invalid response from server.');
        return LoginRoute.failed;
      }

      final data = LoginResponse.fromJson(Map<String, dynamic>.from(payload));

      if (data.isEmailVerified != true) {
        BrimToast.showSuccess('Please verify your email');
        return LoginRoute.emailNotVerified;
      }

      final token = data.accessToken?.trim();
      if (token == null || token.isEmpty || data.user == null) {
        BrimToast.showError('Login incomplete. Please try again.');
        return LoginRoute.failed;
      }

      await eventOn<RouteHistoryEvent>(
          params: {Env.screenStorageScreen: DashBoardPage.route});
      await BrimAuth.login(data.user!,
          token: token, customTokens: {Env.chatToken: data.chatToken ?? ''});

      return LoginRoute.success;
    } on BrimAppException catch (e) {
      BrimToast.showError(e.toString());
      return LoginRoute.failed;
    } on StateError catch (error) {
      BrimToast.showError(error.message.toString());
      return LoginRoute.failed;
    } catch (_) {
      BrimToast.showError('Login failed. Please try again.');
      return LoginRoute.failed;
    } finally {
      reset();
    }
  }

  void _isBusy(bool isBusy) {
    state = state.copyWith(isBusy: isBusy);
  }

  void reset() {
    _isBusy(false);
  }
}

final loginController =
    StateNotifierProvider<LoginController, LoginUiState>((ref) {
  return LoginController(locator.get());
});
