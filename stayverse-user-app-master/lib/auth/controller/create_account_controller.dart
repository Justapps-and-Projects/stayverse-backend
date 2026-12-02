import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:stayverse/auth/model/data/register_request.dart';

import 'package:stayverse/auth/model/dataSource/network/auth_network_service.dart';

import 'package:stayverse/auth/view/uistate/create_account_ui_state.dart';

import 'package:stayverse/core/config/dependecies.dart';

import 'package:stayverse/core/data/server_error_catch.dart';

import 'package:stayverse/core/exception/app_exceptions.dart';

import 'package:stayverse/core/service/toast_service.dart';



class RegisterAccountResult {

  final bool success;

  final String? otp;

  final bool emailDelivered;



  const RegisterAccountResult({

    required this.success,

    this.otp,

    this.emailDelivered = false,

  });

}



class CreateAccountController extends StateNotifier<CreateAccountUiState>

    with CheckForServerError {

  CreateAccountController(this._authNetworkService)

      : super(CreateAccountUiState(isBusy: false));



  final AuthNetworkService _authNetworkService;



  Future<RegisterAccountResult> createAccount(

      RegisterUserRequest request) async {

    _isBusy(true);

    try {

      final serverResposne = await _authNetworkService.register(request);



      if (errorOccured(serverResposne)) {

        return const RegisterAccountResult(success: false);

      }



      String? otp;

      var emailDelivered = false;

      final data = serverResposne?.data;

      if (data is Map) {

        otp = data['otp']?.toString();

        emailDelivered = data['emailDelivered'] == true;

      }



      BrimToast.showSuccess(

        emailDelivered

            ? 'Account created. Check your email for the verification code.'

            : 'Account created. Enter the verification code to continue.',

      );



      return RegisterAccountResult(

        success: true,

        otp: otp,

        emailDelivered: emailDelivered,

      );

    } on BrimAppException catch (e) {

      BrimToast.showError(e.toString());

      return const RegisterAccountResult(success: false);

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



final signUpController =

    StateNotifierProvider<CreateAccountController, CreateAccountUiState>((ref) {

  return CreateAccountController(locator.get());

});
