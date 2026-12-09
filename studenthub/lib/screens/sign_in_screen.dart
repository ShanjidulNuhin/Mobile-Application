// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/region_data.dart';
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
  CountryRegion _selectedCountry = kSupportedCountries.first;

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _educationController = TextEditingController();
  final _subjectController = TextEditingController();

  String? _selectedDistrict;
  String? _selectedCity;

  bool _hasExperience = false;
  final _experienceYearsController = TextEditingController();
  final _previousInstituteController = TextEditingController();
  final _workDurationController = TextEditingController();
  final _instituteLocationController = TextEditingController();
  final _aboutController = TextEditingController();

  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _educationController.dispose();
    _subjectController.dispose();
    _experienceYearsController.dispose();
    _previousInstituteController.dispose();
    _workDurationController.dispose();
    _instituteLocationController.dispose();
    _aboutController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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

  String? _validatePersonName(String? value, String fieldName) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter $fieldName.';
    if (!RegExp(r"^[A-Za-z][A-Za-z\s.'-]{1,}$").hasMatch(text)) {
      return 'Enter a valid $fieldName (letters only, min 2 chars).';
    }
    return null;
  }

  String? _validateGmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter email.';
    if (!RegExp(r'^[A-Za-z0-9._%+-]+@[Gg][Mm][Aa][Ii][Ll]\.[Cc][Oo][Mm]$')
        .hasMatch(text)) {
      return 'Email must end with @Gmail.com.';
    }
    return null;
  }

  static const Set<String> _validEducationKeywords = {
    'ssc',
    'hsc',
    'olevel',
    'alevel',
    'diploma',
    'certificate',
    'associate',
    'bachelor',
    'bachelors',
    'master',
    'masters',
    'phd',
    'doctorate',
    'doctoral',
    'honours',
    'honors',
    'graduate',
    'undergraduate',
    'postgraduate',
    'degree',
    'bs',
    'bsc',
    'ms',
    'msc',
    'ba',
    'ma',
    'bba',
    'mba',
    'bcom',
    'mcom',
    'btech',
    'mtech',
    'be',
    'me',
    'beng',
    'meng',
    'bca',
    'mca',
    'llb',
    'llm',
    'mbbs',
    'bds',
    'md',
    'bed',
    'med',
    'bpharm',
    'mpharm',
    'barch',
    'march',
    'ca',
    'acca',
    'cse',
    'eee',
    'ece',
    'civil',
    'mechanical',
    'software',
    'computer',
    'science',
    'arts',
    'commerce',
    'business',
    'engineering',
    'medical',
    'mathematics',
    'math',
    'physics',
    'chemistry',
    'biology',
    'english',
    'economics',
    'accounting',
    'finance',
    'law',
    'pharmacy',
    'nursing',
    'education',
    'architecture',
    'statistics',
    'history',
    'sociology',
    'university',
    'college',
    'institute',
    'school',
    'academy',
    'madrasa',
    'secondary',
    'higher',
  };

  static const Set<String> _connectorWords = {
    'in',
    'of',
    'and',
    'the',
    'at',
    'from',
    'with',
    'for',
    'on',
    'to',
    'a',
    'o',
  };

  String? _validateEducation(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter education.';
    if (!RegExp(r"^[A-Za-z][A-Za-z0-9\s.,&()'/\-]{1,}$").hasMatch(text) ||
        RegExp(r'(.)\1{3,}').hasMatch(text)) {
      return 'Please enter a valid education (e.g. B.Sc. in CSE, HSC, MBA).';
    }

    final rawTokens = text
        .toLowerCase()
        .split(RegExp(r'[\s,/()\-&]+'))
        .map((token) => token.replaceAll('.', '').replaceAll("'", ''))
        .where((token) => token.isNotEmpty)
        .toList();

    if (rawTokens.isEmpty) {
      return 'Please enter a valid education (e.g. B.Sc. in CSE, HSC, MBA).';
    }

    var hasEducationKeyword = false;
    for (final token in rawTokens) {
      if (_validEducationKeywords.contains(token)) {
        hasEducationKeyword = true;
        continue;
      }
      if (_connectorWords.contains(token)) continue;
      if (RegExp(r'^(19|20)\d{2}$').hasMatch(token)) continue;

      if (!RegExp(r'^[a-z]{2,}$').hasMatch(token) ||
          !RegExp(r'[aeiouy]').hasMatch(token) ||
          RegExp(r'[bcdfghjklmnpqrstvwxz]{5,}').hasMatch(token)) {
        return 'Please enter a valid education (no random characters).';
      }
    }

    if (!hasEducationKeyword &&
        !text.toLowerCase().contains('o level') &&
        !text.toLowerCase().contains('a level')) {
      return 'Please enter a valid degree or education (e.g. B.Sc. in CSE, HSC, MBA).';
    }

    return null;
  }

  String? _validateMeaningfulText(
    String? value,
    String fieldName, {
    int minLength = 2,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter $fieldName.';
    if (text.length < minLength || !RegExp(r'[A-Za-z]{2,}').hasMatch(text)) {
      return 'Please enter a valid $fieldName.';
    }
    return null;
  }

  double? _parseYears(String? raw) {
    final text = raw?.trim() ?? '';
    final match = RegExp(
      r'^(\d+(?:\.\d+)?)\s*(?:years?|yrs?)?$',
      caseSensitive: false,
    ).firstMatch(text);
    if (match == null) return null;
    return double.tryParse(match.group(1)!);
  }

  String? _validateExperienceYears(String? value) {
    if (!_hasExperience) return null;
    final years = _parseYears(value);
    if (years == null || years <= 0 || years > 60) {
      return 'Please enter valid experience years (e.g. 2).';
    }
    return null;
  }

  String? _validateWorkDuration(String? value) {
    if (!_hasExperience) return null;
    final workYears = _parseYears(value);
    final totalExperienceYears = _parseYears(_experienceYearsController.text);
    if (workYears == null || workYears <= 0) {
      return 'Please enter valid information.';
    }
    if (totalExperienceYears != null && workYears > totalExperienceYears) {
      return 'Please enter valid information.';
    }
    return null;
  }

  Future<void> _submitTutorSignIn() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDistrict == null || _selectedCity == null) return;

    setState(() => _isSubmitting = true);
    final store = StudentHubStore.instance;
    final cleanPhone =
        _phoneController.text.replaceAll(RegExp(r'[\s\-()]'), '');

    final account = TutorAccount(
      id: store.generateId('tutor'),
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      country: _selectedCountry.name,
      dialCode: _selectedCountry.dialCode,
      phoneNumber: cleanPhone,
      password: _passwordController.text,
      education: _educationController.text.trim(),
      homeTown: _selectedDistrict!,
      currentCity: _selectedCity!,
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
      autovalidateMode: AutovalidateMode.onUserInteraction,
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
                  validator: (v) => _validatePersonName(v, 'first name'),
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
                  validator: (v) => _validatePersonName(v, 'last name'),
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
              hintText: 'name@Gmail.com',
              prefixIcon: Icon(Icons.email_outlined),
              border: OutlineInputBorder(),
            ),
            validator: _validateGmail,
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<CountryRegion>(
            initialValue: _selectedCountry,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Country',
              prefixIcon: Icon(Icons.public_outlined),
              border: OutlineInputBorder(),
            ),
            items: kSupportedCountries
                .map(
                  (country) => DropdownMenuItem(
                    value: country,
                    child: Text(
                      '${country.name} (${country.dialCode})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (country) {
              if (country == null || country == _selectedCountry) return;
              setState(() {
                _selectedCountry = country;
                _selectedDistrict = null;
                _selectedCity = null;
              });
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Phone number',
              hintText: _selectedCountry.phoneHint,
              border: const OutlineInputBorder(),
              prefixIcon: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(color: colorScheme.outlineVariant),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _selectedCountry.dialCode,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 0,
                minHeight: 48,
              ),
            ),
            validator: (v) => _selectedCountry.validatePhone(v ?? ''),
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
            validator: _validateEducation,
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            key: ValueKey('district_${_selectedCountry.name}'),
            initialValue: _selectedDistrict,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Home town (District)',
              hintText: 'Select ${_selectedCountry.name} district',
              prefixIcon: const Icon(Icons.location_city_outlined),
              border: const OutlineInputBorder(),
            ),
            items: _selectedCountry.districts
                .map(
                  (district) => DropdownMenuItem(
                    value: district,
                    child: Text(
                      district,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) {
              setState(() => _selectedDistrict = value);
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select a valid district for ${_selectedCountry.name}.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            key: ValueKey('city_${_selectedCountry.name}'),
            initialValue: _selectedCity,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Current city',
              hintText: 'Select ${_selectedCountry.name} city',
              prefixIcon: const Icon(Icons.place_outlined),
              border: const OutlineInputBorder(),
            ),
            items: _selectedCountry.cities
                .map(
                  (city) => DropdownMenuItem(
                    value: city,
                    child: Text(
                      city,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) {
              setState(() => _selectedCity = value);
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select a valid city for ${_selectedCountry.name}.';
              }
              return null;
            },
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
            validator: (v) => _validateMeaningfulText(v, 'subject to teach'),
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
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Experience Year',
                        hintText: 'e.g. 2',
                        border: OutlineInputBorder(),
                      ),
                      validator: _validateExperienceYears,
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
                          ? _validateMeaningfulText(v, 'previous institute')
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _workDurationController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'How long you been work there',
                        hintText: 'Must be <= experience years (e.g. 1.5)',
                        border: OutlineInputBorder(),
                      ),
                      validator: _validateWorkDuration,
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
                          ? _validateMeaningfulText(v, 'institute location')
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
              labelText: 'Tell me something about yourself (Optional)',
              hintText: 'Optional: write a short bio, teaching style, or skip...',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return null;
              if (!RegExp(r'[A-Za-z]{2,}').hasMatch(text)) {
                return 'Please enter valid text or leave blank to skip.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Enter Password',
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
            controller: _confirmPasswordController,
            obscureText: _obscureConfirmPassword,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: 'Rewrite the password',
              prefixIcon: const Icon(Icons.lock_reset_outlined),
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: _obscureConfirmPassword
                    ? 'Show password'
                    : 'Hide password',
                onPressed: () {
                  setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword,
                  );
                },
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please rewrite the password.';
              }
              if (value != _passwordController.text) {
                return 'Passwords do not match.';
              }
              return null;
            },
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
