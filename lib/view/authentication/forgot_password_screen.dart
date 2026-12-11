import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/view/authentication/widgets/auth_footer_link.dart';
import 'package:resolve/view/authentication/widgets/auth_scaffold.dart';
import 'package:resolve/view/authentication/widgets/field_label.dart';
import 'package:resolve/view/authentication/widgets/info_note_card.dart';
import 'package:resolve/view/widgets/app_text_field.dart';
import 'package:resolve/view/widgets/primary_button.dart';
import 'package:resolve/viewmodel/auth_viewmodel.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _emailController = TextEditingController();
  String? _emailError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final email = _emailController.text.trim();

    if (!_emailPattern.hasMatch(email)) {
      setState(() => _emailError = 'Enter a valid email address');
      return;
    }

    final auth = context.read<AuthViewModel>();
    final ok = await auth.sendPasswordReset(email);
    if (!mounted) return;

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password reset email sent. Check your inbox.'),
        ),
      );
      Navigator.of(context).maybePop();
    } else {
      setState(() {
        _emailError = auth.errorMessage ?? 'Could not send reset email.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthViewModel>().isLoading;
    return AuthScaffold(
      title: 'Reset Access',
      subtitle:
          'Enter the email tied to your athlete account. '
          'We’ll send a 6-digit code to get you back on the ridge.',
      children: [
        const FieldLabel('Email address', trailing: 'Verified ID'),
        const SizedBox(height: 8),
        AppTextField(
          hint: 'athlete@resolve.np',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.email],
          prefixIcon: const Icon(Icons.mail_outline),
          errorText: _emailError,
          onChanged: (_) {
            if (_emailError != null) setState(() => _emailError = null);
          },
        ),
        const SizedBox(height: 16),
        const InfoNoteCard(
          icon: Icons.schedule,
          title: 'Code window',
          message: 'Codes expire in 10 minutes. Check spam if nothing lands.',
        ),
      ],
      footer: [
        PrimaryButton(
          text: isLoading ? 'Sending...' : 'Send reset link',
          onPressed: isLoading ? null : _sendCode,
        ),
        const SizedBox(height: 16),
        AuthFooterLink(
          prompt: 'Remembered it?',
          actionText: 'Sign In',
          onTap: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}
