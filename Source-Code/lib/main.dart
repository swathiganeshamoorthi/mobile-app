import 'package:flutter/material.dart';

void main() {
  runApp(const CharitySyncApp());
}

class CharitySyncApp extends StatefulWidget {
  const CharitySyncApp({super.key});

  @override
  State<CharitySyncApp> createState() => _CharitySyncAppState();
}

class _CharitySyncAppState extends State<CharitySyncApp> {
  int _selectedTab = 0;
  final Set<String> _savedCauseIds = <String>{};

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF087F68);

    return MaterialApp(
      title: 'CharitySync',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          primary: seedColor,
          surface: const Color(0xFFF8FAF8),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAF8),
        useMaterial3: true,
      ),
      home: Scaffold(
        body: SafeArea(
          child: IndexedStack(
            index: _selectedTab,
            children: [
              HomeScreen(
                savedCauseIds: _savedCauseIds,
                onSaveCause: _toggleSavedCause,
              ),
              ExploreScreen(
                savedCauseIds: _savedCauseIds,
                onSaveCause: _toggleSavedCause,
              ),
              SavedScreen(
                savedCauseIds: _savedCauseIds,
                onSaveCause: _toggleSavedCause,
              ),
              const ProfileScreen(),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedTab,
          onDestinationSelected: (index) {
            setState(() => _selectedTab = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore_rounded),
              label: 'Explore',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_border_rounded),
              selectedIcon: Icon(Icons.bookmark_rounded),
              label: 'Saved',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  void _toggleSavedCause(String causeId) {
    setState(() {
      if (!_savedCauseIds.add(causeId)) {
        _savedCauseIds.remove(causeId);
      }
    });
  }
}

class Cause {
  const Cause({
    required this.id,
    required this.title,
    required this.organization,
    required this.category,
    required this.raised,
    required this.goal,
    required this.daysLeft,
    required this.icon,
    required this.color,
    required this.description,
  });

  final String id;
  final String title;
  final String organization;
  final String category;
  final int raised;
  final int goal;
  final int daysLeft;
  final IconData icon;
  final Color color;
  final String description;
}

const causes = <Cause>[
  Cause(
    id: 'school-kits',
    title: 'School kits for every child',
    organization: 'Bright Futures Collective',
    category: 'Education',
    raised: 6840,
    goal: 10000,
    daysLeft: 12,
    icon: Icons.menu_book_rounded,
    color: Color(0xFFFFE6B8),
    description:
        'Help local students start the school year with the books and supplies they need.',
  ),
  Cause(
    id: 'community-garden',
    title: 'Grow a neighborhood garden',
    organization: 'Green Block Project',
    category: 'Environment',
    raised: 4320,
    goal: 7500,
    daysLeft: 8,
    icon: Icons.yard_rounded,
    color: Color(0xFFD8F0D8),
    description:
        'Turn an empty lot into a welcoming garden with fresh food for nearby families.',
  ),
  Cause(
    id: 'warm-meals',
    title: 'A warm meal, shared together',
    organization: 'Open Table Community',
    category: 'Community',
    raised: 9250,
    goal: 12000,
    daysLeft: 19,
    icon: Icons.soup_kitchen_rounded,
    color: Color(0xFFFFDFD5),
    description:
        'Keep the community kitchen serving nourishing meals and companionship.',
  ),
  Cause(
    id: 'animal-care',
    title: 'Care for rescued companions',
    organization: 'Second Chance Animal Care',
    category: 'Animals',
    raised: 3180,
    goal: 6000,
    daysLeft: 15,
    icon: Icons.pets_rounded,
    color: Color(0xFFE6DFFF),
    description:
        'Support vet visits, food, and safe shelter for animals waiting for a home.',
  ),
];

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
    return causes.where((cause) {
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
                const _EmptyCauses()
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
                    Text(
                      '128 neighbors have given this month',
                      style: TextStyle(
                        color: const Color(0xE6FFFFFF),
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
            decoration: BoxDecoration(
              color: const Color(0x24FFFFFF),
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

class CauseCard extends StatelessWidget {
  const CauseCard({
    required this.cause,
    required this.isSaved,
    required this.onSave,
    super.key,
  });

  final Cause cause;
  final bool isSaved;
  final VoidCallback onSave;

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
                        color: Color(0xFF087F68),
                        fontSize: 10,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      cause.title,
                      style: const TextStyle(
                        color: Color(0xFF20352D),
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
                      ? const Color(0xFF087F68)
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
              color: const Color(0xFF0B9A78),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: Text(
                  '\$${_formatAmount(cause.raised)} raised of \$${_formatAmount(cause.goal)}',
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
              onPressed: () => _showDonationSheet(context, cause),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF087F68),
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

  void _showDonationSheet(BuildContext context, Cause cause) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _DonationSheet(cause: cause),
    );
  }
}

class _DonationSheet extends StatefulWidget {
  const _DonationSheet({required this.cause});

  final Cause cause;

  @override
  State<_DonationSheet> createState() => _DonationSheetState();
}

class _DonationSheetState extends State<_DonationSheet> {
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
                selectedColor: const Color(0xFFDCEFE8),
                side: BorderSide.none,
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Thanks for caring! Secure donations are coming soon.',
                    ),
                  ),
                );
              },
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
    final filtered = causes.where((cause) {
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
                const _EmptyCauses()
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

class SavedScreen extends StatelessWidget {
  const SavedScreen({
    required this.savedCauseIds,
    required this.onSaveCause,
    super.key,
  });

  final Set<String> savedCauseIds;
  final ValueChanged<String> onSaveCause;

  @override
  Widget build(BuildContext context) {
    final savedCauses =
        causes.where((cause) => savedCauseIds.contains(cause.id)).toList();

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
                const _EmptyCauses(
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

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: const BoxDecoration(
                color: Color(0xFFDCEFE8),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_rounded,
                color: Color(0xFF087F68),
                size: 42,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Your giving journey',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your profile and impact history will live here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF75817B)),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCauses extends StatelessWidget {
  const _EmptyCauses({
    this.title = 'No causes found',
    this.message = 'Try a different search or category.',
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 42),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 42,
            color: Color(0xFF9AA59E),
          ),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 5),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF75817B)),
          ),
        ],
      ),
    );
  }
}

String _formatAmount(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();

  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[index]);
  }

  return buffer.toString();
}
