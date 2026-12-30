import 'package:charitysync/core/widgets/empty_state.dart';
import 'package:charitysync/features/causes/data/sample_causes.dart';
import 'package:charitysync/features/causes/presentation/widgets/cause_card.dart';
import 'package:charitysync/features/donations/domain/donation_repository.dart';
import 'package:flutter/material.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({
    required this.savedCauseIds,
    required this.onSaveCause,
    required this.donationRepository,
    super.key,
  });

  final Set<String> savedCauseIds;
  final ValueChanged<String> onSaveCause;
  final DonationRepository donationRepository;

  @override
  Widget build(BuildContext context) {
    final savedCauses = sampleCauses
        .where((cause) => savedCauseIds.contains(cause.id))
        .toList();

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                'Saved causes',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Keep the projects you love close by.',
                style: TextStyle(color: Color(0xFF75817B)),
              ),
              const SizedBox(height: 22),
              if (savedCauses.isEmpty)
                const EmptyState(
                  title: 'Nothing saved just yet',
                  message: 'Bookmark a cause and it will be waiting here.',
                )
              else
                ...savedCauses.map(
                  (cause) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: CauseCard(
                      cause: cause,
                      isSaved: true,
                      onSave: () => onSaveCause(cause.id),
                      donationRepository: donationRepository,
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ],
    );
  }
}
