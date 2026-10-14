import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../core/theme/system_colors.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../data/api_service.dart';

class EditQuestScreens extends StatefulWidget {
  final Map<String, dynamic> quest;
  const EditQuestScreens({super.key, required this.quest});

  @override
  State<EditQuestScreens> createState() => _EditQuestScreensState();
}

class _EditQuestScreensState extends State<EditQuestScreens> {
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late String _selectedDifficulty;
  late DateTime _selectedDeadline;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.quest['name'] ?? '');
    _descController = TextEditingController(text: widget.quest['description'] ?? '');
    _selectedDifficulty = widget.quest['difficulty'] ?? 'E';
    try {
      _selectedDeadline = DateTime.parse(widget.quest['deadline']).toLocal();
    } catch (_) {
      _selectedDeadline = DateTime.now().add(const Duration(days: 1));
    }
  }

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDeadline,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDeadline),
    );
    if (time == null) return;
    setState(() {
      _selectedDeadline = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _handleUpdate() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      SnackbarHelper.showWarning(context, 'Quest name is required!');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ApiService.updateQuest(widget.quest['_id'], {
        'name': name,
        'description': _descController.text.trim(),
        'difficulty': _selectedDifficulty,
        'deadline': _selectedDeadline.toIso8601String(),
      });
      if (mounted) {
        SnackbarHelper.showSuccess(context, 'Quest updated!');
        Navigator.pop(context);
      }
    } catch (e) {
      String message = 'Error!';
      if (e is DioException && e.response != null) {
        message = e.response?.data['message'] ?? 'Failed!';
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
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: const AssetImage('assets/Design/Dashboard_bg.png'),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(SystemColors.black.withValues(alpha: 0.38), BlendMode.darken),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios, color: SystemColors.neonCyan),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      const Text('[ EDIT QUEST ]',
                        style: TextStyle(
                          color: SystemColors.neonCyan, fontSize: 28,
                          fontFamily: 'SVN-Agency', fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                          shadows: [Shadow(color: SystemColors.neonCyan, blurRadius: 12)],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Quest Name
                  const Text('Quest Name:', style: TextStyle(color: SystemColors.textPrimary, fontSize: 20,
                    fontWeight: FontWeight.bold, shadows: [Shadow(color: SystemColors.neonCyan, blurRadius: 6)])),
                  const SizedBox(height: 10),
                  _buildTextField(_nameController, 'Quest Name....'),

                  const SizedBox(height: 30),
                  const Text('Description:', style: TextStyle(color: SystemColors.textPrimary, fontSize: 20,
                    fontWeight: FontWeight.bold, shadows: [Shadow(color: SystemColors.neonCyan, blurRadius: 6)])),
                  const SizedBox(height: 10),
                  _buildTextField(_descController, 'Description....'),

                  const SizedBox(height: 20),
                  const Text('DIFFICULTY RANK', style: TextStyle(color: SystemColors.textPrimary, fontSize: 20,
                    fontWeight: FontWeight.bold, shadows: [Shadow(color: SystemColors.neonCyan, blurRadius: 6)])),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildRankButton('E', 'Easy', '-10 EN | +10 XP | +5 G', SystemColors.rankEasy),
                      _buildRankButton('C', 'Medium', '-20 EN | +25 XP | +12 G', SystemColors.rankMedium),
                      _buildRankButton('S', 'Hard', '-30 EN | +45 XP | +25 G', SystemColors.rankHard),
                    ],
                  ),

                  const SizedBox(height: 24),
                  const Text('DEADLINE', style: TextStyle(color: SystemColors.textSecondary, fontSize: 14)),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _pickDeadline,
                    child: Text(
                      '${_selectedDeadline.year}-${_selectedDeadline.month.toString().padLeft(2, '0')}-${_selectedDeadline.day.toString().padLeft(2, '0')} ${_selectedDeadline.hour.toString().padLeft(2, '0')}:${_selectedDeadline.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        color: SystemColors.neonCyan, fontSize: 24,
                        fontWeight: FontWeight.bold, letterSpacing: 2,
                        shadows: [Shadow(color: SystemColors.neonCyan, blurRadius: 10)],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Tap to change', style: TextStyle(color: SystemColors.textSecondary, fontSize: 12)),

                  const SizedBox(height: 40),
                  Container(
                    width: double.infinity, height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      gradient: const LinearGradient(colors: [SystemColors.neonCyan, SystemColors.action]),
                      boxShadow: [BoxShadow(color: SystemColors.neonCyanDim, blurRadius: 20, spreadRadius: 10)],
                    ),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleUpdate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                      child: _isLoading
                          ? const SizedBox(width: 24, height: 24,
                              child: CircularProgressIndicator(color: SystemColors.white, strokeWidth: 2))
                          : const Text('SAVE CHANGES',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,
                                color: SystemColors.textPrimary, letterSpacing: 2)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String hint) {
    return Container(
      decoration: ShapeDecoration(
        color: SystemColors.panelBg,
        shape: BeveledRectangleBorder(
          side: const BorderSide(color: SystemColors.neonCyan, width: 1),
          borderRadius: BorderRadius.circular(10),
        ),
        shadows: [BoxShadow(color: SystemColors.neonCyan.withValues(alpha: 0.3), blurRadius: 8, spreadRadius: 2)],
      ),
      child: TextField(
        controller: ctrl,
        style: const TextStyle(color: SystemColors.textPrimary),
        decoration: InputDecoration(
          hintText: hint, hintStyle: const TextStyle(color: SystemColors.textSecondary),
          border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
    );
  }

  Widget _buildRankButton(String rank, String label, String stats, Color color) {
    final isSelected = _selectedDifficulty == rank;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedDifficulty = rank),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.15) : SystemColors.black,
            border: Border.all(color: color, width: isSelected ? 3 : 1.5),
            borderRadius: BorderRadius.circular(4),
            boxShadow: [
              if (isSelected) BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 12, spreadRadius: 2),
            ],
          ),
          child: Column(
            children: [
              Text(rank, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold,
                shadows: [Shadow(color: color, blurRadius: 10)])),
              Text(label, style: const TextStyle(color: SystemColors.white, fontSize: 12)),
              const SizedBox(height: 4),
              FittedBox(fit: BoxFit.scaleDown,
                child: Text(stats, style: const TextStyle(color: SystemColors.white, fontSize: 10))),
            ],
          ),
        ),
      ),
    );
  }
}
