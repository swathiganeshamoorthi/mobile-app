import 'package:charitysync/app/theme/app_theme.dart';
import 'package:charitysync/features/auth/domain/auth_repository.dart';
import 'package:charitysync/features/projects/domain/project_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

const _categories = ['Education', 'Environment', 'Community', 'Animals'];

class AdminProjectCreateScreen extends StatefulWidget {
  const AdminProjectCreateScreen({
    required this.authRepository,
    required this.projectRepository,
    super.key,
  });

  final AuthRepository authRepository;
  final ProjectRepository projectRepository;

  @override
  State<AdminProjectCreateScreen> createState() =>
      _AdminProjectCreateScreenState();
}

class _AdminProjectCreateScreenState extends State<AdminProjectCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _organizationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _goalController = TextEditingController();
  final _daysController = TextEditingController(text: '30');

  late Future<bool> _adminCheck;
  String _category = _categories.first;
  String? _errorMessage;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _adminCheck = widget.authRepository.isCurrentUserAdmin();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _organizationController.dispose();
    _descriptionController.dispose();
    _goalController.dispose();
    _daysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create a project'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      body: FutureBuilder<bool>(
        future: _adminCheck,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            );
          }
          if (snapshot.hasError) {
            return _AdminAccessMessage(
              title: 'Could not verify administrator access',
              message: 'Check your connection and try again.',
              actionLabel: 'Try again',
              onAction: _retryAdminCheck,
            );
          }
          if (snapshot.data != true) {
            return const _AdminAccessMessage(
              title: 'Administrator access required',
              message:
                  'Only accounts with the Firebase admin claim can create projects.',
            );
          }

          return _buildForm();
        },
      ),
    );
  }

  Widget _buildForm() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppTheme.paleBlue,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.admin_panel_settings_rounded,
                      color: AppTheme.primary,
                      size: 28,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'New projects are published as open donation opportunities.',
                        style: TextStyle(
                          color: AppTheme.navy,
                          fontSize: 13,
                          height: 1.45,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              _fieldLabel('Project title'),
              const SizedBox(height: 7),
              TextFormField(
                key: const ValueKey('admin-project-title'),
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                maxLength: 100,
                validator: (value) => _requiredText(
                  value,
                  label: 'Enter a project title',
                  minimumLength: 3,
                ),
                decoration: _decoration(
                  hint: 'e.g. School kits for every child',
                  icon: Icons.lightbulb_outline_rounded,
                ),
              ),
              const SizedBox(height: 12),
              _fieldLabel('Organization'),
              const SizedBox(height: 7),
              TextFormField(
                key: const ValueKey('admin-project-organization'),
                controller: _organizationController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                maxLength: 100,
                validator: (value) => _requiredText(
                  value,
                  label: 'Enter the organization name',
                  minimumLength: 2,
                ),
                decoration: _decoration(
                  hint: 'Community organization',
                  icon: Icons.apartment_rounded,
                ),
              ),
              const SizedBox(height: 12),
              _fieldLabel('Category'),
              const SizedBox(height: 7),
              DropdownButtonFormField<String>(
                key: const ValueKey('admin-project-category'),
                value: _category,
                items: _categories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _category = value);
                  }
                },
                decoration: _decoration(
                  hint: 'Select a category',
                  icon: Icons.category_outlined,
                ),
              ),
              const SizedBox(height: 12),
              _fieldLabel('Project description'),
              const SizedBox(height: 7),
              TextFormField(
                key: const ValueKey('admin-project-description'),
                controller: _descriptionController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.newline,
                minLines: 3,
                maxLines: 5,
                maxLength: 1000,
                validator: (value) => _requiredText(
                  value,
                  label: 'Add a short project description',
                  minimumLength: 10,
                ),
                decoration: _decoration(
                  hint: 'What will donations help your community accomplish?',
                  icon: Icons.notes_rounded,
                ),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final fields = [
                    _numberField(
                      key: const ValueKey('admin-project-goal'),
                      label: 'Fundraising goal (\$)',
                      controller: _goalController,
                      hint: '5000',
                      validator: _validateGoal,
                    ),
                    _numberField(
                      key: const ValueKey('admin-project-days'),
                      label: 'Days open',
                      controller: _daysController,
                      hint: '30',
                      validator: _validateDays,
                    ),
                  ];

                  if (constraints.maxWidth < 480) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        fields[0],
                        const SizedBox(height: 14),
                        fields[1],
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: fields[0]),
                      const SizedBox(width: 16),
                      Expanded(child: fields[1]),
                    ],
                  );
                },
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                _FormError(message: _errorMessage!),
              ],
              const SizedBox(height: 20),
              SizedBox(
                height: 54,
                child: FilledButton.icon(
                  key: const ValueKey('admin-project-submit'),
                  onPressed: _isSubmitting ? null : _submit,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.publish_rounded),
                  label: Text(
                    _isSubmitting ? 'Publishing...' : 'Publish project',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    textStyle: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _numberField({
    required Key key,
    required String label,
    required TextEditingController controller,
    required String hint,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _fieldLabel(label),
        const SizedBox(height: 7),
        TextFormField(
          key: key,
          controller: controller,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          validator: validator,
          decoration: _decoration(hint: hint, icon: Icons.numbers_rounded),
        ),
      ],
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AppTheme.ink,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  InputDecoration _decoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppTheme.mutedInk, size: 20),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2E9F3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2E9F3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
      ),
    );
  }

  String? _requiredText(
    String? value, {
    required String label,
    required int minimumLength,
  }) {
    final trimmedValue = value?.trim() ?? '';
    if (trimmedValue.isEmpty) return label;
    if (trimmedValue.length < minimumLength) {
      return 'Enter at least $minimumLength characters';
    }
    return null;
  }

  String? _validateGoal(String? value) {
    final goal = int.tryParse(value ?? '');
    if (goal == null || goal <= 0) {
      return 'Enter a goal greater than zero';
    }
    if (goal > 1000000000) {
      return 'Enter a goal below \$1 billion';
    }
    return null;
  }

  String? _validateDays(String? value) {
    final days = int.tryParse(value ?? '');
    if (days == null || days < 1 || days > 365) {
      return 'Choose 1 to 365 days';
    }
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await widget.projectRepository.createProject(
        title: _titleController.text,
        organization: _organizationController.text,
        category: _category,
        description: _descriptionController.text,
        goal: int.parse(_goalController.text),
        daysLeft: int.parse(_daysController.text),
      );
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('Project published successfully.')),
      );
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = error.code == 'admin-required'
              ? 'Administrator access is required to publish projects.'
              : 'Please sign in again before publishing a project.';
        });
      }
    } on FirebaseException {
      if (mounted) {
        setState(() {
          _errorMessage =
              'The project could not be published. Check your connection and try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _retryAdminCheck() {
    setState(() {
      _adminCheck = widget.authRepository.isCurrentUserAdmin();
    });
  }
}

class _AdminAccessMessage extends StatelessWidget {
  const _AdminAccessMessage({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.admin_panel_settings_outlined,
              color: AppTheme.primary,
              size: 42,
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.ink,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.mutedInk,
                height: 1.45,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FormError extends StatelessWidget {
  const _FormError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEEEE),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFF3C9C6)),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: Color(0xFF8F302B),
          fontSize: 12,
          height: 1.4,
        ),
      ),
    );
  }
}
