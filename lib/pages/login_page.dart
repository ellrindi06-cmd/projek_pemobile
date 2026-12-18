import 'package:firebase_auth/firebase_auth.dart' as fb;
import '../services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_colors.dart';
import '../utils/validators.dart';
import '../state/account_state.dart';
import '../storage/settings_storage.dart';
import 'register_page.dart';


class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool loginSuccess = false;
  bool isLoading = false;

  String message = '';
  int failedAttempts = 0;

  // Memuat NIM terakhir ketika halaman Login dibuka.
  @override
  void initState() {
    super.initState();
    _loadLastEmail();
  }
  Future<void> _loadLastEmail() async {
  final email = await SettingsStorage().getLastEmail();
  if (!mounted || email == null) return;
  emailController.text = email;
}

  Future<void> submitLogin() async { 
  final isValid = formKey.currentState!.validate(); 
  if (!isValid) { 
    setState(() { 
      loginSuccess = false; 
      message = ''; 
    }); 
    return; 
  } 
  
  final account = context.read<AccountState>(); 
  final email = emailController.text.trim(); 
  
  setState(() => isLoading = true); 
  final error = await account.login(email, passwordController.text); 
  if (!mounted) return; 
  
  setState(() { 
    isLoading = false; 
    loginSuccess = error == null; 
    message = error ?? ''; 
  }); 
  if (error != null) return; 
  
  SettingsStorage().setLastEmail(email); 
  Navigator.popUntil(context, (route) => route.isFirst); 
  }

    // Mengirim email pengaturan ulang kata sandi.
  Future<void> forgotPassword() async {
    final email = emailController.text.trim();
    final messenger = ScaffoldMessenger.of(context);

    if (email.isEmpty || !email.contains('@')) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Isi email yang valid terlebih dahulu'),
        ),
      );
      return;
    }

    try {
      await AuthService().sendPasswordReset(email);
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Tautan pengaturan ulang kata sandi telah dikirim',
          ),
        ),
      );
    } on fb.FirebaseAuthException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(AuthService.messageFor(e))),
      );
    }
  }
  
  // Membuka halaman registrasi.
  void openRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterPage()),
    );
  }
  // Mengosongkan form login.
  void resetLogin() {
    if (isLoading) return;

    formKey.currentState?.reset();

    emailController.clear();
    passwordController.clear();

    setState(() {
      obscurePassword = true;
      loginSuccess = false;
      message = '';
      failedAttempts = 0;
    });

    FocusScope.of(context).unfocus();
  }

  // Dekorasi input.
  InputDecoration inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 11,
        color: AppColors.secondaryText,
      ),
      prefixIcon: Icon(
        icon,
        size: 19,
        color: AppColors.secondaryText,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.transparent,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 13,
      ),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(
          color: Color(0xFFD9CFC8),
        ),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(
          color: AppColors.primary,
          width: 1.5,
        ),
      ),
      errorBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: const UnderlineInputBorder(
        borderSide: BorderSide(
          color: Colors.red,
          width: 1.5,
        ),
      ),
      errorStyle: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 9,
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    final cardColor = isDarkMode
        ? AppColors.darkSurface
        : const Color(0xFFFFF1E7);

    final textColor = isDarkMode
        ? AppColors.darkText
        : AppColors.text;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 18,
          ),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
        title: const Text(
          'Login',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 20,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 380,
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(
                  24,
                  28,
                  24,
                  20,
                ),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDarkMode ? 0.18 : 0.08,
                      ),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.login_rounded,
                        size: 52,
                        color: AppColors.primary,
                      ),

                      const SizedBox(height: 12),

                      Text(
                        'Masuk ke Akun',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),

                      const SizedBox(height: 26),

                      // Input NIM.
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: textColor,
                        ),
                        decoration: inputDecoration(
                          hint: 'Email',
                          icon: Icons.person_outline,
                        ),
                        validator: (value) { 
                        final text = value?.trim() ?? ''; 
                         if (text.isEmpty) return 'Email wajib diisi'; 
                         if (!text.contains('@')) return 'Format email tidak valid'; 
                         return null; 
                  
                        }, 
                      ),

                      

                      const SizedBox(height: 16),

                      // Input Kata Sandi.
                      TextFormField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => submitLogin(),
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: textColor,
                        ),
                        decoration: inputDecoration(
                          hint: 'Kata Sandi',
                          icon: Icons.lock_outline,
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 19,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ),
                        validator: validatePasswordInput,
                      ),

                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: isLoading ? null : forgotPassword,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Lupa kata sandi?',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Tombol Masuk.
                      SizedBox(
                        height: 45,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : submitLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                AppColors.secondary.withValues(alpha: 0.6),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Masuk',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Tombol Batal / Reset.
                      SizedBox(
                        height: 42,
                        child: OutlinedButton.icon(
                          onPressed: isLoading ? null : resetLogin,
                          icon: const Icon(
                            Icons.close,
                            size: 17,
                          ),
                          label: const Text(
                            'Batal',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(
                              color: AppColors.secondary,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      // Tombol Reset Form.
                      TextButton.icon(
                        onPressed: isLoading ? null : resetLogin,
                        icon: const Icon(
                          Icons.refresh,
                          size: 16,
                        ),
                        label: const Text(
                          'Reset Form',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 10,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                        ),
                      ),

                      // Pesan login.
                      if (message.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            message,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10,
                              color: loginSuccess
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),

                      // Jumlah percobaan gagal.
                      if (failedAttempts > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            'Percobaan gagal: $failedAttempts',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ),

                      const SizedBox(height: 18),

                      // Navigasi ke Register.
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            'Belum memiliki akun?',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10,
                            ),
                          ),
                          TextButton(
                            onPressed: isLoading ? null : openRegister,
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Daftar',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 10,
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
          ),
        ),
      ),
    );
  }
}