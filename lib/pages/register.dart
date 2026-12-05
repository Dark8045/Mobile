import 'package:flutter/material.dart';

import '../app_state.dart';
import '../components/auth_page_layout.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _showPassword = false;
  String _role = 'Patient';

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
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
            'Registration is a UI preview. No account data is sent or saved.',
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

      eyebrow: state.translate('Get started with care'),
      title: state.translate('Create your account'),
      description: state.translate(
        'Tell us who you are so we can connect the right people with trusted home care.',
      ),
      panelEyebrow: state.translate('Care that comes home'),
      panelTitle: state.translate('Find the right support for every day.'),
      panelDescription: state.translate(
        'Create an account to request dependable home care or offer your skills to patients who need support.',
      ),
      form: Form(

        key: _formKey,
        child: Column(

          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(

              builder: (context, constraints) {
                if (constraints.maxWidth < 380) {
                  return Column(

                    children: [
                      _field(
                        controller: _firstNameController,
                        label: state.translate('First name'),
                        hint: state.translate('First name'),
                        validator: _requiredValidator(
                          state.translate('Enter your first name.'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _field(
                        controller: _lastNameController,
                        label: state.translate('Last name'),
                        hint: state.translate('Last name'),
                        validator: _requiredValidator(
                          state.translate('Enter your last name.'),
                        ),
                      ),
                    ],
                  );
                }
                return Row(

                  children: [
                    Expanded(

                      child: _field(
                        controller: _firstNameController,
                        label: state.translate('First name'),
                        hint: state.translate('First name'),
                        validator: _requiredValidator(
                          state.translate('Enter your first name.'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(

                      child: _field(
                        controller: _lastNameController,
                        label: state.translate('Last name'),
                        hint: state.translate('Last name'),
                        validator: _requiredValidator(
                          state.translate('Enter your last name.'),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            _field(

              controller: _emailController,
              label: state.translate('Email address'),
              hint: 'you@example.com',
              keyboardType: TextInputType.emailAddress,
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
            const SizedBox(height: 16),
            LayoutBuilder(

              builder: (context, constraints) {
                final phone = _field(
                  controller: _phoneController,
                  label: state.translate('Phone number'),
                  hint: state.translate('Your phone number'),
                  keyboardType: TextInputType.phone,
                  validator: _requiredValidator(
                    state.translate('Enter your phone number.'),
                  ),
                );
                final role = _RoleField(
                  value: _role,
                  foreground: foreground,
                  accent: state.accentColor,
                  onChanged: (value) => setState(() => _role = value),
                );
                if (constraints.maxWidth < 380) {
                  return Column(

                    children: [phone, const SizedBox(height: 16), role],
                  );
                }
                return Row(

                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: phone,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: role,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            _field(

              controller: _passwordController,
              label: state.translate('Password'),
              hint: state.translate('Create a password'),
              obscureText: !_showPassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              suffix: TextButton(

                onPressed: () => setState(() => _showPassword = !_showPassword),
                child: Text(state.translate(_showPassword ? 'Hide' : 'Show')),
              ),
              validator: (value) {
                if ((value ?? '').length < 8) {
                  return state.translate('Use at least 8 characters.');
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            SizedBox(

              height: 50,
              child: FilledButton(

                onPressed: _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: state.accentColor,
                  foregroundColor: foreground,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                child: Text(state.translate('Create account')),
              ),
            ),
            const SizedBox(height: 22),
            Wrap(

              alignment: WrapAlignment.center,
              children: [
                Text(

                  state.translate('Already have an account? '),
                  style: TextStyle(color: muted, fontSize: 14),
                ),
                TextButton(

                  onPressed: () =>
                      Navigator.of(context).pushReplacementNamed('/L'),
                  style: TextButton.styleFrom(
                    foregroundColor: state.accentColor,
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    state.translate('Login'),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String? Function(String?) _requiredValidator(String message) {
    return (value) => (value?.trim().isNotEmpty ?? false) ? null : message;
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    bool obscureText = false,
    Widget? suffix,
    ValueChanged<String>? onSubmitted,
  }) {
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
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: foreground.withValues(alpha: 0.45)),
            filled: true,
            fillColor: state.backgroundColor.withValues(alpha: 0.35),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
            ),
            suffixIcon: suffix,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(
                color: state.accentColor.withValues(alpha: 0.3),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(
                color: state.accentColor.withValues(alpha: 0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: state.accentColor, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _RoleField extends StatelessWidget {
  const _RoleField({
    required this.value,
    required this.foreground,
    required this.accent,
    required this.onChanged,
  });

  final String value;
  final Color foreground;
  final Color accent;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final state = CarePulseScope.of(context);
    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(

          state.translate('I am joining as'),
          style: TextStyle(
            color: foreground,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(

          initialValue: value,
          dropdownColor: state.cardColor,
          style: TextStyle(color: foreground, fontSize: 14),
          decoration: InputDecoration(
            filled: true,
            fillColor: state.backgroundColor.withValues(alpha: 0.35),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 4,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: accent.withValues(alpha: 0.3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: accent.withValues(alpha: 0.3)),
            ),
          ),
          items: [
            DropdownMenuItem(

              value: 'Patient',
              child: Text(state.translate('Patient')),
            ),
            DropdownMenuItem(

              value: 'Caregiver',
              child: Text(state.translate('Caregiver')),
            ),
          ],
          onChanged: (nextValue) {
            if (nextValue != null) onChanged(nextValue);
          },
        ),
      ],
    );
  }
}
