// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/view/authentication/auth_colors.dart';
import 'package:resolve/view/authentication/widgets/social_media_card.dart';
import 'package:resolve/viewmodel/auth_viewmodel.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // ---------- Form state ----------
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _hidePassword = true;
  bool _keepSessionActive = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ---------- Actions ----------
  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    final AuthViewModel viewModel = context.read<AuthViewModel>();
    final bool signedIn = await viewModel.login(
      _emailController.text.trim(),
      _passwordController.text,
    );
    if (!mounted) return;

    if (signedIn) {
      Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(viewModel.errorMessage!)));
    }
  }

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature is coming in a later sprint')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The button is switched off while signing in, to stop double taps.
    final bool isSigningIn = context.watch<AuthViewModel>().isLoading;

    return Scaffold(
      backgroundColor: AuthColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------- Wordmark ----------
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AuthColors.primaryContainer.withValues(
                          alpha: 0.55,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.fitness_center,
                        size: 18,
                        color: AuthColors.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Resolve',
                      style: TextStyle(
                        color: AuthColors.onSurface,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                // ---------- Heading ----------
                const Text(
                  'Welcome back',
                  style: TextStyle(
                    color: AuthColors.onSurface,
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.4,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Sign in to pick up where you left off. '
                  'Your plans, logs and progress are synced.',
                  style: TextStyle(
                    color: AuthColors.onSurfaceVariant,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),

                // ---------- Email ----------
                _buildLabel('Email'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _fieldDecoration(
                    hint: 'you@example.com',
                    icon: Icons.alternate_email,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!value.contains('@') || !value.contains('.')) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // ---------- Password ----------
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildLabel('Password'),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.forgotPassword);
                      },
                      child: const Text(
                        'Forgot password?',
                        style: TextStyle(
                          color: AuthColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _hidePassword,
                  decoration: _fieldDecoration(
                    hint: 'Your password',
                    icon: Icons.lock_outline,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _hidePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AuthColors.onSurfaceVariant.withValues(
                          alpha: 0.75,
                        ),
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _hidePassword = !_hidePassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),

                // ---------- Keep session active ----------
                Row(
                  children: [
                    Checkbox(
                      value: _keepSessionActive,
                      activeColor: AuthColors.primary,
                      visualDensity: VisualDensity.compact,
                      onChanged: (value) {
                        setState(() {
                          _keepSessionActive = value ?? false;
                        });
                      },
                    ),
                    const Text(
                      'Keep me signed in',
                      style: TextStyle(
                        color: AuthColors.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ---------- Sign in button ----------
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: isSigningIn ? null : _signIn,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AuthColors.primaryContainer,
                      foregroundColor: AuthColors.onPrimaryContainer,
                      disabledBackgroundColor: AuthColors.primaryContainer
                          .withValues(alpha: 0.55),
                      disabledForegroundColor: AuthColors.onPrimaryContainer
                          .withValues(alpha: 0.7),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: isSigningIn
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AuthColors.onPrimaryContainer,
                            ),
                          )
                        : const Text(
                            'Sign in',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 24),

                // ---------- Divider ----------
                Row(
                  children: [
                    const Expanded(
                      child: Divider(color: AuthColors.border, height: 1),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'or continue with',
                        style: TextStyle(
                          color: AuthColors.onSurfaceVariant.withValues(
                            alpha: 0.85,
                          ),
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Divider(color: AuthColors.border, height: 1),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ---------- Social sign-in ----------
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _showComingSoon('Google sign-in'),
                        child: const SocialMediaCard(
                          imagePath: 'assets/images/google_logo.png',
                          label: 'Google',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _showComingSoon('Apple sign-in'),
                        child: const SocialMediaCard(
                          imagePath: 'assets/images/apple_logo.png',
                          label: 'Apple',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // ---------- Register link ----------
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    const Text(
                      'New to Resolve? ',
                      style: TextStyle(
                        color: AuthColors.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.register);
                      },
                      child: const Text(
                        'Create account',
                        style: TextStyle(
                          color: AuthColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Helpers ----------
  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AuthColors.onSurfaceVariant,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: AuthColors.onSurfaceVariant.withValues(alpha: 0.55),
        fontSize: 14,
      ),
      prefixIcon: Icon(
        icon,
        size: 20,
        color: AuthColors.onSurfaceVariant.withValues(alpha: 0.75),
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AuthColors.surfaceContainer,
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: border(AuthColors.primary.withValues(alpha: 0.45), 1.5),
      errorBorder: border(AuthColors.error),
      focusedErrorBorder: border(AuthColors.error, 1.5),
      errorStyle: const TextStyle(fontSize: 12, height: 1.3),
    );
  }
}
