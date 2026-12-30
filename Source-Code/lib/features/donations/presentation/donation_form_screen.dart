import 'package:charitysync/app/theme/app_theme.dart';
import 'package:charitysync/core/utils/format_amount.dart';
import 'package:charitysync/features/causes/domain/cause.dart';
import 'package:flutter/material.dart';

void openDonationForm(BuildContext context, Cause project) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => DonationFormScreen(project: project),
    ),
  );
}

class DonationFormScreen extends StatefulWidget {
  const DonationFormScreen({required this.project, super.key});

  final Cause project;

  @override
  State<DonationFormScreen> createState() => _DonationFormScreenState();
}

class _DonationFormScreenState extends State<DonationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _donorNameController = TextEditingController();
  final _amountController = TextEditingController();
  DateTime _donationDate = DateUtils.dateOnly(DateTime.now());

  @override
  void dispose() {
    _donorNameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FD),
      appBar: AppBar(
        title: const Text('Donation details'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final contentWidth =
              constraints.maxWidth.clamp(0.0, 760.0).toDouble();

          return Center(
            child: SizedBox(
              width: contentWidth,
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  children: [
                    _ProjectDetails(project: widget.project),
                    const SizedBox(height: 24),
                    const Text(
                      'Your donation',
                      style: TextStyle(
                        color: AppTheme.ink,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Add your details to prepare a donation pledge.',
                      style: TextStyle(
                        color: AppTheme.mutedInk,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE2E9F3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _FieldLabel('Donor name'),
                          const SizedBox(height: 8),
                          TextFormField(
                            key: const ValueKey('donation-donor-name'),
                            controller: _donorNameController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.name],
                            maxLength: 100,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Enter the donor name';
                              }
                              return null;
                            },
                            decoration: _inputDecoration(
                              hint: 'Enter donor name',
                              icon: Icons.person_outline_rounded,
                            ),
                          ),
                          const SizedBox(height: 14),
                          const _FieldLabel('Donation amount'),
                          const SizedBox(height: 8),
                          TextFormField(
                            key: const ValueKey('donation-amount'),
                            controller: _amountController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            textInputAction: TextInputAction.done,
                            validator: _validateAmount,
                            decoration: _inputDecoration(
                              hint: '25.00',
                              icon: Icons.attach_money_rounded,
                              prefixText: '\$ ',
                            ),
                          ),
                          const SizedBox(height: 14),
                          const _FieldLabel('Donation date'),
                          const SizedBox(height: 8),
                          InkWell(
                            key: const ValueKey('donation-date'),
                            borderRadius: BorderRadius.circular(14),
                            onTap: _selectDonationDate,
                            child: InputDecorator(
                              decoration: _inputDecoration(
                                hint: '',
                                icon: Icons.calendar_month_outlined,
                                suffix: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: AppTheme.mutedInk,
                                ),
                              ),
                              child: Text(
                                MaterialLocalizations.of(context)
                                    .formatMediumDate(_donationDate),
                                style: const TextStyle(
                                  color: AppTheme.ink,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.paleBlue,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: AppTheme.primary,
                            size: 19,
                          ),
                          SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              'This creates a pledge preview only. No payment is collected and these details are not saved.',
                              style: TextStyle(
                                color: AppTheme.navy,
                                fontSize: 12,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 54,
                      child: FilledButton.icon(
                        key: const ValueKey('donation-review'),
                        onPressed: _reviewDonation,
                        icon: const Icon(Icons.receipt_long_rounded),
                        label: const Text('Review donation'),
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
              ),
            ),
          );
        },
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    String? prefixText,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint.isEmpty ? null : hint,
      prefixIcon: Icon(icon, color: AppTheme.mutedInk, size: 20),
      prefixText: prefixText,
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFFAFBFD),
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
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFBA3A36)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFBA3A36), width: 1.5),
      ),
    );
  }

  String? _validateAmount(String? value) {
    final amountText = value?.trim() ?? '';
    if (amountText.isEmpty) return 'Enter a donation amount';
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(amountText)) {
      return 'Enter a valid amount, up to 2 decimal places';
    }

    final amount = num.tryParse(amountText);
    if (amount == null || amount <= 0 || amount > 1000000000) {
      return 'Enter an amount greater than zero and at most \$1 billion';
    }
    return null;
  }

  Future<void> _selectDonationDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _donationDate,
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
      setState(() => _donationDate = DateUtils.dateOnly(selectedDate));
    }
  }

  Future<void> _reviewDonation() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final amount = num.parse(_amountController.text.trim());
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.volunteer_activism_rounded,
          color: AppTheme.primary,
        ),
        title: const Text('Donation pledge preview'),
        content: Text(
          '${_donorNameController.text.trim()} plans to donate '
          '\$${amount.toStringAsFixed(2)} to ${widget.project.title} '
          'on ${MaterialLocalizations.of(context).formatMediumDate(_donationDate)}.\n\n'
          'This is only a preview. No payment has been made.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _ProjectDetails extends StatelessWidget {
  const _ProjectDetails({required this.project});

  final Cause project;

  @override
  Widget build(BuildContext context) {
    final progress = (project.raised / project.goal).clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3478E5), AppTheme.navy],
        ),
        borderRadius: BorderRadius.circular(21),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(35),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(project.icon, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.category.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white.withAlpha(210),
                        fontSize: 10,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      project.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      project.organization,
                      style: TextStyle(
                        color: Colors.white.withAlpha(220),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            project.description,
            style: TextStyle(
              color: Colors.white.withAlpha(230),
              fontSize: 12,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.white.withAlpha(55),
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '\$${formatAmount(project.raised)} raised',
                  style: TextStyle(
                    color: Colors.white.withAlpha(230),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                'Goal \$${formatAmount(project.goal)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: AppTheme.ink,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
