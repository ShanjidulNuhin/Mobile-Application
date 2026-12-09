// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/tutor_account.dart';
import '../services/student_hub_store.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();

  UserRole _selectedRole = UserRole.tutor;

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _educationController = TextEditingController();
  final _homeTownController = TextEditingController();
  final _currentCityController = TextEditingController();
  final _subjectController = TextEditingController();

  bool _hasExperience = false;
  final _experienceYearsController = TextEditingController();
  final _previousInstituteController = TextEditingController();
  final _workDurationController = TextEditingController();
  final _instituteLocationController = TextEditingController();
  final _aboutController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _educationController.dispose();
    _homeTownController.dispose();
    _currentCityController.dispose();
    _subjectController.dispose();
    _experienceYearsController.dispose();
    _previousInstituteController.dispose();
    _workDurationController.dispose();
    _instituteLocationController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  IconData _roleIcon(UserRole role) {
    return switch (role) {
      UserRole.admin => Icons.admin_panel_settings_outlined,
      UserRole.tutor => Icons.cast_for_education_outlined,
      UserRole.moderator => Icons.verified_user_outlined,
      UserRole.student => Icons.school_outlined,
    };
  }

  String? _requiredField(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $fieldName.';
    }
    return null;
  }

  Future<void> _submitTutorSignIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    final store = StudentHubStore.instance;
    final account = TutorAccount(
      id: store.generateId('tutor'),
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      password: _passwordController.text,
      education: _educationController.text.trim(),
      homeTown: _homeTownController.text.trim(),
      currentCity: _currentCityController.text.trim(),
      subjectToTeach: _subjectController.text.trim(),
      hasExperience: _hasExperience,
      experienceYears:
          _hasExperience ? _experienceYearsController.text.trim() : '',
      previousInstitute:
          _hasExperience ? _previousInstituteController.text.trim() : '',
      workDuration: _hasExperience ? _workDurationController.text.trim() : '',
      instituteLocation:
          _hasExperience ? _instituteLocationController.text.trim() : '',
      aboutYourself: _aboutController.text.trim(),
    );

    await store.registerAndSignInTutor(account);
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Widget _buildTutorForm() {
    final colorScheme = Theme.of(context).colorScheme;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Tutor Sign In',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Fill in your tutor details to create your account.',
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _firstNameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'First name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => _requiredField(v, 'first name'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _lastNameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Last name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => _requiredField(v, 'last name'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'tutor@example.com',
              prefixIcon: Icon(Icons.email_outlined),
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return 'Please enter email.';
              if (!text.contains('@') || !text.contains('.')) {
                return 'Please enter a valid email address.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Phone number',
              hintText: 'e.g. +880 1700-000000',
              prefixIcon: Icon(Icons.phone_outlined),
              border: OutlineInputBorder(),
            ),
            validator: (v) => _requiredField(v, 'phone number'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline),
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a password.';
              }
              if (value.length < 6) {
                return 'Password must be at least 6 characters.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _educationController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Education',
              hintText: 'e.g. B.Sc. in Computer Science',
              prefixIcon: Icon(Icons.school_outlined),
              border: OutlineInputBorder(),
            ),
            validator: (v) => _requiredField(v, 'education'),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _homeTownController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Home town',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => _requiredField(v, 'home town'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _currentCityController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Current city',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => _requiredField(v, 'current city'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _subjectController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Subject to teach',
              hintText: 'e.g. Mathematics, Physics, Programming',
              prefixIcon: Icon(Icons.menu_book_outlined),
              border: OutlineInputBorder(),
            ),
            validator: (v) => _requiredField(v, 'subject to teach'),
          ),
          const SizedBox(height: 18),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Experience',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  RadioGroup<bool>(
                    groupValue: _hasExperience,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _hasExperience = value);
                      }
                    },
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => setState(() => _hasExperience = true),
                            child: const Row(
                              children: [
                                Radio<bool>(value: true),
                                Text('Yes'),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => setState(() => _hasExperience = false),
                            child: const Row(
                              children: [
                                Radio<bool>(value: false),
                                Text('No'),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_hasExperience) ...[
                    const Divider(height: 20),
                    TextFormField(
                      controller: _experienceYearsController,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Experience Year',
                        hintText: 'e.g. 2 years',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => _hasExperience
                          ? _requiredField(v, 'experience year')
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _previousInstituteController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Previous Institute',
                        hintText: 'e.g. Dhaka College',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => _hasExperience
                          ? _requiredField(v, 'previous institute')
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _workDurationController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'How long you been work there',
                        hintText: 'e.g. 1 year 6 months',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => _hasExperience
                          ? _requiredField(v, 'work duration')
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _instituteLocationController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Institute Location',
                        hintText: 'e.g. Dhanmondi, Dhaka',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => _hasExperience
                          ? _requiredField(v, 'institute location')
                          : null,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _aboutController,
            minLines: 3,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Tell me something about yourself',
              hintText: 'Write a short bio, teaching style, or achievements...',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
            validator: (v) => _requiredField(v, 'something about yourself'),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _isSubmitting ? null : _submitTutorSignIn,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Sign In as Tutor'),
          ),
        ],
      ),
    );
  }

  Widget _buildComingSoonCard(UserRole role) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              _roleIcon(role),
              size: 48,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              '${role.label} Sign In',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${role.label} sign-in form is not added yet. Please select Tutor above to continue.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: () => setState(() => _selectedRole = UserRole.tutor),
              child: const Text('Switch to Tutor'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = StudentHubStore.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      body: ValueListenableBuilder<bool>(
        valueListenable: store.hasAdminLoggedIn,
        builder: (context, hasAdminLoggedIn, _) {
          final visibleRoles = [
            if (!hasAdminLoggedIn) UserRole.admin,
            UserRole.tutor,
            UserRole.moderator,
            UserRole.student,
          ];

          final activeRole = visibleRoles.contains(_selectedRole)
              ? _selectedRole
              : UserRole.tutor;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Choose Account Type',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: visibleRoles.map((role) {
                        return ChoiceChip(
                          avatar: Icon(_roleIcon(role), size: 18),
                          label: Text(role.label),
                          selected: activeRole == role,
                          onSelected: (_) {
                            setState(() => _selectedRole = role);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    if (activeRole == UserRole.tutor)
                      _buildTutorForm()
                    else
                      _buildComingSoonCard(activeRole),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Already have an account?'),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Log In'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
