import 'package:charitysync/app/theme/app_theme.dart';
import 'package:charitysync/core/widgets/empty_state.dart';
import 'package:charitysync/features/causes/data/sample_causes.dart';
import 'package:charitysync/features/causes/domain/cause.dart';
import 'package:charitysync/features/causes/presentation/widgets/cause_card.dart';
import 'package:charitysync/features/donations/domain/donation_repository.dart';
import 'package:charitysync/features/projects/domain/project_repository.dart';
import 'package:flutter/material.dart';

const _projectCategories = <String>[
  'All',
  'Education',
  'Environment',
  'Community',
  'Animals',
];

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({
    required this.projectRepository,
    required this.savedCauseIds,
    required this.onSaveCause,
    required this.donationRepository,
    super.key,
  });

  final ProjectRepository projectRepository;
  final Set<String> savedCauseIds;
  final ValueChanged<String> onSaveCause;
  final DonationRepository donationRepository;

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final _searchController = TextEditingController();
  late Stream<List<Cause>> _projectsStream;
  String _query = '';
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _projectsStream = widget.projectRepository.watchAvailableProjects();
  }

  @override
  void didUpdateWidget(covariant ProjectsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.projectRepository != widget.projectRepository) {
      _projectsStream = widget.projectRepository.watchAvailableProjects();
    }
  }

  List<Cause> _filterProjects(List<Cause> projects) {
    return projects.where((cause) {
      final matchesCategory =
          _selectedCategory == 'All' || cause.category == _selectedCategory;
      final searchText =
          '${cause.title} ${cause.organization} ${cause.category}'
              .toLowerCase();
      return matchesCategory && searchText.contains(_query.toLowerCase());
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Cause>>(
      stream: _projectsStream,
      builder: (context, snapshot) {
        final availableProjects = [
          ...sampleCauses,
          ...?snapshot.data,
        ];
        final filteredProjects = _filterProjects(availableProjects);

        return _buildProjectLayout(
          context,
          filteredProjects,
          hasLoadError: snapshot.hasError,
        );
      },
    );
  }

  Widget _buildProjectLayout(
    BuildContext context,
    List<Cause> filteredProjects, {
    required bool hasLoadError,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth =
            constraints.maxWidth.clamp(0.0, 1200.0).toDouble();
        final isWide = contentWidth >= 720;
        final horizontalPadding = isWide ? 32.0 : 20.0;

        return Center(
          child: SizedBox(
            width: contentWidth,
            child: CustomScrollView(
              key: const ValueKey('projects-screen'),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    24,
                    horizontalPadding,
                    24,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      Text(
                        'MAKE AN IMPACT',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppTheme.primary,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Donation projects',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: AppTheme.ink,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                      ),
                      const SizedBox(height: 7),
                      const Text(
                        'Discover local causes and help neighbors turn good ideas into real change.',
                        style: TextStyle(
                          color: AppTheme.mutedInk,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const _ProjectsBanner(),
                      const SizedBox(height: 23),
                      TextField(
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _query = value.trim()),
                        decoration: InputDecoration(
                          hintText: 'Search projects or organizations',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppTheme.mutedInk,
                          ),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear search',
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 15),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide:
                                const BorderSide(color: Color(0xFFE2E9F3)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide:
                                const BorderSide(color: Color(0xFFE2E9F3)),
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
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Open projects',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    color: AppTheme.ink,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.paleBlue,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${filteredProjects.length} available',
                              style: const TextStyle(
                                color: AppTheme.navy,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 13),
                      SizedBox(
                        height: 42,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _projectCategories.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final category = _projectCategories[index];
                            final selected = category == _selectedCategory;

                            return ChoiceChip(
                              label: Text(category),
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _selectedCategory = category),
                              showCheckmark: false,
                              selectedColor: AppTheme.primary,
                              labelStyle: TextStyle(
                                color:
                                    selected ? Colors.white : AppTheme.ink,
                                fontWeight: FontWeight.w600,
                              ),
                              side: BorderSide(
                                color: selected
                                    ? AppTheme.primary
                                    : const Color(0xFFE0E7F0),
                              ),
                              backgroundColor: Colors.white,
                            );
                          },
                        ),
                      ),
                      if (hasLoadError) ...[
                        const SizedBox(height: 14),
                        const _ProjectLoadNotice(),
                      ],
                    ]),
                  ),
                ),
                if (filteredProjects.isEmpty)
                  const SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverToBoxAdapter(
                      child: EmptyState(
                        title: 'No projects found',
                        message: 'Try another search or project category.',
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      0,
                      horizontalPadding,
                      28,
                    ),
                    sliver: isWide
                        ? SliverGrid(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) =>
                                  _projectCard(filteredProjects[index]),
                              childCount: filteredProjects.length,
                            ),
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 450,
                              mainAxisExtent: 340,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) => Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: _projectCard(filteredProjects[index]),
                              ),
                              childCount: filteredProjects.length,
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

  Widget _projectCard(Cause project) {
    return CauseCard(
      cause: project,
      isSaved: widget.savedCauseIds.contains(project.id),
      onSave: () => widget.onSaveCause(project.id),
      donationRepository: widget.donationRepository,
    );
  }
}

class _ProjectLoadNotice extends StatelessWidget {
  const _ProjectLoadNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6E5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF4E0B8)),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.cloud_off_rounded,
            color: Color(0xFF95651B),
            size: 18,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Could not load community-created projects. Showing featured projects.',
              style: TextStyle(
                color: Color(0xFF765315),
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectsBanner extends StatelessWidget {
  const _ProjectsBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3478E5), AppTheme.navy],
        ),
        borderRadius: BorderRadius.circular(21),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your support builds\nstronger communities.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    height: 1.3,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 9),
                Text(
                  'Choose a project. Be part of the change.',
                  style: TextStyle(
                    color: Color(0xE6FFFFFF),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          Icon(
            Icons.volunteer_activism_rounded,
            color: Colors.white,
            size: 40,
          ),
        ],
      ),
    );
  }
}
