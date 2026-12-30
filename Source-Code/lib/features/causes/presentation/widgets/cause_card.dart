import 'package:charitysync/app/theme/app_theme.dart';
import 'package:charitysync/core/utils/format_amount.dart';
import 'package:charitysync/features/causes/domain/cause.dart';
import 'package:charitysync/features/donations/domain/donation_repository.dart';
import 'package:charitysync/features/donations/presentation/donation_form_screen.dart';
import 'package:flutter/material.dart';

class CauseCard extends StatelessWidget {
  const CauseCard({
    required this.cause,
    required this.isSaved,
    required this.onSave,
    required this.donationRepository,
    super.key,
  });

  final Cause cause;
  final bool isSaved;
  final VoidCallback onSave;
  final DonationRepository donationRepository;

  @override
  Widget build(BuildContext context) {
    final progress = (cause.raised / cause.goal).clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEAEFEB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: cause.color,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(cause.icon, color: const Color(0xFF354D41)),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cause.category.toUpperCase(),
                      style: const TextStyle(
                        color: AppTheme.primary,
                        fontSize: 10,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      cause.title,
                      style: const TextStyle(
                        color: AppTheme.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      cause.organization,
                      style: const TextStyle(
                        color: Color(0xFF75817B),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: ValueKey('save-${cause.id}'),
                tooltip: isSaved ? 'Remove from saved causes' : 'Save cause',
                onPressed: onSave,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isSaved
                      ? AppTheme.primary
                      : const Color(0xFF75817B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            cause.description,
            style: const TextStyle(
              color: Color(0xFF59665F),
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: const Color(0xFFE8EFEB),
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: Text(
                  '\$${formatAmount(cause.raised)} raised of \$${formatAmount(cause.goal)}',
                  style: const TextStyle(
                    color: Color(0xFF405248),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${cause.daysLeft} days left',
                style: const TextStyle(
                  color: Color(0xFF75817B),
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () =>
                  openDonationForm(context, cause, donationRepository),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primary,
                minimumSize: const Size.fromHeight(44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: const Text('Support this cause'),
            ),
          ),
        ],
      ),
    );
  }
}
