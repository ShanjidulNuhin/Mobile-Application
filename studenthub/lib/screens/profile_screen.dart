// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/student_profile.dart';
import '../models/tutor_account.dart';
import '../services/student_hub_store.dart';
import 'education_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editProfile(
    BuildContext context,
    StudentProfile currentProfile,
  ) async {
    final updated = await showDialog<StudentProfile>(
      context: context,
      builder: (dialogContext) =>
          _ProfileEditDialog(currentProfile: currentProfile),
    );

    if (updated != null) {
      await StudentHubStore.instance.updateProfile(updated);
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will be returned to the login screen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await StudentHubStore.instance.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = StudentHubStore.instance;

    return ValueListenableBuilder<StudentProfile>(
      valueListenable: store.profile,
      builder: (context, profile, _) {
        return ValueListenableBuilder<TutorAccount?>(
          valueListenable: store.activeTutor,
          builder: (context, tutor, _) {
            final educationSubtitle = profile.university.isNotEmpty
                ? profile.university
                : 'University and academic details';

            return Scaffold(
              appBar: AppBar(
                title: const Text('My Profile'),
                actions: [
                  IconButton(
                    tooltip: 'Edit profile',
                    onPressed: () => _editProfile(context, profile),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 45,
                      backgroundColor: Color(0xFFE0E7FF),
                      child: Icon(
                        Icons.person,
                        size: 50,
                        color: Color(0xFF4F46E5),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      profile.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      profile.tagline,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (tutor != null) ...[
                      const SizedBox(height: 20),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Tutor Details',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text('Email: ${tutor.email}'),
                              Text('Country: ${tutor.country}'),
                              Text('Phone: ${tutor.formattedPhone}'),
                              Text('Subject: ${tutor.subjectToTeach}'),
                              Text(
                                'City: ${tutor.currentCity} (Home: ${tutor.homeTown})',
                              ),
                              if (tutor.hasExperience) ...[
                                const Divider(height: 18),
                                Text(
                                  'Experience: ${tutor.experienceYears} at ${tutor.previousInstitute}',
                                ),
                                Text(
                                  'Duration: ${tutor.workDuration} • ${tutor.instituteLocation}',
                                ),
                              ] else
                                const Text('Experience: No prior experience'),
                              if (tutor.aboutYourself.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text('About: ${tutor.aboutYourself}'),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.school_outlined),
                        title: const Text('Education'),
                        subtitle: Text(educationSubtitle),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const EducationScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.settings_outlined),
                        title: const Text('Settings'),
                        subtitle: const Text('Manage your preferences'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SettingsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _confirmLogout(context),
                        icon: const Icon(Icons.logout),
                        label: const Text('Log Out'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ProfileEditDialog extends StatefulWidget {
  const _ProfileEditDialog({required this.currentProfile});

  final StudentProfile currentProfile;

  @override
  State<_ProfileEditDialog> createState() => _ProfileEditDialogState();
}

class _ProfileEditDialogState extends State<_ProfileEditDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _taglineController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.currentProfile.name == 'Student Name'
          ? ''
          : widget.currentProfile.name,
    );
    _taglineController =
        TextEditingController(text: widget.currentProfile.tagline);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _taglineController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    final tagline = _taglineController.text.trim();
    Navigator.pop(
      context,
      widget.currentProfile.copyWith(
        name: name.isEmpty ? 'Student Name' : name,
        tagline: tagline.isEmpty ? 'University Student' : tagline,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Profile'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              hintText: 'e.g. Shanjidul Nuhin',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _taglineController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Role / Subtitle',
              hintText: 'e.g. Computer Science Undergraduate',
            ),
          ),
        ],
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
