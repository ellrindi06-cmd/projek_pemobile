import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../utils/app_colors.dart';
import '../utils/validators.dart';
import '../models/user.dart';
import '../state/account_state.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _nimController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  // Proses registrasi menggunakan Provider dan SQLite.
  Future<void> _register() async {
    FocusScope.of(context).unfocus();

    if (_isLoading) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final account = context.read<AccountState>();
    final user = User(
      name: _nameController.text.trim(),
      nim: _nimController.text.trim(),
      email: _emailController.text.trim(),
      age: 18,
      role: 'Mahasiswa',
    );
    setState(() => _isLoading = true);
    final error = await account.register(user, _passwordController.text);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    Navigator.popUntil(context, (route) => route.isFirst);
  }

  // Reset form registrasi.
  void _resetForm() {
    if (_isLoading) return;

    _formKey.currentState?.reset();

    _nameController.clear();
    _nimController.clear();
    _emailController.clear();
    _passwordController.clear();
    _confirmPasswordController.clear();

    setState(() {
      _obscurePassword = true;
      _obscureConfirmPassword = true;
    });

    FocusScope.of(context).unfocus();
  }

  // Kembali ke halaman sebelumnya.
  void _backToWelcome() {
    if (_isLoading) return;

    Navigator.pop(context);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        automaticallyImplyLeading: false,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Registrasi',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),

                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: theme.brightness == Brightness.dark
                            ? 0.18
                            : 0.07,
                      ),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),

                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.person_add_alt_1_rounded,
                        size: 38,
                        color: AppColors.primary,
                      ),

                      const SizedBox(height: 6),

                      Text(
                        'Buat Akun',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontFamily: 'Poppins',
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        'Lengkapi data berikut untuk membuat akun.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 9,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Nama lengkap.
                      _label('Nama Lengkap'),

                      _field(
                        fieldKey: const Key('register_name'),
                        controller: _nameController,
                        hint: 'Nama lengkap',
                        validator: validateNameInput,
                      ),

                      // NIM.
                      _label('NIM'),

                      _field(
                        fieldKey: const Key('register_nim'),
                        controller: _nimController,
                        hint: 'Nomor induk mahasiswa',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: validateNimInput,
                      ),

                      // Email.
                      _label('Email'),

                      _field(
                        fieldKey: const Key('register_email'),
                        controller: _emailController,
                        hint: 'Email aktif',
                        keyboardType: TextInputType.emailAddress,
                        validator: validateEmailInput,
                      ),

                      // Kata sandi.
                      _label('Kata Sandi'),

                      _field(
                        fieldKey: const Key('register_password'),
                        controller: _passwordController,
                        hint: 'Minimal 6 karakter',
                        obscureText: _obscurePassword,
                        suffix: IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 18,
                            color: AppColors.primary,
                          ),
                        ),
                        validator: validatePasswordInput,
                      ),

                      // Konfirmasi kata sandi.
                      _label('Konfirmasi Kata Sandi'),

                      _field(
                        fieldKey: const Key('register_confirm_password'),
                        controller: _confirmPasswordController,
                        hint: 'Ulangi kata sandi',
                        obscureText: _obscureConfirmPassword,
                        suffix: IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            setState(() {
                              _obscureConfirmPassword =
                                  !_obscureConfirmPassword;
                            });
                          },
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 18,
                            color: AppColors.primary,
                          ),
                        ),
                        validator: (value) {
                          return validateConfirmPassword(
                            value,
                            _passwordController.text,
                          );
                        },
                      ),

                      const SizedBox(height: 14),

                      // Tombol Daftar.
                      SizedBox(
                        height: 36,
                        child: ElevatedButton(
                          key: const Key('register_submit'),
                          onPressed: _isLoading ? null : _register,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppColors.primary
                                .withValues(alpha: 0.6),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(7),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 17,
                                  width: 17,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Daftar',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),

                      // Tombol Reset Form.
                      const SizedBox(height: 4),

                      TextButton.icon(
                        onPressed: _isLoading ? null : _resetForm,
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text(
                          'Reset Form',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 10),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Kembali ke halaman sebelumnya.
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Sudah punya akun?',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),

                          TextButton(
                            onPressed: _isLoading ? null : _backToWelcome,
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Login',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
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
          ),
        ),
      ),
    );
  }

  // Label setiap field.
  Widget _label(String text) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 9, bottom: 3),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: colorScheme.onSurface,
        ),
      ),
    );
  }

  // Widget field input.
  Widget _field({
    Key?
    fieldKey, // ini untuk semua kolom agar key bisa ditambahkan melalui parameter fieldKey
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    bool obscureText = false,
    Widget? suffix,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return TextFormField(
      key: fieldKey,
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      obscureText: obscureText,
      validator: validator,

      style: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 10,
        color: colorScheme.onSurface,
      ),

      decoration: InputDecoration(
        hintText: hint,

        hintStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 9,
          color: colorScheme.onSurfaceVariant,
        ),

        suffixIcon: suffix,

        isDense: true,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),

        filled: true,

        fillColor: colorScheme.surfaceContainerHighest,

        border: UnderlineInputBorder(
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),

        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),

        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.primary, width: 1.5),
        ),

        errorStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 9),
      ),
    );
  }
}
