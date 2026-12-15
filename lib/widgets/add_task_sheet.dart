import 'package:flutter/material.dart';

import '../models/task.dart';
import '../utils/constants.dart';

/// Naya task banane ya purana edit karne ki bottom sheet
class AddTaskSheet extends StatefulWidget {
  final Task? task;
  final DateTime initialDate;
  const AddTaskSheet({super.key, this.task, required this.initialDate});

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  late final _titleCtrl = TextEditingController(text: widget.task?.title ?? '');
  late final _noteCtrl = TextEditingController(text: widget.task?.note ?? '');
  late Category _category = widget.task?.category ?? Category.namaz;
  late TimeOfDay _time = widget.task?.time ?? TimeOfDay.now();
  late DateTime _date = widget.task?.date ?? widget.initialDate;

  bool get _isEdit => widget.task != null;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task ka naam likhein')),
      );
      return;
    }
    Navigator.pop(
      context,
      Task(
        id: widget.task?.id,
        title: title,
        note: _noteCtrl.text.trim(),
        category: _category,
        time: _time,
        date: _date,
        done: widget.task?.done ?? false,
      ),
    );
  }

  InputDecoration _input(String hint, IconData icon) => InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: AppColors.bg,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      );

  Widget _pickerBox(IconData icon, String label, String value, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.bg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style:
                            const TextStyle(color: AppColors.subtext, fontSize: 12)),
                    Text(value,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 12, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(_isEdit ? 'Edit Task' : 'New Task',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: _titleCtrl,
              autofocus: !_isEdit,
              textCapitalization: TextCapitalization.sentences,
              decoration: _input('Task ka naam (e.g. Gym jana)', Icons.edit),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteCtrl,
              decoration: _input('Note (optional)', Icons.notes),
            ),
            const SizedBox(height: 18),
            const Text('Category', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: Category.values.map((c) {
                final info = categoryInfo[c]!;
                final active = c == _category;
                return GestureDetector(
                  onTap: () => setState(() => _category = c),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: active ? info.color : info.color.withAlpha(25),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(info.icon,
                            size: 18, color: active ? Colors.white : info.color),
                        const SizedBox(width: 6),
                        Text(info.name,
                            style: TextStyle(
                                color: active ? Colors.white : info.color,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                _pickerBox(Icons.calendar_today, 'Date', DateUtil.label(_date),
                    _pickDate),
                const SizedBox(width: 12),
                _pickerBox(
                    Icons.access_time, 'Time', _time.format(context), _pickTime),
              ],
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape:
                      RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(_isEdit ? 'Update Task' : 'Save Task',
                    style:
                        const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
