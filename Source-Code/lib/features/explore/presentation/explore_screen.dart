import 'package:charitysync/core/widgets/empty_state.dart';
import 'package:charitysync/features/causes/data/sample_causes.dart';
import 'package:charitysync/features/causes/presentation/widgets/cause_card.dart';
import 'package:flutter/material.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    required this.savedCauseIds,
    required this.onSaveCause,
    super.key,
  });

  final Set<String> savedCauseIds;
  final ValueChanged<String> onSaveCause;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = sampleCauses.where((cause) {
      return '${cause.title} ${cause.organization} ${cause.category}'
          .toLowerCase()
          .contains(_query.toLowerCase());
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                'Explore causes',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Find a community project that feels close to your heart.',
                style: TextStyle(color: Color(0xFF75817B)),
              ),
              const SizedBox(height: 20),
              TextField(
                onChanged: (value) => setState(() => _query = value.trim()),
                decoration: InputDecoration(
                  hintText: 'Search causes',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (filtered.isEmpty)
                const EmptyState()
              else
                ...filtered.map(
                  (cause) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: CauseCard(
                      cause: cause,
                      isSaved: widget.savedCauseIds.contains(cause.id),
                      onSave: () => widget.onSaveCause(cause.id),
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
