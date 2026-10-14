import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../widgets/character_display.dart';
import '../widgets/system_window_border.dart';
import '../../core/theme/system_colors.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../data/api_service.dart';
import '../widgets/level_up_overlay.dart';
import 'Edit_quest_screens.dart';

class DashboardContent extends StatefulWidget {
  // callback do MainShell truyen xuong de Dashboard goi nguoc len
  final VoidCallback? onGoToProfile; // bam avatar => chuyen tab Profile
  final VoidCallback? onQuestChanged; // quest thay doi => tab Quest tu refresh

  const DashboardContent({super.key, this.onGoToProfile, this.onQuestChanged});

  @override
  State<DashboardContent> createState() => DashboardContentState();
}

// State la bo nho cua widget, goi setState() => Flutter ve lai giao dien
class DashboardContentState extends State<DashboardContent> {
  Map<String, dynamic>? _user;
  List<dynamic> _quests = [];
  bool _isLoading = true;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    loadData();
    // moi 60 giay goi setState() de countdown tren card tu cap nhat
    _countdownTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  // goi API lay profile user va danh sach quest
  Future<void> loadData() async {
    setState(() => _isLoading = true);
    try {
      final profileRes = await ApiService.getProfile();
      final questsRes = await ApiService.getQuests();
      if (mounted) {
        final newUser = profileRes.data['data'];
        
        // dong bo voi admin panel: neu level tang (admin buff) => hien hieu ung Level-Up
        // addPostFrameCallback: doi Flutter ve xong frame roi moi show, tranh loi UI chua san sang
        if (_user != null && newUser['level'] > _user!['level']) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showLevelUpDialog(newUser);
          });
        }

        setState(() {
          _user = newUser;
          // chi lay quest active, completed/failed ko hien tren dashboard
          _quests = (questsRes.data['data'] as List)
              .where((q) => q['status'] == 'active')
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // vuot quest card sang phai => danh dau hoan thanh
  Future<void> _completeQuest(String questId) async {
    try {
      final res = await ApiService.completeQuest(questId);
      final data = res.data;
      if (mounted) {
        // rewarded = true: con energy => duoc thuong, false: het energy => ko thuong
        String msg = data['rewarded'] == true
            ? ' +${data['user']?['exp'] ?? 0} EXP | +${data['user']?['gold'] ?? 0} Gold'
            : '⚡ Quest done but no reward (no energy)';
        if (data['leveledUp'] == true) {
          _showLevelUpDialog(data['user']);
        } else {
          if (data['rewarded'] == true) {
            SnackbarHelper.showSuccess(context, msg);
          } else {
            SnackbarHelper.showWarning(context, msg);
          }
        }
        loadData();
      }
    } catch (e) {
      if (mounted) {
        String message = 'Connection error!';
        if (e is DioException && e.response != null) {
          message = e.response?.data['message'] ?? 'Failed!';
        }
        SnackbarHelper.showError(context, message);
      }
    }
  }

  // hien overlay Level-Up phu tren toan man hinh (ke ca BottomNav)
  void _showLevelUpDialog(Map<String, dynamic> userStats) {
    showLevelUpOverlay(context, userStats);
  }


  // hien hop thoai xac nhan truoc khi xoa
  Future<void> _deleteQuest(String questId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: SystemColors.panelBg,
        title: const Text('Delete Quest?', style: TextStyle(color: SystemColors.error)),
        content: const Text('This action cannot be undone.',
          style: TextStyle(color: SystemColors.textPrimary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: SystemColors.textSecondary))),
          TextButton(onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: SystemColors.error))),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await ApiService.deleteQuest(questId);
      if (mounted) {
        SnackbarHelper.showSuccess(context, 'Quest deleted');
        loadData();
      }
    } catch (e) {
      if (mounted) {
        String message = 'Error!';
        if (e is DioException && e.response != null) {
          message = e.response?.data['message'] ?? 'Failed!';
        }
        SnackbarHelper.showError(context, message);
      }
    }
  }

  // mau vien card theo do kho
  Color _getRankColor(String difficulty) {
    switch (difficulty) {
      case 'E': return SystemColors.rankEasy;
      case 'C': return SystemColors.rankMedium;
      case 'S': return SystemColors.rankHard;
      default: return SystemColors.textSecondary;
    }
  }

  // tinh chuoi dem nguoc tu deadline, .toLocal() chuyen UTC sang gio dia phuong
  String _getCountdown(String? deadline) {
    if (deadline == null || deadline.isEmpty) return '';
    try {
      final dt = DateTime.parse(deadline).toLocal();
      final diff = dt.difference(DateTime.now());
      if (diff.isNegative) return 'OVERDUE';
      if (diff.inDays > 0) return '${diff.inDays}d ${diff.inHours % 24}h left';
      if (diff.inHours > 0) return '${diff.inHours}h ${diff.inMinutes % 60}m left';
      return '${diff.inMinutes}m left';
    } catch (_) {
      return '';
    }
  }

  // doi mau countdown: qua han/<1h = do, <24h = vang, con nhieu = xam
  Color _getCountdownColor(String? deadline) {
    if (deadline == null || deadline.isEmpty) return SystemColors.textSecondary;
    try {
      final dt = DateTime.parse(deadline).toLocal();
      final diff = dt.difference(DateTime.now());
      if (diff.isNegative) return SystemColors.error;
      if (diff.inHours < 1) return SystemColors.error;
      if (diff.inHours < 24) return SystemColors.goldYellow;
      return SystemColors.textSecondary;
    } catch (_) {
      return SystemColors.textSecondary;
    }
  }

  // goi setState() => build() chay lai => UI cap nhat
  @override
  Widget build(BuildContext context) {

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: SystemColors.neonCyan));
    }

    return SystemScreenFrame(
      child: Stack(
      children: [
        // anh nen
        Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/Design/Dashboard_bg.png'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        SafeArea(
          // keo xuong de refresh
          child: RefreshIndicator(
            onRefresh: loadData,
            color: SystemColors.neonCyan,
            // AlwaysScrollableScrollPhysics: luon cuon duoc, can thiet de RefreshIndicator hoat dong
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  // Header
                  Row(
                    children: [
                      GestureDetector(
                        onTap: widget.onGoToProfile,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: SystemColors.neonCyan,
                              width: 2.0,
                            ),
                            boxShadow: [
                              BoxShadow(color: SystemColors.neonCyan.withValues(alpha: 0.5), blurRadius: 8, spreadRadius: 4),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 30,
                            backgroundColor: SystemColors.panelBg,
                            child: Icon(Icons.person, color: SystemColors.neonCyan),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(_user?['username'] ?? 'User',
                        style: const TextStyle(color: SystemColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          border: Border.all(color: SystemColors.neonCyan, width: 1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text('LV.${_user?['level'] ?? 1}',
                          style: const TextStyle(color: SystemColors.neonCyan, fontSize: 12)),
                      ),
                      const Spacer(),
                      Text('${_user?['gold'] ?? 0}',
                        style: const TextStyle(color: SystemColors.goldYellow, fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 4),
                      const Icon(Icons.monetization_on, color: SystemColors.goldYellow, size: 20),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Stat Bars
                  _buildStatBar('HP', _user?['hp'] ?? 0, _user?['hp_max'] ?? 100, SystemColors.hpRed),
                  const SizedBox(height: 12),
                  _buildStatBar('Energy', _user?['energy'] ?? 0, _user?['energy_max'] ?? 100, SystemColors.energyCyan),
                  const SizedBox(height: 12),
                  _buildStatBar('EXP', _user?['exp'] ?? 0, _user?['exp_max'] ?? 100, SystemColors.expWhite),

                  const SizedBox(height: 24),
                  // Character Display
                  CharacterDisplay(
                    stage: _user?['character_stage'] ?? 1,
                    height: 300,
                  ),

                  const SizedBox(height: 24),
                  Text('DAILY QUESTS (${_quests.length})',
                    style: const TextStyle(color: SystemColors.textPrimary, fontSize: 18,
                      fontWeight: FontWeight.bold, letterSpacing: 3)),
                  const SizedBox(height: 4),
                  const Text('← Swipe right to complete | Swipe left for options →',
                    style: TextStyle(color: SystemColors.textSecondary, fontSize: 10)),

                  const SizedBox(height: 12),
                  if (_quests.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: Text('No active quests.\nTap + to create one!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: SystemColors.textSecondary, fontSize: 14))),
                    ),
                  ..._quests.map((quest) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildSwipeableQuestCard(quest),
                  )),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ),
      ],
      ),
    );
  }

  // quest card vuot trai/phai (Slidable)
  Widget _buildSwipeableQuestCard(Map<String, dynamic> quest) {
    final difficulty = quest['difficulty'] ?? 'E';
    final rankColor = _getRankColor(difficulty);
    final countdown = _getCountdown(quest['deadline']);
    final countdownColor = _getCountdownColor(quest['deadline']);

    return ClipRRect(
      borderRadius: BorderRadius.circular(0),
      child: Slidable(
        key: ValueKey(quest['_id']),
        // vuot phai = hoan thanh, openThreshold 0.99 = phai keo gan het moi kich hoat
        startActionPane: ActionPane(
          motion: const BehindMotion(),
          extentRatio: 0.3,
          openThreshold: 0.99,
          dismissible: DismissiblePane(
            onDismissed: () => _completeQuest(quest['_id']),
          ),
          children: [
            SlidableAction(
              onPressed: (_) => _completeQuest(quest['_id']),
              backgroundColor: SystemColors.success.withValues(alpha: 0.8),
              foregroundColor: SystemColors.white,
              icon: Icons.check_circle,
              label: 'Complete',
            ),
          ],
        ),

        // vuot trai = Edit + Delete
        endActionPane: ActionPane(
          motion: const BehindMotion(),
          extentRatio: 0.5,
          children: [
            SlidableAction(
              onPressed: (_) async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => EditQuestScreens(quest: quest)),
                );
                loadData();
              },
              backgroundColor: SystemColors.action.withValues(alpha: 0.8),
              foregroundColor: SystemColors.white,
              icon: Icons.edit,
              label: 'Edit',
            ),
            SlidableAction(
              onPressed: (_) => _deleteQuest(quest['_id']),
              backgroundColor: SystemColors.error.withValues(alpha: 0.8),
              foregroundColor: SystemColors.white,
              icon: Icons.delete,
              label: 'Delete',
            ),
          ],
        ),

        // noi dung card: ten quest, mo ta, countdown, badge do kho
        child: SystemWindowBorder(
          borderColor: rankColor,
          child: Row(
            children: [
              const Icon(Icons.bolt, color: SystemColors.neonCyan, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(quest['name'] ?? '',
                      style: const TextStyle(color: SystemColors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
                    if (quest['description'] != null && quest['description'].toString().isNotEmpty)
                      Text(quest['description'],
                        style: const TextStyle(color: SystemColors.textSecondary, fontSize: 11),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    if (countdown.isNotEmpty)
                      Text(countdown,
                        style: TextStyle(color: countdownColor, fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: rankColor,
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(difficulty,
                  style: const TextStyle(color: SystemColors.black, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // thanh progress (HP, Energy, EXP), value = current/max (0.0 => 1.0)
  Widget _buildStatBar(String label, dynamic current, dynamic max, Color color) {
    final cur = (current is int) ? current : (current as num).toInt();
    final mx = (max is int) ? max : (max as num).toInt();
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: color, fontSize: 18)),
            Text('$cur/$mx', style: const TextStyle(color: SystemColors.textSecondary, fontSize: 15)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: mx > 0 ? cur / mx : 0,
            backgroundColor: SystemColors.panelBg,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 10,
          ),
        ),
      ],
    );
  }
}