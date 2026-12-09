// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/student_profile.dart';
import '../services/student_hub_store.dart';

class EducationScreen extends StatelessWidget {
  const EducationScreen({super.key});

  Future<void> _editEducation(
    BuildContext context,
    StudentProfile currentProfile,
  ) async {
    final updated = await showDialog<StudentProfile>(
      context: context,
      builder: (dialogContext) =>
          _EducationEditDialog(currentProfile: currentProfile),
    );

    if (updated != null) {
      await StudentHubStore.instance.updateProfile(updated);
    }
  }

  String _displayValue(String raw) => raw.isEmpty ? 'Not added yet' : raw;

  @override
  Widget build(BuildContext context) {
    final store = StudentHubStore.instance;

    return ValueListenableBuilder<StudentProfile>(
      valueListenable: store.profile,
      builder: (context, profile, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Education'),
            actions: [
              IconButton(
                tooltip: 'Edit education details',
                onPressed: () => _editEducation(context, profile),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.account_balance),
                      title: const Text('University'),
                      subtitle: Text(_displayValue(profile.university)),
                      onTap: () => _editEducation(context, profile),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.computer),
                      title: const Text('Department'),
                      subtitle: Text(_displayValue(profile.department)),
                      onTap: () => _editEducation(context, profile),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.badge_outlined),
                      title: const Text('Student ID'),
                      subtitle: Text(_displayValue(profile.studentId)),
                      onTap: () => _editEducation(context, profile),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.calendar_month),
                      title: const Text('Current Semester'),
                      subtitle: Text(_displayValue(profile.semester)),
                      onTap: () => _editEducation(context, profile),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => _editEducation(context, profile),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Update Education Info'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EducationEditDialog extends StatefulWidget {
  const _EducationEditDialog({required this.currentProfile});

  final StudentProfile currentProfile;

  @override
  State<_EducationEditDialog> createState() => _EducationEditDialogState();
}

class _EducationEditDialogState extends State<_EducationEditDialog> {
  late final TextEditingController _universityController;
  late final TextEditingController _departmentController;
  late final TextEditingController _studentIdController;
  late final TextEditingController _semesterController;

  @override
  void initState() {
    super.initState();
    _universityController =
        TextEditingController(text: widget.currentProfile.university);
    _departmentController =
        TextEditingController(text: widget.currentProfile.department);
    _studentIdController =
        TextEditingController(text: widget.currentProfile.studentId);
    _semesterController =
        TextEditingController(text: widget.currentProfile.semester);
  }

  @override
  void dispose() {
    _universityController.dispose();
    _departmentController.dispose();
    _studentIdController.dispose();
    _semesterController.dispose();
    super.dispose();
  }

  void _save() {
    Navigator.pop(
      context,
      widget.currentProfile.copyWith(
        university: _universityController.text.trim(),
        department: _departmentController.text.trim(),
        studentId: _studentIdController.text.trim(),
        semester: _semesterController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Education Details'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _universityController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'University',
                hintText: 'e.g. Dhaka University',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _departmentController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Department',
                hintText: 'e.g. Computer Science & Engineering',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _studentIdController,
              decoration: const InputDecoration(
                labelText: 'Student ID',
                hintText: 'e.g. 2023-1-60-001',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _semesterController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Current Semester',
                hintText: 'e.g. Fall 2026',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
