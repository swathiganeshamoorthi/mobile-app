import 'package:charitysync/core/widgets/empty_state.dart';
import 'package:charitysync/features/causes/data/sample_causes.dart';
import 'package:charitysync/features/causes/domain/cause.dart';
import 'package:charitysync/features/causes/presentation/widgets/cause_card.dart';
import 'package:flutter/material.dart';

const _categories = <String>[
  'All',
  'Education',
  'Environment',
  'Community',
  'Animals',
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.savedCauseIds,
    required this.onSaveCause,
    super.key,
  });

  final Set<String> savedCauseIds;
  final ValueChanged<String> onSaveCause;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'All';
  String _query = '';

  List<Cause> get _filteredCauses {
    return sampleCauses.where((cause) {
      final matchesCategory =
          _selectedCategory == 'All' || cause.category == _selectedCategory;
      final searchableText =
          '${cause.title} ${cause.organization} ${cause.category}'.toLowerCase();
      return matchesCategory && searchableText.contains(_query.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CustomScrollView(
      key: const ValueKey('home-screen'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'YOUR COMMUNITY IMPACT',
                          style: theme.textTheme.labelSmall?.copyWith(
                            letterSpacing: 1.4,
                            color: const Color(0xFF75817B),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          'Small acts, big impact.',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            color: const Color(0xFF20352D),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      color: Color(0xFFDCEFE8),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.volunteer_activism_rounded,
                      color: Color(0xFF087F68),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const _ImpactBanner(),
              const SizedBox(height: 25),
              TextField(
                onChanged: (value) => setState(() => _query = value.trim()),
                decoration: InputDecoration(
                  hintText: 'Search causes or communities',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Find your cause',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF20352D),
                      ),
                    ),
                  ),
                  Text(
                    '${_filteredCauses.length} causes',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: const Color(0xFF75817B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    return ChoiceChip(
                      label: Text(category),
                      selected: _selectedCategory == category,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = category),
                      showCheckmark: false,
                      selectedColor: const Color(0xFF087F68),
                      labelStyle: TextStyle(
                        color: _selectedCategory == category
                            ? Colors.white
                            : const Color(0xFF53635B),
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide.none,
                      backgroundColor: Colors.white,
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              if (_filteredCauses.isEmpty)
                const EmptyState()
              else
                ..._filteredCauses.map(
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

class _ImpactBanner extends StatelessWidget {
  const _ImpactBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF087F68),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your community is\nmaking a difference',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.favorite_rounded,
                      size: 15,
                      color: Color(0xFFFFD18B),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      '128 neighbors have given this month',
                      style: TextStyle(
                        color: Color(0xE6FFFFFF),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: Color(0x24FFFFFF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.diversity_3_rounded,
              color: Color(0xFFFFD18B),
              size: 31,
            ),
          ),
        ],
      ),
    );
  }
}
