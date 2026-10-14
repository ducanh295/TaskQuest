import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../core/theme/system_colors.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../data/api_service.dart';
import 'login_screens.dart';

class ProfileContent extends StatefulWidget {
  const ProfileContent({super.key});

  @override
  State<ProfileContent> createState() => _ProfileContentState();
}

class _ProfileContentState extends State<ProfileContent> {
  Map<String, dynamic>? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final res = await ApiService.getProfile();
      if (mounted) setState(() { _user = res.data['data']; _isLoading = false; });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: SystemColors.panelBg,
        title: const Text('Logout?', style: TextStyle(color: SystemColors.neonCyan)),
        content: const Text('Are you sure you want to logout?',
          style: TextStyle(color: SystemColors.textPrimary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: SystemColors.textSecondary))),
          TextButton(onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout', style: TextStyle(color: SystemColors.error))),
        ],
      ),
    );

    if (confirm == true) {
      await ApiService.removeToken();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreens()),
          (route) => false,
        );
      }
    }
  }

  void _showChangePasswordDialog() {
    final curPassCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return AlertDialog(
              backgroundColor: SystemColors.panelBg,
              title: const Text('Change Password', style: TextStyle(color: SystemColors.neonCyan)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: curPassCtrl,
                    obscureText: true,
                    style: const TextStyle(color: SystemColors.textPrimary),
                    decoration: const InputDecoration(labelText: 'Current Password', labelStyle: TextStyle(color: SystemColors.textSecondary)),
                  ),
                  TextField(
                    controller: newPassCtrl,
                    obscureText: true,
                    style: const TextStyle(color: SystemColors.textPrimary),
                    decoration: const InputDecoration(labelText: 'New Password', labelStyle: TextStyle(color: SystemColors.textSecondary)),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isLoading ? null : () => Navigator.pop(ctx),
                  child: const Text('Cancel', style: TextStyle(color: SystemColors.textSecondary)),
                ),
                TextButton(
                  onPressed: isLoading ? null : () async {
                    if (curPassCtrl.text.isEmpty || newPassCtrl.text.isEmpty) return;
                    setState(() => isLoading = true);
                    try {
                      final res = await ApiService.changePassword(curPassCtrl.text, newPassCtrl.text);
                      if (res.data['success'] == true) {
                        Navigator.pop(ctx);
                        if (mounted) {
                          SnackbarHelper.showSuccess(context, 'Password changed!');
                        }
                      }
                    } catch (e) {
                      String msg = 'Failed';
                      if (e is DioException && e.response != null) msg = e.response?.data['message'] ?? msg;
                      if (mounted) SnackbarHelper.showError(context, msg);
                    } finally {
                      setState(() => isLoading = false);
                    }
                  },
                  child: isLoading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator()) : const Text('Change', style: TextStyle(color: SystemColors.neonCyan)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEditProfileDialog() {
    final nameCtrl = TextEditingController(text: _user?['username'] ?? '');
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return AlertDialog(
              backgroundColor: SystemColors.panelBg,
              title: const Text('Edit Profile', style: TextStyle(color: SystemColors.neonCyan)),
              content: TextField(
                controller: nameCtrl,
                style: const TextStyle(color: SystemColors.textPrimary),
                decoration: const InputDecoration(labelText: 'Username', labelStyle: TextStyle(color: SystemColors.textSecondary)),
              ),
              actions: [
                TextButton(
                  onPressed: isLoading ? null : () => Navigator.pop(ctx),
                  child: const Text('Cancel', style: TextStyle(color: SystemColors.textSecondary)),
                ),
                TextButton(
                  onPressed: isLoading ? null : () async {
                    if (nameCtrl.text.isEmpty) return;
                    setState(() => isLoading = true);
                    try {
                      final res = await ApiService.updateProfile({'username': nameCtrl.text});
                      if (res.data['success'] == true) {
                        Navigator.pop(ctx);
                        if (mounted) {
                          SnackbarHelper.showSuccess(context, 'Profile updated!');
                          _loadProfile();
                        }
                      }
                    } catch (e) {
                      String msg = 'Failed';
                      if (e is DioException && e.response != null) msg = e.response?.data['message'] ?? msg;
                      if (mounted) SnackbarHelper.showError(context, msg);
                    } finally {
                      setState(() => isLoading = false);
                    }
                  },
                  child: isLoading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator()) : const Text('Save', style: TextStyle(color: SystemColors.neonCyan)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: SystemColors.neonCyan));
    }

    return Stack(
      children: [
        // Background
        Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: const AssetImage('assets/Design/Dashboard_bg.png'),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(SystemColors.black.withValues(alpha: 0.4), BlendMode.darken),
            ),
          ),
        ),
        SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadProfile,
            color: SystemColors.neonCyan,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  // Title
                  const Text('[ PROFILE ]',
                    style: TextStyle(color: SystemColors.neonCyan, fontSize: 28,
                      fontFamily: 'SVN-Agency', fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                      shadows: [Shadow(color: SystemColors.neonCyan, blurRadius: 12)])),

                  const SizedBox(height: 24),
                  // Avatar + Name
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: SystemColors.neonCyan, width: 4),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: SystemColors.neonCyan.withValues(alpha: 0.5), blurRadius: 20, spreadRadius: 4),
                          ],
                        ),
                        child: const CircleAvatar(
                          radius: 50, backgroundColor: SystemColors.panelBg,
                          child: Icon(Icons.person, size: 45, color: SystemColors.neonCyan),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(_user?['username'] ?? 'User',
                                style: const TextStyle(color: SystemColors.white, fontSize: 22,
                                  fontWeight: FontWeight.bold, letterSpacing: 3)),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: _showEditProfileDialog,
                                child: const Icon(Icons.edit, color: SystemColors.neonCyan, size: 18),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text((_user?['title'] ?? 'Shadow Soldier').toString().toUpperCase(),
                            style: TextStyle(color: SystemColors.neonCyan, fontSize: 13, letterSpacing: 2,
                              shadows: [Shadow(color: SystemColors.neonCyan, blurRadius: 8)])),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              border: Border.all(color: SystemColors.neonCyan, width: 1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text('LV. ${_user?['level'] ?? 1}',
                              style: const TextStyle(color: SystemColors.neonCyan, fontSize: 14)),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                  // Stats
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: SystemColors.panelBg,
                      border: Border.all(color: SystemColors.neonCyan, width: 3),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [BoxShadow(color: SystemColors.neonCyan.withValues(alpha: 0.3), blurRadius: 10)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('[ STATUS ]', style: TextStyle(color: SystemColors.neonCyan, fontSize: 16,
                          fontWeight: FontWeight.bold, letterSpacing: 2)),
                        const SizedBox(height: 16),
                        _buildStatRow('HP', _user?['hp'] ?? 0, _user?['hp_max'] ?? 100, SystemColors.hpRed),
                        const SizedBox(height: 12),
                        _buildStatRow('Energy', _user?['energy'] ?? 0, _user?['energy_max'] ?? 100, SystemColors.energyCyan),
                        const SizedBox(height: 12),
                        _buildStatRow('EXP', _user?['exp'] ?? 0, _user?['exp_max'] ?? 100, SystemColors.expWhite),
                        const SizedBox(height: 12),
                        _buildStatRow('Gold', _user?['gold'] ?? 0, 999, SystemColors.goldYellow),
                        const SizedBox(height: 12),
                        Row(children: [
                          const Icon(Icons.shield, color: SystemColors.neonCyan, size: 20),
                          const SizedBox(width: 8),
                          Text('Shield: ${_user?['shield_count'] ?? 0}',
                            style: const TextStyle(color: SystemColors.neonCyan, fontSize: 14)),
                        ]),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                  // Achievements
                  const Align(alignment: Alignment.centerLeft,
                    child: Text('ACHIEVEMENTS', style: TextStyle(color: SystemColors.white, fontSize: 16,
                      fontWeight: FontWeight.bold, letterSpacing: 2))),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildBadge(Icons.star, 'First Quest', SystemColors.goldYellow),
                      _buildBadge(Icons.bolt, 'Speed Run', SystemColors.neonCyan),
                      _buildBadge(Icons.shield, 'Survivor', SystemColors.neonCyan),
                    ],
                  ),

                  const SizedBox(height: 40),
                  // Change Password
                  SizedBox(
                    width: double.infinity, height: 50,
                    child: ElevatedButton(
                      onPressed: _showChangePasswordDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                          side: const BorderSide(color: SystemColors.neonCyan, width: 1),
                        ),
                      ),
                      child: const Text('CHANGE PASSWORD', style: TextStyle(color: SystemColors.neonCyan,
                        fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Logout
                  SizedBox(
                    width: double.infinity, height: 50,
                    child: ElevatedButton(
                      onPressed: _handleLogout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SystemColors.error.withValues(alpha: 0.8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                          side: const BorderSide(color: SystemColors.error, width: 1),
                        ),
                      ),
                      child: const Text('LOGOUT', style: TextStyle(color: SystemColors.textPrimary,
                        fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2)),
                    ),
                  ),
                  const SizedBox(height: 100), // space cho navbar
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatRow(String label, dynamic value, dynamic max, Color color) {
    final v = (value is int) ? value : (value as num).toInt();
    final m = (max is int) ? max : (max as num).toInt();
    return Row(
      children: [
        SizedBox(width: 60, child: Text(label, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold))),
        SizedBox(width: 50, child: Text('$v/$m', style: const TextStyle(color: SystemColors.white, fontSize: 12))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: m > 0 ? v / m : 0,
              backgroundColor: SystemColors.panelBg,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBadge(IconData icon, String title, Color color) {
    return Column(children: [
      Container(
        width: 60, height: 60,
        decoration: BoxDecoration(
          color: SystemColors.panelBg,
          border: Border.all(color: color, width: 3),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 18)],
        ),
        child: Icon(icon, color: color, size: 30),
      ),
      const SizedBox(height: 4),
      Text(title, style: TextStyle(color: color, fontSize: 10)),
    ]);
  }
}
