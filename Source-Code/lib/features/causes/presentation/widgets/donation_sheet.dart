import 'package:charitysync/app/theme/app_theme.dart';
import 'package:charitysync/features/causes/domain/cause.dart';
import 'package:flutter/material.dart';

void showDonationSheet(BuildContext context, Cause cause) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => DonationSheet(cause: cause),
  );
}

class DonationSheet extends StatefulWidget {
  const DonationSheet({required this.cause, super.key});

  final Cause cause;

  @override
  State<DonationSheet> createState() => _DonationSheetState();
}

class _DonationSheetState extends State<DonationSheet> {
  int _selectedAmount = 25;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        4,
        24,
        MediaQuery.viewInsetsOf(context).bottom + 28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Support this cause',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 5),
          Text(
            widget.cause.title,
            style: const TextStyle(color: Color(0xFF75817B)),
          ),
          const SizedBox(height: 22),
          const Text(
            'Choose a sample amount',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            children: [10, 25, 50, 100].map((amount) {
              return ChoiceChip(
                label: Text('\$$amount'),
                selected: _selectedAmount == amount,
                onSelected: (_) => setState(() => _selectedAmount = amount),
                showCheckmark: false,
                selectedColor: AppTheme.paleBlue,
                side: BorderSide.none,
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                final messenger = ScaffoldMessenger.of(context);
                Navigator.pop(context);
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Thanks for caring! Secure donations are coming soon.',
                    ),
                  ),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
              ),
              child: Text('Continue with \$$_selectedAmount'),
            ),
          ),
          const SizedBox(height: 6),
          const Center(
            child: Text(
              'This demo does not collect or process payments.',
              style: TextStyle(color: Color(0xFF75817B), fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}
