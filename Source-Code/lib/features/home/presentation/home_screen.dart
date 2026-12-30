import 'package:charitysync/app/theme/app_theme.dart';
import 'package:charitysync/core/widgets/empty_state.dart';
import 'package:charitysync/features/causes/data/sample_causes.dart';
import 'package:charitysync/features/causes/domain/cause.dart';
import 'package:charitysync/features/causes/presentation/widgets/cause_card.dart';
import 'package:charitysync/features/donations/domain/donation_repository.dart';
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
    required this.donationRepository,
    super.key,
  });

  final Set<String> savedCauseIds;
  final ValueChanged<String> onSaveCause;
  final DonationRepository donationRepository;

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
    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth =
            constraints.maxWidth.clamp(0.0, 1240.0).toDouble();
        final isWide = contentWidth >= 680;
        final columns = contentWidth >= 1040 ? 3 : (isWide ? 2 : 1);
        final horizontalPadding = isWide ? 32.0 : 20.0;

        return Center(
          child: SizedBox(
            width: contentWidth,
            child: CustomScrollView(
              key: const ValueKey('home-screen'),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    22,
                    horizontalPadding,
                    24,
                  ),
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
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        letterSpacing: 1.35,
                                        color: AppTheme.mutedInk,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  'Make kindness count.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.55,
                                        color: AppTheme.ink,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                              color: AppTheme.paleBlue,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.volunteer_activism_rounded,
                              color: AppTheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      const _ImpactBanner(),
                      const SizedBox(height: 24),
                      TextField(
                        onChanged: (value) =>
                            setState(() => _query = value.trim()),
                        decoration: InputDecoration(
                          hintText: 'Search causes or communities',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppTheme.mutedInk,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide:
                                const BorderSide(color: Color(0xFFE5EAF2)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide:
                                const BorderSide(color: Color(0xFFE5EAF2)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppTheme.primary,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Find your cause',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.ink,
                                  ),
                            ),
                          ),
                          Text(
                            '${_filteredCauses.length} causes',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  color: AppTheme.mutedInk,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 13),
                      SizedBox(
                        height: 42,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _categories.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final category = _categories[index];
                            final isSelected = _selectedCategory == category;

                            return ChoiceChip(
                              label: Text(category),
                              selected: isSelected,
                              onSelected: (_) =>
                                  setState(() => _selectedCategory = category),
                              showCheckmark: false,
                              selectedColor: AppTheme.primary,
                              labelStyle: TextStyle(
                                color:
                                    isSelected ? Colors.white : AppTheme.ink,
                                fontWeight: FontWeight.w600,
                              ),
                              side: BorderSide(
                                color: isSelected
                                    ? AppTheme.primary
                                    : const Color(0xFFE0E7F0),
                              ),
                              backgroundColor: Colors.white,
                            );
                          },
                        ),
                      ),
                    ]),
                  ),
                ),
                if (_filteredCauses.isEmpty)
                  const SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverToBoxAdapter(child: EmptyState()),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      0,
                      horizontalPadding,
                      30,
                    ),
                    sliver: columns == 1
                        ? SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) => Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: _buildCauseCard(filteredCauses[index]),
                              ),
                              childCount: _filteredCauses.length,
                            ),
                          )
                        : SliverGrid(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) =>
                                  _buildCauseCard(filteredCauses[index]),
                              childCount: _filteredCauses.length,
                            ),
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 440,
                              mainAxisExtent: 340,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                          ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCauseCard(Cause cause) {
    return CauseCard(
      cause: cause,
      isSaved: widget.savedCauseIds.contains(cause.id),
      onSave: () => widget.onSaveCause(cause.id),
      donationRepository: widget.donationRepository,
    );
  }
}

class _ImpactBanner extends StatelessWidget {
  const _ImpactBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3478E5), AppTheme.navy],
        ),
        borderRadius: BorderRadius.circular(23),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24174EA6),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Give a little.\nGrow a lot.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    height: 1.16,
                    letterSpacing: -0.35,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.favorite_rounded,
                      size: 15,
                      color: Color(0xFFFFD88A),
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        '128 neighbors have given this month',
                        style: TextStyle(
                          color: Colors.white.withAlpha(225),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(32),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withAlpha(52)),
            ),
            child: const Icon(
              Icons.diversity_3_rounded,
              color: Colors.white,
              size: 33,
            ),
          ),
        ],
      ),
    );
  }
}
