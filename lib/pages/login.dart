import 'package:flutter/material.dart';

import '../app_state.dart';
import '../components/auth_page_layout.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _showPassword = false;
  bool _keepSignedIn = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final translate = CarePulseScope.of(context).translate;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          translate(
            'Sign-in is a UI preview. No account data is sent or saved.',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = CarePulseScope.of(context);
    final foreground = state.darkMode
        ? const Color(0xFFF5EADB)
        : const Color(0xFF172638);
    final muted = foreground.withValues(alpha: 0.7);

    return AuthPageLayout(

      eyebrow: state.translate('Your care account'),
      title: state.translate('Welcome back'),
      description: state.translate(
        'Sign in to arrange and manage trusted care at home.',
      ),
      panelEyebrow: state.translate('Care at home, when you need it'),
      panelTitle: state.translate('Trusted support for everyday care.'),
      panelDescription: state.translate(
        'Sign in to request care, manage visits, or continue supporting patients in your community.',
      ),
      form: Form(

        key: _formKey,
        child: Column(

          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AuthField(

              controller: _emailController,
              label: state.translate('Email address'),
              hint: 'you@example.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) {
                  return state.translate('Enter your email address.');
                }
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                  return state.translate('Enter a valid email address.');
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            _AuthField(

              controller: _passwordController,
              label: state.translate('Password'),
              hint: state.translate('Enter your password'),
              obscureText: !_showPassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              suffix: TextButton(

                onPressed: () => setState(() => _showPassword = !_showPassword),
                child: Text(state.translate(_showPassword ? 'Hide' : 'Show')),
              ),
              validator: (value) => (value ?? '').isEmpty
                  ? state.translate('Enter your password.')
                  : null,
            ),
            const SizedBox(height: 8),
            Row(

              children: [
                Checkbox(

                  value: _keepSignedIn,
                  onChanged: (value) =>
                      setState(() => _keepSignedIn = value ?? false),
                  activeColor: state.accentColor,
                  checkColor: foreground,
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                Expanded(
                  child: GestureDetector(

                    onTap: () => setState(() => _keepSignedIn = !_keepSignedIn),
                    child: Padding(

                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        state.translate('Keep me signed in'),
                        style: TextStyle(color: muted, fontSize: 14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _PrimaryButton(

              label: state.translate('Sign in'),
              onPressed: _submit,
              foreground: foreground,
              background: state.accentColor,
            ),
            const SizedBox(height: 22),
            Wrap(

              alignment: WrapAlignment.center,
              children: [
                Text(

                  state.translate('Don’t have an account? '),
                  style: TextStyle(color: muted, fontSize: 14),
                ),
                _TextLink(

                  label: state.translate('Sign up for free'),
                  onPressed: () =>
                      Navigator.of(context).pushReplacementNamed('/RG'),
                  color: state.accentColor,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthField extends StatelessWidget {
  const _AuthField({
    required this.controller,
    required this.label,
    required this.validator,
    this.hint,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.suffix,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final Widget? suffix;
  final String? Function(String?) validator;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final state = CarePulseScope.of(context);
    final foreground = state.darkMode
        ? const Color(0xFFF5EADB)
        : const Color(0xFF172638);
    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(

          label,
          style: TextStyle(
            color: foreground,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(

          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          obscureText: obscureText,
          validator: validator,
          onFieldSubmitted: onSubmitted,
          style: TextStyle(color: foreground, fontSize: 14),
          decoration: _fieldDecoration(
            state,
            hint,
          ).copyWith(suffixIcon: suffix),
        ),
      ],
    );
  }
}

InputDecoration _fieldDecoration(CarePulseState state, String? hint) {
  final foreground = state.darkMode
      ? const Color(0xFFF5EADB)
      : const Color(0xFF172638);
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: foreground.withValues(alpha: 0.45)),
    filled: true,
    fillColor: state.backgroundColor.withValues(alpha: 0.35),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: BorderSide(color: state.accentColor.withValues(alpha: 0.3)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: BorderSide(color: state.accentColor.withValues(alpha: 0.3)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: BorderSide(color: state.accentColor, width: 1.5),
    ),
  );
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.onPressed,
    required this.foreground,
    required this.background,
  });

  final String label;
  final VoidCallback onPressed;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return SizedBox(

      height: 50,
      child: FilledButton(

        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        child: Text(label),
      ),
    );
  }
}

class _TextLink extends StatelessWidget {
  const _TextLink({
    required this.label,
    required this.onPressed,
    required this.color,
  });

  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TextButton(

      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(

        label,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
