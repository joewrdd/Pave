import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:pave/common/inputs/custom_textform.dart';
import 'package:pave/common/surfaces/custom_container.dart';
import 'package:pave/data/shared/session/user_session_manager.dart';
import 'package:pave/routes/routes.dart';
import 'package:pave/utils/theme/extensions/extensions.dart';

/// Dev-only no-OTP sign-in screen.
///
/// Wired in `app_routes.dart` via `if (kDebugMode)` so it never ships to
/// production. Backend's `secret/sign-in` endpoint is also gated server-side.
class SecretLoginScreen extends StatefulWidget {
  const SecretLoginScreen({super.key});

  @override
  State<SecretLoginScreen> createState() => _SecretLoginScreenState();
}

class _SecretLoginScreenState extends State<SecretLoginScreen> {
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _signIn() async {
    if (_email.text.isEmpty || _phone.text.isEmpty) {
      setState(() => _error = 'Email and phone are required');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await Get.find<UserSessionManager>().secretLogin(
        email: _email.text,
        phoneNumber: _phone.text,
        password: _password.text.isEmpty ? null : _password.text,
      );
      if (mounted) Get.offAllNamed<dynamic>(CustomRoutes.navigation);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();
    return Scaffold(
      appBar: AppBar(title: const Text('Secret Login (DEV)')),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.screenPadding),
          child: Column(
            children: [
              CustomTextFormField(
                title: 'Email',
                example: 'test@example.com',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
              ),
              SizedBox(height: context.spacing.sm),
              CustomTextFormField(
                title: 'Phone',
                example: '+1234567890',
                controller: _phone,
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: context.spacing.sm),
              CustomTextFormField(
                title: 'Password (optional)',
                example: '',
                controller: _password,
                obscureText: true,
              ),
              if (_error != null) ...[
                SizedBox(height: context.spacing.sm),
                Text(
                  _error!,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: context.colors.error,
                  ),
                ),
              ],
              SizedBox(height: context.spacing.lg),
              CustomContainerWidget(
                text: 'Sign In',
                onTap: _signIn,
                backgroundColor: context.appColors.textPrimary,
                textColor: context.appColors.neutralWhite,
                isLoading: _loading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
