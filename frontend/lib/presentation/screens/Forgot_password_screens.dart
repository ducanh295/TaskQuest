import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import '../../core/theme/system_colors.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../data/api_service.dart';

class ForgotPasswordScreens extends StatefulWidget {
  const ForgotPasswordScreens({super.key});

  @override
  State<ForgotPasswordScreens> createState() => _ForgotPasswordScreensState();
}

class _ForgotPasswordScreensState extends State<ForgotPasswordScreens> {
  int _step = 1; // 1: Nhập Email, 2: Nhập OTP + Pass mới
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();

  bool _isLoading = false;
  int _countdown = 0;
  Timer? _timer;

  void _startCountdown() {
    setState(() => _countdown = 60);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _handleSendEmail() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showSnack('Please enter your email!');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final res = await ApiService.forgotPassword(email);
      if (res.data['success'] == true) {
        _showSnack('OTP sent to your email!', isSuccess: true);
        setState(() => _step = 2);
        _startCountdown();
      }
    } catch (e) {
      _handleError(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleResetPassword() async {
    final email = _emailController.text.trim();
    final otp = _otpController.text.trim();
    final newPass = _newPasswordController.text.trim();

    if (otp.isEmpty || newPass.isEmpty) {
      _showSnack('Please fill all fields!');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final res = await ApiService.resetPassword(email, otp, newPass);
      if (res.data['success'] == true) {
        _showSnack('Password reset successfully! Please login.', isSuccess: true);
        Navigator.pop(context); // Quay về trang login
      }
    } catch (e) {
      _handleError(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleResendCode() async {
    if (_countdown > 0) return;
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.forgotPassword(_emailController.text.trim());
      if (res.data['success'] == true) {
        _showSnack('Code resent to your email!', isSuccess: true);
        _startCountdown();
      }
    } catch (e) {
      _handleError(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _handleError(dynamic e) {
    String msg = 'Connection error!';
    if (e is DioException && e.response != null) {
      msg = e.response?.data['message'] ?? 'Failed!';
    }
    _showSnack(msg);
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
    _timer?.cancel();
    _emailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/Design/Login_bg.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: SystemColors.neonCyan),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(height: 20),
                  const Center(
                    child: Text('RESET PASSWORD',
                      style: TextStyle(color: SystemColors.neonCyan, fontSize: 32,
                        fontFamily: 'SVN-Agency', fontWeight: FontWeight.bold, letterSpacing: 4,
                        shadows: [Shadow(color: SystemColors.neonCyan, blurRadius: 10)])),
                  ),
                  const SizedBox(height: 40),

                  if (_step == 1) ...[
                    const Text('Enter your email to receive an OTP code:',
                      style: TextStyle(color: SystemColors.textSecondary, fontSize: 14)),
                    const SizedBox(height: 16),
                    _buildTextField(_emailController, 'Email', Icons.email),
                    const SizedBox(height: 32),
                    _buildButton('SEND OTP', _handleSendEmail),
                  ] else ...[
                    Text('Email: ${_emailController.text}',
                      style: const TextStyle(color: SystemColors.textSecondary, fontSize: 14)),
                    const SizedBox(height: 16),
                    _buildTextField(_otpController, '6-Digit OTP', Icons.security),
                    const SizedBox(height: 16),
                    _buildTextField(_newPasswordController, 'New Password', Icons.lock, isPassword: true),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _countdown == 0 ? _handleResendCode : null,
                        child: Text(_countdown > 0 ? 'Resend in ${_countdown}s' : 'Resend Code',
                          style: TextStyle(color: _countdown > 0 ? SystemColors.textSecondary : SystemColors.neonCyan)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildButton('RESET PASSWORD', _handleResetPassword),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String hint, IconData icon, {bool isPassword = false}) {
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
        obscureText: isPassword,
        style: const TextStyle(color: SystemColors.textPrimary),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: SystemColors.neonCyan),
          hintText: hint, hintStyle: const TextStyle(color: SystemColors.textSecondary),
          border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none,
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
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        child: _isLoading
            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: SystemColors.black, strokeWidth: 2))
            : Text(text, style: const TextStyle(color: SystemColors.black, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2)),
      ),
    );
  }
}
