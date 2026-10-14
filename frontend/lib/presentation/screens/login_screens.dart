import 'package:dio/dio.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:frontend/core/theme/system_colors.dart';
import 'package:frontend/data/api_service.dart';
import 'package:frontend/presentation/screens/Register_screens.dart';
import 'package:frontend/presentation/screens/main_shell.dart';
import 'package:frontend/presentation/screens/Forgot_password_screens.dart';
import 'package:frontend/core/utils/snackbar_helper.dart';

class LoginScreens extends StatefulWidget {
  const LoginScreens({super.key});

  @override
  State<LoginScreens> createState() => _LoginScreensState();
}

class _LoginScreensState extends State<LoginScreens> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isCheckingAuth = true;

  @override
  void initState() {
    super.initState();
    _checkAutoLogin();
  }

  // check token cu con song ko, con => nhay thang vao app, het han => hien form login
  Future<void> _checkAutoLogin() async {
    final token = await ApiService.getToken();
    if (token != null && token.isNotEmpty) {
      try {
        final res = await ApiService.getProfile();
        if (res.data['success'] == true) {
          if (mounted) {
            // pushReplacement: chuyen man hinh va xoa man cu khoi stack => ko back lai duoc
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const MainShell()),
            );
            return;
          }
        }
      } catch (_) {
        await ApiService.removeToken();
      }
    }
    if (mounted) {
      setState(() => _isCheckingAuth = false);
    }
  }

  Future<void> _handleLogin() async {
    final identifier = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (identifier.isEmpty || password.isEmpty) {
      SnackbarHelper.showWarning(context, 'Please fill in all fields!');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await ApiService.login(identifier, password);
      final data = response.data;

      if (data['success'] == true) {
        // luu token, lan sau mo app se tu dang nhap
        await ApiService.saveToken(data['token']);

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MainShell()),
          );
        }
      }
    } catch (e) {
      String message = 'Connection error!';
      if (e is DioException && e.response != null) {
        message = e.response?.data['message'] ?? 'Login failed!';
      }
      if (mounted) {
        SnackbarHelper.showError(context, message);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingAuth) {
      return const Scaffold(
        backgroundColor: SystemColors.black,
        body: Center(child: CircularProgressIndicator(color: SystemColors.neonCyan)),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                  image: AssetImage('assets/Design/login_bg_2.png'),
                  fit: BoxFit.cover,
              )
            ),
          ),
          const Positioned(
            left: 8,
            bottom: 50,
            child: RotatedBox(
              quarterTurns: 3,
              child: Text(
                'SYSTEM TATUS: ACTIVE // SESSION: [OPEN]',
                style: TextStyle(
                  color: Color(0xFF333340),
                  fontSize: 10,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // ----Tiêu đề----
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'TASKQUEST',
                        style: TextStyle(
                          fontFamily: 'MaterialTheories1',
                          color: SystemColors.neonCyan,
                          fontSize: 50,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 10,
                          shadows: [
                            Shadow(color: SystemColors.neonCyan, blurRadius: 12),
                            Shadow(color: SystemColors.neonCyan, blurRadius: 20),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),
                    Text(
                      'SYSTEM LOGIN',
                      style: TextStyle(
                        color: SystemColors.textSecondary,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 100),

                    // ----Ô Email/Username-----
                    Container(
                      decoration: ShapeDecoration(
                        color: SystemColors.panelBg,
                        shape: BeveledRectangleBorder(
                          side: const BorderSide(
                            color: SystemColors.neonCyan,
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: TextField(
                        controller: _emailController, // GẮN controller
                        style: TextStyle(
                          color: SystemColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Email or Username',
                          hintStyle: TextStyle(color: SystemColors.textSecondary),
                          prefixIcon: Icon(
                            Icons.email_outlined,
                            color: SystemColors.neonCyan,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),

                    SizedBox(height: 30),
                    // ----Ô Password----
                    Container(
                      decoration: ShapeDecoration(
                        color: SystemColors.panelBg,
                        shape: BeveledRectangleBorder(
                          side: const BorderSide(
                            color: SystemColors.neonCyan,
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: TextField(
                        controller: _passwordController, // GẮN controller
                        obscureText: true,
                        style: TextStyle(color: SystemColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Password',
                          hintStyle: TextStyle(color: SystemColors.textSecondary),
                          prefixIcon: Icon(
                            Icons.lock_outline,
                            color: SystemColors.neonCyan,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),

                    SizedBox(height: 32),
                    // ----Nút Đăng nhập----
                    Container(
                      width: double.infinity,
                      height: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        gradient: const LinearGradient(
                          colors: [SystemColors.neonCyan, SystemColors.action],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: SystemColors.neonCyanDim,
                            blurRadius: 16,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin, // GẮN hàm login
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 24, height: 24,
                                child: CircularProgressIndicator(
                                  color: SystemColors.black, strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'LOGIN',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: SystemColors.black,
                                  letterSpacing: 2,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    // ----Forgot Password Link----
                    GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordScreens()));
                      },
                      child: const Text('Forgot Password?',
                        style: TextStyle(color: SystemColors.neonCyan, fontSize: 14, decoration: TextDecoration.underline)),
                    ),
                    const SizedBox(height: 24),

                    // ----Link Đăng ký----
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RegisterScreens()),
                        );
                      },
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(color: SystemColors.textSecondary, fontSize: 16),
                          children: [
                            const TextSpan(text: 'No account? '),
                            TextSpan(
                              text: ' Register',
                              style: const TextStyle(
                                color: SystemColors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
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
}
