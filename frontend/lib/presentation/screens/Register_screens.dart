import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../core/theme/system_colors.dart';
import '../../data/api_service.dart';
import 'login_screens.dart';
import 'Forgot_password_screens.dart';
import '../../core/utils/snackbar_helper.dart';

class RegisterScreens extends StatefulWidget {
  const RegisterScreens({super.key});

  @override
  State<RegisterScreens> createState() => _RegisterScreensState();
}

class _RegisterScreensState extends State<RegisterScreens> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _otpController = TextEditingController();
  bool _isLoading = false;
  bool _showOtpField = false; // hiện ô nhập OTP sau khi đăng ký
  String _registeredEmail = '';

  Future<void> _handleRegister() async {
    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirm = _confirmController.text.trim();

    if (username.isEmpty || email.isEmpty || password.isEmpty) {
      _showSnack('Please fill in all fields!');
      return;
    }
    if (password != confirm) {
      _showSnack('Passwords do not match!');
      return;
    }
    if (password.length < 6) {
      _showSnack('Password must be at least 6 characters!');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ApiService.register(email, password, username);
      _registeredEmail = email;
      setState(() => _showOtpField = true);
      _showSnack('Verification code sent to $email', isSuccess: true);
    } catch (e) {
      _handleError(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleVerify() async {
    final code = _otpController.text.trim();
    if (code.isEmpty || code.length != 6) {
      _showSnack('Please enter 6-digit code!');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final response = await ApiService.verifyEmail(_registeredEmail, code);
      final data = response.data;
      if (data['success'] == true) {
        await ApiService.saveToken(data['token']);
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreens()),
          );
        }
      }
    } catch (e) {
      _handleError(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleResend() async {
    try {
      await ApiService.resendVerification(_registeredEmail);
      _showSnack('New code sent!', isSuccess: true);
    } catch (e) {
      _handleError(e);
    }
  }

  void _handleError(dynamic e) {
    String message = 'Connection error!';
    if (e is DioException && e.response != null) {
      message = e.response?.data['message'] ?? 'Request failed!';
    }
    _showSnack(message);
  }

  void _showSnack(String msg, {bool isSuccess = false}) {
    if (mounted) {
      if (isSuccess) {
        SnackbarHelper.showSuccess(context, msg);
      } else {
        SnackbarHelper.showError(context, msg);
      }
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Nền
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/Design/login_bg_1.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const Positioned(
            left: 8, bottom: 50,
            child: RotatedBox(
              quarterTurns: 3,
              child: Text('SYSTEM TATUS: ACTIVE // SESSION: [OPEN]',
                style: TextStyle(color: SystemColors.neonCyan, fontSize: 8, letterSpacing: 1)),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Tiêu đề
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('TASKQUEST',
                        style: TextStyle(
                          fontFamily: 'MaterialTheories2',
                          color: SystemColors.neonCyan, fontSize: 50,
                          fontWeight: FontWeight.bold, letterSpacing: 10,
                          shadows: [
                            Shadow(color: SystemColors.neonCyan, blurRadius: 12),
                            Shadow(color: SystemColors.neonCyan, blurRadius: 20),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(_showOtpField ? 'EMAIL VERIFICATION' : 'SYSTEM REGISTER',
                      style: const TextStyle(color: SystemColors.white, fontSize: 25, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 40),

                    // OTP mode hoặc Register mode
                    if (_showOtpField) ...[
                      Text('Enter the 6-digit code sent to\n$_registeredEmail',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: SystemColors.textSecondary, fontSize: 14)),
                      const SizedBox(height: 24),
                      _buildInputField(_otpController, 'Verification Code', Icons.verified_outlined, keyboard: TextInputType.number),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: _handleResend,
                        child: const Text('Resend Code', style: TextStyle(color: SystemColors.neonCyan, fontSize: 14)),
                      ),
                      const SizedBox(height: 32),
                      _buildButton('VERIFY', _handleVerify),
                    ] else ...[
                      _buildInputField(_usernameController, '| User Name', Icons.person),
                      const SizedBox(height: 20),
                      _buildInputField(_emailController, '| Email', Icons.email_outlined),
                      const SizedBox(height: 20),
                      _buildInputField(_passwordController, '| Password', Icons.lock_outline, obscure: true),
                      const SizedBox(height: 20),
                      _buildInputField(_confirmController, '| Confirm Password', Icons.lock_outline, obscure: true),
                      const SizedBox(height: 32),
                      _buildButton('REGISTER', _handleRegister),
                    ],

                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordScreens()));
                      },
                      child: const Text('Forgot Password?',
                        style: TextStyle(color: SystemColors.neonCyan, fontSize: 14, decoration: TextDecoration.underline)),
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: RichText(
                        text: const TextSpan(
                          style: TextStyle(color: SystemColors.textSecondary),
                          children: [
                            TextSpan(text: 'Already have account? '),
                            TextSpan(text: ' Login', style: TextStyle(color: SystemColors.white, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(TextEditingController ctrl, String hint, IconData icon,
      {bool obscure = false, TextInputType? keyboard}) {
    return Container(
      decoration: ShapeDecoration(
        color: SystemColors.panelBg,
        shape: BeveledRectangleBorder(
          side: const BorderSide(color: SystemColors.neonCyan, width: 1),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      child: TextField(
        controller: ctrl,
        obscureText: obscure,
        keyboardType: keyboard,
        style: const TextStyle(color: SystemColors.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: SystemColors.textSecondary),
          prefixIcon: Icon(icon, color: SystemColors.neonCyan),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildButton(String text, VoidCallback onPressed) {
    return Container(
      width: double.infinity, height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        gradient: const LinearGradient(colors: [SystemColors.neonCyan, SystemColors.action]),
        boxShadow: [BoxShadow(color: SystemColors.neonCyanDim, blurRadius: 16, spreadRadius: 4)],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        child: _isLoading
            ? const SizedBox(width: 24, height: 24,
                child: CircularProgressIndicator(color: SystemColors.black, strokeWidth: 2))
            : Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold,
                color: SystemColors.black, letterSpacing: 2)),
      ),
    );
  }
}