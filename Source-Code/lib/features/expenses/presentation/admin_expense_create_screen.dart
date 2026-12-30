import 'package:charitysync/app/theme/app_theme.dart';
import 'package:charitysync/features/auth/domain/auth_repository.dart';
import 'package:charitysync/features/causes/domain/cause.dart';
import 'package:charitysync/features/expenses/domain/expense_repository.dart';
import 'package:charitysync/features/projects/domain/project_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class AdminExpenseCreateScreen extends StatefulWidget {
  const AdminExpenseCreateScreen({
    required this.authRepository,
    required this.projectRepository,
    required this.expenseRepository,
    super.key,
  });

  final AuthRepository authRepository;
  final ProjectRepository projectRepository;
  final ExpenseRepository expenseRepository;

  @override
  State<AdminExpenseCreateScreen> createState() =>
      _AdminExpenseCreateScreenState();
}

class _AdminExpenseCreateScreenState extends State<AdminExpenseCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _vendorController = TextEditingController();
  final _descriptionController = TextEditingController();
  late Future<bool> _adminCheck;
  late Stream<List<Cause>> _projectsStream;
  String? _selectedProjectId;
  DateTime _expenseDate = DateUtils.dateOnly(DateTime.now());
  String? _errorMessage;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _adminCheck = widget.authRepository.isCurrentUserAdmin();
    _projectsStream = widget.projectRepository.watchAvailableProjects();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _vendorController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Record an expense'),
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
            return _AccessMessage(
              title: 'Could not verify administrator access',
              message: 'Check your connection and try again.',
              actionLabel: 'Try again',
              onAction: _retryAdminCheck,
            );
          }
          if (snapshot.data != true) {
            return const _AccessMessage(
              title: 'Administrator access required',
              message:
                  'Only accounts with the Firebase admin claim can record expenses.',
            );
          }

          return _buildExpenseForm();
        },
      ),
    );
  }

  Widget _buildExpenseForm() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: StreamBuilder<List<Cause>>(
          stream: _projectsStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _AccessMessage(
                title: 'Could not load projects',
                message: 'Check your connection and try again.',
                actionLabel: 'Try again',
                onAction: _retryProjects,
              );
            }
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: AppTheme.primary),
              );
            }

            final projects = snapshot.data ?? const <Cause>[];
            Cause? selectedProject =
                projects.isEmpty ? null : projects.first;
            for (final project in projects) {
              if (project.id == _selectedProjectId) {
                selectedProject = project;
                break;
              }
            }

            if (projects.isEmpty) {
              return const _AccessMessage(
                title: 'No active projects',
                message:
                    'Publish a project before recording a project expense.',
              );
            }

            return Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 32),
                children: [
                  Container(
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: AppTheme.paleBlue,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.admin_panel_settings_rounded,
                          color: AppTheme.primary,
                          size: 27,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Record project costs for internal administration.',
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
                  _fieldLabel('Project'),
                  const SizedBox(height: 7),
                  DropdownButtonFormField<Cause>(
                    key: const ValueKey('admin-expense-project'),
                    value: selectedProject,
                    items: projects
                        .map(
                          (project) => DropdownMenuItem(
                            value: project,
                            child: SizedBox(
                              width: 250,
                              child: Text(
                                project.title,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (project) {
                      setState(() => _selectedProjectId = project?.id);
                    },
                    validator: (project) =>
                        project == null ? 'Select a project' : null,
                    decoration: _decoration(
                      hint: 'Select a project',
                      icon: Icons.volunteer_activism_outlined,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _fieldLabel('Expense amount (USD)'),
                  const SizedBox(height: 7),
                  TextFormField(
                    key: const ValueKey('admin-expense-amount'),
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    validator: _validateAmount,
                    decoration: _decoration(
                      hint: 'e.g. 125.00',
                      icon: Icons.attach_money_rounded,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _fieldLabel('Expense date'),
                  const SizedBox(height: 7),
                  InkWell(
                    key: const ValueKey('admin-expense-date'),
                    borderRadius: BorderRadius.circular(14),
                    onTap: _selectExpenseDate,
                    child: InputDecorator(
                      decoration: _decoration(
                        hint: '',
                        icon: Icons.calendar_month_outlined,
                      ),
                      child: Text(
                        MaterialLocalizations.of(context)
                            .formatMediumDate(_expenseDate),
                        style: const TextStyle(
                          color: AppTheme.ink,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _fieldLabel('Vendor or recipient'),
                  const SizedBox(height: 7),
                  TextFormField(
                    key: const ValueKey('admin-expense-vendor'),
                    controller: _vendorController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    maxLength: 100,
                    validator: (value) => _requiredText(
                      value,
                      error: 'Enter the vendor or recipient',
                      maxLength: 100,
                    ),
                    decoration: _decoration(
                      hint: 'Business or person paid',
                      icon: Icons.storefront_outlined,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _fieldLabel('Description'),
                  const SizedBox(height: 7),
                  TextFormField(
                    key: const ValueKey('admin-expense-description'),
                    controller: _descriptionController,
                    textCapitalization: TextCapitalization.sentences,
                    minLines: 3,
                    maxLines: 5,
                    maxLength: 500,
                    validator: (value) => _requiredText(
                      value,
                      error: 'Add an expense description',
                      maxLength: 500,
                    ),
                    decoration: _decoration(
                      hint: 'Describe what the expense covered',
                      icon: Icons.notes_rounded,
                    ),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),
                    _FormError(message: _errorMessage!),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 54,
                    child: FilledButton.icon(
                      key: const ValueKey('admin-expense-submit'),
                      onPressed: _isSubmitting
                          ? null
                          : () => _submit(selectedProject),
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        _isSubmitting ? 'Saving expense...' : 'Save expense',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        textStyle:
                            const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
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
      hintText: hint.isEmpty ? null : hint,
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
    required String error,
    required int maxLength,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return error;
    if (text.length > maxLength) {
      return 'Use no more than $maxLength characters';
    }
    return null;
  }

  String? _validateAmount(String? value) {
    final amountText = value?.trim() ?? '';
    if (amountText.isEmpty) return 'Enter an expense amount';
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(amountText)) {
      return 'Enter an amount with up to 2 decimal places';
    }
    final amount = num.tryParse(amountText);
    if (amount == null || amount <= 0 || amount > 1000000000) {
      return 'Enter an amount greater than zero and at most \$1 billion';
    }
    return null;
  }

  Future<void> _selectExpenseDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _expenseDate,
      firstDate: DateTime(2000),
      lastDate: today,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppTheme.primary,
                ),
          ),
          child: child!,
        );
      },
    );
    if (selectedDate != null && mounted) {
      setState(() => _expenseDate = DateUtils.dateOnly(selectedDate));
    }
  }

  Future<void> _submit(Cause? selectedProject) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (selectedProject == null) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final amount = num.parse(_amountController.text.trim());
      await widget.expenseRepository.createExpense(
        project: selectedProject,
        amountCents: (amount * 100).round(),
        expenseDate: _expenseDate,
        vendor: _vendorController.text.trim(),
        description: _descriptionController.text.trim(),
      );
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('Expense recorded successfully.')),
      );
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = error.code == 'admin-required'
              ? 'Administrator access is required to record expenses.'
              : 'Please sign in again before recording an expense.';
        });
      }
    } on FirebaseException {
      if (mounted) {
        setState(() {
          _errorMessage =
              'The expense could not be saved. Check your connection and try again.';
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

  void _retryProjects() {
    setState(() {
      _projectsStream = widget.projectRepository.watchAvailableProjects();
    });
  }
}

class _AccessMessage extends StatelessWidget {
  const _AccessMessage({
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
