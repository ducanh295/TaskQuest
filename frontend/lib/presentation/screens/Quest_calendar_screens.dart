import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../core/theme/system_colors.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../data/api_service.dart';
import 'Edit_quest_screens.dart';

class QuestListContent extends StatefulWidget {
  const QuestListContent({super.key});

  @override
  State<QuestListContent> createState() => QuestListContentState();
}

class QuestListContentState extends State<QuestListContent> {
  List<dynamic> _allQuests = [];
  bool _isLoading = true;
  DateTime _selectedDate = DateTime.now();
  late DateTime _weekStart;

  @override
  void initState() {
    super.initState();
    _weekStart = _getWeekStart(_selectedDate);
    loadData();
  }

  DateTime _getWeekStart(DateTime date) {
    return date.subtract(Duration(days: date.weekday % 7));
  }

  Future<void> loadData() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.getQuests();
      if (mounted) {
        setState(() {
          _allQuests = res.data['data'] as List;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Lấy danh sách nhiệm vụ đang làm
  List<dynamic> get _activeQuests {
    return _allQuests.where((q) => q['status'] == 'active').toList();
  }

  // Lấy danh sách nhiệm vụ đã hoàn thành/thất bại cho Lịch sử
  List<dynamic> get _historyQuests {
    return _allQuests.where((q) => q['status'] == 'completed' || q['status'] == 'failed').toList();
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  Future<void> _completeQuest(String questId) async {
    try {
      final res = await ApiService.completeQuest(questId);
      final data = res.data;
      if (mounted) {
        String msg = data['rewarded'] == true
            ? '✅ Quest Done! +EXP +Gold'
            : '⚡ Quest done (no energy)';
        SnackbarHelper.showSuccess(context, msg);
        loadData();
      }
    } catch (e) {
      if (mounted) SnackbarHelper.showError(context, '❌ Lỗi hoàn thành quest');
    }
  }

  Future<void> _deleteQuest(String questId) async {
    try {
      await ApiService.deleteQuest(questId);
      if (mounted) {
        SnackbarHelper.showSuccess(context, '🗑️ Quest đã xoá');
        loadData();
      }
    } catch (e) {
      if (mounted) SnackbarHelper.showError(context, '❌ Lỗi xoá quest');
    }
  }

  void _showFullCalendarModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _FullCalendarModal(
        initialDate: _selectedDate,
        allQuests: _allQuests,
        onDateSelected: (date) {
          setState(() {
            _selectedDate = date;
            _weekStart = _getWeekStart(date);
          });
        },
      ),
    );
  }

  void _showHistoryModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        final completed = _historyQuests.where((q) => q['status'] == 'completed').toList();
        final failed = _historyQuests.where((q) => q['status'] == 'failed').toList();

        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: const BoxDecoration(
            color: SystemColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: SystemColors.textSecondary.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Text('LỊCH SỬ QUEST', style: TextStyle(
                color: SystemColors.goldYellow, fontSize: 18,
                fontWeight: FontWeight.bold, letterSpacing: 2,
              )),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    if (_historyQuests.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: Text('Chưa có quest nào trong lịch sử',
                            style: TextStyle(color: SystemColors.textSecondary)),
                        ),
                      ),
                    if (completed.isNotEmpty) ...[
                      _buildHistorySectionLabel('✅ Hoàn thành', completed.length, SystemColors.success),
                      const SizedBox(height: 8),
                      ...completed.map((q) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _buildHistoryCard(q, SystemColors.success, Icons.check_circle),
                      )),
                      const SizedBox(height: 16),
                    ],
                    if (failed.isNotEmpty) ...[
                      _buildHistorySectionLabel('💀 Thất bại', failed.length, SystemColors.hpRed),
                      const SizedBox(height: 8),
                      ...failed.map((q) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _buildHistoryCard(q, SystemColors.hpRed, Icons.cancel),
                      )),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHistorySectionLabel(String label, int count, Color color) {
    return Row(
      children: [
        Text(label, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text('$count', style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SystemColors.background,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: SystemColors.neonCyan))
            : RefreshIndicator(
                onRefresh: loadData,
                color: SystemColors.neonCyan,
                child: CustomScrollView(
                  slivers: [
                    // === HEADER + ICON LỊCH SỬ ===
                    SliverToBoxAdapter(child: _buildPageHeader()),

                    // === THANH LỊCH NGANG (TOP) ===
                    SliverToBoxAdapter(child: _buildCalendarHeader()),
                    SliverToBoxAdapter(child: _buildWeekCalendar()),

                    // === DANH SÁCH QUEST ĐANG LÀM ===
                    SliverToBoxAdapter(child: _buildActiveSection()),

                    // Padding cuối
                    const SliverToBoxAdapter(child: SizedBox(height: 100)),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildPageHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: SystemColors.neonCyan.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: SystemColors.neonCyan.withValues(alpha: 0.3)),
            ),
            child: const Icon(Icons.format_list_bulleted, color: SystemColors.neonCyan, size: 22),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('QUEST LIST', style: TextStyle(
                  color: SystemColors.neonCyan, fontSize: 20,
                  fontWeight: FontWeight.bold, letterSpacing: 3,
                )),
                Text('Nhiệm vụ & Lịch trình', style: TextStyle(
                  color: SystemColors.textSecondary, fontSize: 11,
                )),
              ],
            ),
          ),
          // Nút Lịch sử
          IconButton(
            onPressed: _showHistoryModal,
            icon: const Icon(Icons.history, color: SystemColors.goldYellow, size: 28),
            tooltip: 'Lịch sử Quest',
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarHeader() {
    final months = [
      '', 'Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4', 'Tháng 5', 'Tháng 6',
      'Tháng 7', 'Tháng 8', 'Tháng 9', 'Tháng 10', 'Tháng 11', 'Tháng 12',
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => setState(() {
              _weekStart = _weekStart.subtract(const Duration(days: 7));
              _selectedDate = _weekStart;
            }),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                border: Border.all(color: SystemColors.neonCyan.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.chevron_left, color: SystemColors.neonCyan, size: 18),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              children: [
                Text(months[_selectedDate.month],
                  style: const TextStyle(color: SystemColors.textSecondary, fontSize: 11)),
                Text(
                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                  style: const TextStyle(color: SystemColors.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => setState(() {
              _weekStart = _weekStart.add(const Duration(days: 7));
              _selectedDate = _weekStart;
            }),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                border: Border.all(color: SystemColors.neonCyan.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.chevron_right, color: SystemColors.neonCyan, size: 18),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => setState(() {
              _selectedDate = DateTime.now();
              _weekStart = _getWeekStart(_selectedDate);
            }),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _isToday(_selectedDate) ? SystemColors.neonCyan : Colors.transparent,
                border: Border.all(color: SystemColors.neonCyan, width: 1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text('Today', style: TextStyle(
                color: _isToday(_selectedDate) ? SystemColors.black : SystemColors.neonCyan,
                fontSize: 11, fontWeight: FontWeight.bold,
              )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekCalendar() {
    final dayLabels = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];
    final now = DateTime.now();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: SystemColors.panelBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SystemColors.neonCyan.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(7, (i) {
          final day = _weekStart.add(Duration(days: i));
          final isSelected = _isSameDay(day, _selectedDate);
          final isToday = _isSameDay(day, now);

          return GestureDetector(
            onTap: () {
              setState(() => _selectedDate = day);
              _showFullCalendarModal();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 40,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? SystemColors.neonCyan.withValues(alpha: 0.15) : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: isSelected ? Border.all(color: SystemColors.neonCyan, width: 1.5) : null,
              ),
              child: Column(
                children: [
                  Text(dayLabels[i], style: TextStyle(
                    color: isSelected ? SystemColors.neonCyan : SystemColors.textSecondary,
                    fontSize: 10, fontWeight: FontWeight.w500,
                  )),
                  const SizedBox(height: 4),
                  Container(
                    width: 26, height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isToday ? SystemColors.neonCyan : Colors.transparent,
                    ),
                    alignment: Alignment.center,
                    child: Text('${day.day}', style: TextStyle(
                      color: isToday ? SystemColors.black : (isSelected ? SystemColors.textPrimary : SystemColors.textSecondary),
                      fontSize: 13, fontWeight: isToday || isSelected ? FontWeight.bold : FontWeight.normal,
                    )),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildActiveSection() {
    final quests = _activeQuests;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bolt, color: SystemColors.neonCyan, size: 18),
              const SizedBox(width: 6),
              const Text('ĐANG THỰC HIỆN', style: TextStyle(
                color: SystemColors.neonCyan, fontSize: 14,
                fontWeight: FontWeight.bold, letterSpacing: 2,
              )),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: SystemColors.neonCyan.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text('${quests.length}', style: const TextStyle(
                  color: SystemColors.neonCyan, fontSize: 12, fontWeight: FontWeight.bold,
                )),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (quests.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32),
              decoration: BoxDecoration(
                color: SystemColors.panelBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: SystemColors.neonCyan.withValues(alpha: 0.15)),
              ),
              child: Column(
                children: [
                  Icon(Icons.inbox, size: 40, color: SystemColors.textSecondary.withValues(alpha: 0.4)),
                  const SizedBox(height: 8),
                  const Text('Không có nhiệm vụ nào',
                    style: TextStyle(color: SystemColors.textSecondary, fontSize: 13)),
                  const SizedBox(height: 4),
                  const Text('Bấm + để tạo quest mới!',
                    style: TextStyle(color: SystemColors.neonCyan, fontSize: 11)),
                ],
              ),
            )
          else
            ...quests.map((q) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildSwipeableQuestCard(q),
            )),
        ],
      ),
    );
  }

  Widget _buildSwipeableQuestCard(Map<String, dynamic> quest) {
    final difficulty = quest['difficulty'] ?? 'E';
    final rankColor = _getRankColor(difficulty);
    final countdown = _getCountdown(quest['deadline']);
    final countdownColor = _getCountdownColor(quest['deadline']);

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Slidable(
        key: ValueKey(quest['_id']),
        startActionPane: ActionPane(
          motion: const BehindMotion(),
          extentRatio: 0.3,
          openThreshold: 0.99,
          dismissible: DismissiblePane(onDismissed: () => _completeQuest(quest['_id'])),
          children: [
            SlidableAction(
              onPressed: (_) => _completeQuest(quest['_id']),
              backgroundColor: SystemColors.success.withValues(alpha: 0.8),
              foregroundColor: SystemColors.white,
              icon: Icons.check_circle,
              label: 'Done',
            ),
          ],
        ),
        endActionPane: ActionPane(
          motion: const BehindMotion(),
          extentRatio: 0.5,
          children: [
            SlidableAction(
              onPressed: (_) async {
                await Navigator.push(context,
                  MaterialPageRoute(builder: (_) => EditQuestScreens(quest: quest)));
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
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: SystemColors.panelBg,
            border: Border.all(color: rankColor, width: 2),
          ),
          child: Row(
            children: [
              const Icon(Icons.bolt, color: SystemColors.neonCyan, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(quest['name'] ?? '', style: const TextStyle(
                      color: SystemColors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
                    if (quest['description'] != null && quest['description'].toString().isNotEmpty)
                      Text(quest['description'], style: const TextStyle(
                        color: SystemColors.textSecondary, fontSize: 11),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    if (countdown.isNotEmpty)
                      Text(countdown, style: TextStyle(
                        color: countdownColor, fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: rankColor, borderRadius: BorderRadius.circular(2)),
                child: Text(difficulty, style: const TextStyle(
                  color: SystemColors.black, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> quest, Color statusColor, IconData icon) {
    final difficulty = quest['difficulty'] ?? 'E';
    final rankColor = _getRankColor(difficulty);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: SystemColors.panelBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: statusColor.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, color: statusColor, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(quest['name'] ?? '', style: TextStyle(
                  color: SystemColors.textPrimary.withValues(alpha: 0.7),
                  fontSize: 13, fontWeight: FontWeight.bold,
                  decoration: quest['status'] == 'completed' ? TextDecoration.lineThrough : null,
                )),
                if (quest['description'] != null && quest['description'].toString().isNotEmpty)
                  Text(quest['description'], style: TextStyle(
                    color: SystemColors.textSecondary.withValues(alpha: 0.5), fontSize: 10),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: rankColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(difficulty, style: TextStyle(
              color: rankColor, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Color _getRankColor(String difficulty) {
    switch (difficulty) {
      case 'S': return SystemColors.rankHard;
      case 'C': return SystemColors.rankMedium;
      default:  return SystemColors.rankEasy;
    }
  }

  String _getCountdown(String? deadline) {
    if (deadline == null) return '';
    final dl = DateTime.tryParse(deadline);
    if (dl == null) return '';
    final diff = dl.difference(DateTime.now());
    if (diff.isNegative) return '⏰ Quá hạn!';
    if (diff.inDays > 0) return '⏳ Còn ${diff.inDays}d ${diff.inHours % 24}h';
    if (diff.inHours > 0) return '⏳ Còn ${diff.inHours}h ${diff.inMinutes % 60}m';
    return '🔥 Còn ${diff.inMinutes}m';
  }

  Color _getCountdownColor(String? deadline) {
    if (deadline == null) return SystemColors.textSecondary;
    final dl = DateTime.tryParse(deadline);
    if (dl == null) return SystemColors.textSecondary;
    final diff = dl.difference(DateTime.now());
    if (diff.isNegative) return SystemColors.hpRed;
    if (diff.inHours < 6) return SystemColors.rankMedium;
    return SystemColors.textSecondary;
  }
}

// ==========================================
// FULL CALENDAR MODAL WIDGET
// ==========================================
class _FullCalendarModal extends StatefulWidget {
  final DateTime initialDate;
  final List<dynamic> allQuests;
  final Function(DateTime) onDateSelected;

  const _FullCalendarModal({
    required this.initialDate,
    required this.allQuests,
    required this.onDateSelected,
  });

  @override
  State<_FullCalendarModal> createState() => _FullCalendarModalState();
}

class _FullCalendarModalState extends State<_FullCalendarModal> {
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime(widget.initialDate.year, widget.initialDate.month, 1);
  }

  void _changeMonth(int offset) {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + offset, 1);
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  int _getQuestCountForDay(DateTime day) {
    return widget.allQuests.where((q) {
      if (q['status'] == 'active') {
        final d = DateTime.tryParse(q['deadline'] ?? '');
        return d != null && _isSameDay(d, day);
      }
      if (q['status'] == 'completed') {
        final d = DateTime.tryParse(q['completed_at'] ?? '');
        return d != null && _isSameDay(d, day);
      }
      if (q['status'] == 'failed') {
        final d = DateTime.tryParse(q['deadline'] ?? '');
        return d != null && _isSameDay(d, day);
      }
      return false;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    final firstWeekday = DateTime(_currentMonth.year, _currentMonth.month, 1).weekday;
    // weekday is 1(Mon) to 7(Sun). We want 7(Sun) to be 0, 1(Mon) to be 1
    final startOffset = firstWeekday == 7 ? 0 : firstWeekday;

    final monthNames = [
      '', 'Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4', 'Tháng 5', 'Tháng 6',
      'Tháng 7', 'Tháng 8', 'Tháng 9', 'Tháng 10', 'Tháng 11', 'Tháng 12'
    ];

    return Container(
      padding: const EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 32),
      decoration: const BoxDecoration(
        color: SystemColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Gạch ngang ở trên top để biết có thể vuốt xuống
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: SystemColors.textSecondary.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          
          // Header (Month Navigator)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: SystemColors.neonCyan),
                onPressed: () => _changeMonth(-1),
              ),
              Text(
                '${monthNames[_currentMonth.month]} ${_currentMonth.year}',
                style: const TextStyle(color: SystemColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: SystemColors.neonCyan),
                onPressed: () => _changeMonth(1),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Weekday Labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7']
                .map((day) => Expanded(
                  child: Center(
                    child: Text(day, style: const TextStyle(color: SystemColors.textSecondary, fontSize: 12)),
                  ),
                ))
                .toList(),
          ),
          const SizedBox(height: 8),
          
          // Calendar Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
            ),
            itemCount: 42, // 6 rows of 7 days
            itemBuilder: (context, index) {
              final dayNumber = index - startOffset + 1;
              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const SizedBox(); // empty cell
              }

              final date = DateTime(_currentMonth.year, _currentMonth.month, dayNumber);
              final isToday = _isSameDay(date, DateTime.now());
              final isSelected = _isSameDay(date, widget.initialDate);
              final questCount = _getQuestCountForDay(date);

              return GestureDetector(
                onTap: () {
                  widget.onDateSelected(date);
                  Navigator.pop(context); // Đóng modal sau khi chọn
                },
                child: Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isSelected ? SystemColors.neonCyan.withValues(alpha: 0.15) : Colors.transparent,
                    shape: BoxShape.circle,
                    border: isToday ? Border.all(color: SystemColors.neonCyan, width: 1.5) : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNumber',
                        style: TextStyle(
                          color: isSelected || isToday ? SystemColors.neonCyan : SystemColors.textPrimary,
                          fontWeight: isSelected || isToday ? FontWeight.bold : FontWeight.normal,
                          fontSize: 14,
                        ),
                      ),
                      if (questCount > 0)
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          width: 4, height: 4,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: SystemColors.goldYellow,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
