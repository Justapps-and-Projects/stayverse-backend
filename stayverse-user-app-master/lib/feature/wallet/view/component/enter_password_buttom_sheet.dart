import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stayverse/core/commonLibs/common_libs.dart';
import 'package:stayverse/core/extension/extension.dart';
import 'package:stayverse/core/util/app/helper.dart';
import 'package:stayverse/core/util/textField/app_text_field.dart';
import 'package:stayverse/shared/buttons.dart';

class EnterPasswordBottomSheet extends ConsumerStatefulWidget {
  const EnterPasswordBottomSheet({super.key, required this.onAddFunds});
  final ValueChanged<String?> onAddFunds;

  static Future<String?> show(
    BuildContext context,
    ValueChanged<String?> onAddFunds,
  ) {
    return showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => EnterPasswordBottomSheet(
        onAddFunds: (value) => Navigator.of(sheetContext).pop(value),
      ),
    ).then((password) {
      if (password != null && password.isNotEmpty && context.mounted) {
        onAddFunds(password);
      }
      return password;
    });
  }

  @override
  ConsumerState<EnterPasswordBottomSheet> createState() =>
      _EnterPasswordBottomSheetState();
}

class _EnterPasswordBottomSheetState
    extends ConsumerState<EnterPasswordBottomSheet> {
  final formKey = GlobalKey<FormState>();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (formKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();
      widget.onAddFunds(passwordController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        closKeyPad(context);
      },
      child: SingleChildScrollView(
        child: Form(
          key: formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            padding: EdgeInsets.only(
              left: 22,
              right: 21,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Gap(16),

                // Title
                Text(
                  'Enter Password',
                  style: $styles.text.body.copyWith(
                    color: $styles.colors.black,
                    fontSize: 20,
                  ),
                ),
                const Gap(32),

                AppTextField(
                  hintText: 'Enter Password',
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  textInputType: TextInputType.visiblePassword,
                  controller: passwordController,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter your password'
                      : null,
                ),
                const Gap(50),

                AppBtn.from(
                  text: 'Withdraw',
                  expand: true,
                  bgColor: context.themeColors.primaryAccent,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
