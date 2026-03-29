import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/story_provider.dart';
import '../services/export_service.dart' as export_svc;
import '../widgets/app_drawer.dart';
import '../widgets/animated_icons.dart';
import '../widgets/fade_in_wrapper.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _search = '';
  String _genreFilter = 'All';

  @override
  Widget build(BuildContext context) {
    return Consumer<StoryProvider>(
      builder: (context, provider, _) {
        final allGenres = [
          'All',
          ...{...provider.projects.map((p) => p.genre)}
        ];

        final filtered = provider.projects.where((p) {
          final matchSearch =
              p.title.toLowerCase().contains(_search.toLowerCase());
          final matchGenre = _genreFilter == 'All' || p.genre == _genreFilter;
          return matchSearch && matchGenre;
        }).toList();

        final totalChapters =
            provider.projects.fold(0, (s, p) => s + p.chapters.length);
        final totalWords = provider.projects.fold(0, (s, p) => s + p.wordCount);

        return Scaffold(
          drawer: const AppDrawer(currentRoute: '/dashboard'),
          appBar: AppBar(
            title: const Text('My Stories'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => Navigator.pushNamed(context, '/create'),
                tooltip: 'New Story',
              ),
            ],
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search
                FadeSlideIn(
                  delay: const Duration(milliseconds: 100),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search stories...',
                      prefixIcon:
                          const Icon(Icons.search, color: AppColors.textMuted),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onChanged: (v) => setState(() => _search = v),
                  ),
                ),
                const SizedBox(height: 12),
                // Genre Filters
                FadeSlideIn(
                  delay: const Duration(milliseconds: 200),
                  child: SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: allGenres.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 6),
                      itemBuilder: (_, i) {
                        final g = allGenres[i];
                        final active = _genreFilter == g;
                        return ScaleTap(
                          onTap: () => setState(() => _genreFilter = g),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.accentPrimary
                                      .withValues(alpha: 0.15)
                                  : AppColors.bgTertiary,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: active
                                    ? AppColors.accentPrimary
                                    : AppColors.borderColor,
                              ),
                            ),
                            child: Text(
                              g != 'All' ? '${genreEmojis[g] ?? ''} $g' : g,
                              style: TextStyle(
                                color: active
                                    ? AppColors.accentPrimary
                                    : AppColors.textSecondary,
                                fontWeight: active
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Stats with count-up
                FadeSlideIn(
                  delay: const Duration(milliseconds: 300),
                  child: Row(
                    children: [
                      _statCard(provider.projects.length, 'Stories'),
                      const SizedBox(width: 10),
                      _statCard(totalChapters, 'Chapters'),
                      const SizedBox(width: 10),
                      _statCard(totalWords, 'Words', formatter: _formatNumber),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Projects
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: filtered.isEmpty
                      ? _buildEmpty(provider.projects.isEmpty)
                      : Column(
                          key: ValueKey(filtered.length),
                          children: List.generate(filtered.length, (i) {
                            return FadeSlideIn(
                              delay: Duration(milliseconds: 100 + i * 80),
                              child:
                                  _projectCard(context, filtered[i], provider),
                            );
                          }),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statCard(int value, String label, {String Function(int)? formatter}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: AppColors.glassDecoration(borderRadius: 12),
        child: Column(
          children: [
            CountUp(
              end: value,
              formatter: formatter,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.accentPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(label,
                style:
                    const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }

  String _formatNumber(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return '$n';
  }

  String _formatDate(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return '';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  Widget _buildEmpty(bool noProjects) {
    return Center(
      child: FadeSlideIn(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: Column(
            children: [
              const BounceIcon(
                  icon: Icons.description_outlined,
                  size: 56,
                  color: AppColors.textMuted),
              const SizedBox(height: 12),
              Text(noProjects ? 'No stories yet' : 'No matching stories',
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 6),
              Text(
                  noProjects
                      ? 'Create your first AI-generated story!'
                      : 'Try adjusting your search or filters.',
                  style: const TextStyle(color: AppColors.textMuted)),
              if (noProjects) ...[
                const SizedBox(height: 20),
                ScaleTap(
                  onTap: () => Navigator.pushNamed(context, '/create'),
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/create'),
                    icon: const Icon(Icons.add_circle_outline, size: 18),
                    label: const Text('Create Story'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _projectCard(
      BuildContext context, dynamic project, StoryProvider provider) {
    final color = AppColors.genreColor(project.genre);
    return ScaleTap(
      onTap: () =>
          Navigator.pushNamed(context, '/editor', arguments: project.id),
      scaleDown: 0.98,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: AppColors.glassDecoration(borderRadius: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with genre
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color.withValues(alpha: 0.15), Colors.transparent],
                ),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: color.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      '${genreEmojis[project.genre] ?? '📖'} ${project.genre}',
                      style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            // Body
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/editor',
                        arguments: project.id),
                    child: Text(project.title,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary)),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 12,
                    children: [
                      _metaItem(
                          Icons.access_time, _formatDate(project.updatedAt)),
                      _metaItem(Icons.description_outlined,
                          '${project.chapters.length} chapters'),
                      _metaItem(null, '${project.wordCount} words'),
                    ],
                  ),
                ],
              ),
            ),
            // Actions
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.borderColor)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    color: AppColors.textSecondary,
                    tooltip: 'Edit',
                    onPressed: () => Navigator.pushNamed(context, '/editor',
                        arguments: project.id),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.download_outlined,
                        size: 20, color: AppColors.textSecondary),
                    tooltip: 'Export',
                    onSelected: (format) async {
                      final messenger = ScaffoldMessenger.of(context);
                      try {
                        if (format == 'txt') {
                          await export_svc.exportTXT(project);
                        }
                        if (format == 'pdf') {
                          await export_svc.exportPDF(project);
                        }
                        if (mounted) {
                          messenger.showSnackBar(
                            SnackBar(
                              content:
                                  Text('Exported as ${format.toUpperCase()}!'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          messenger.showSnackBar(
                            const SnackBar(
                                content: Text('Export failed'),
                                backgroundColor: AppColors.error),
                          );
                        }
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'txt', child: Text('📄 TXT')),
                      const PopupMenuItem(value: 'pdf', child: Text('📕 PDF')),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20),
                    color: AppColors.error,
                    tooltip: 'Delete',
                    onPressed: () =>
                        _showDeleteDialog(context, project, provider),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metaItem(IconData? icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: AppColors.textMuted),
          const SizedBox(width: 3),
        ],
        Text(text,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
      ],
    );
  }

  void _showDeleteDialog(
      BuildContext context, dynamic project, StoryProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Story?'),
        content: Text('Are you sure you want to delete "${project.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteProject(project.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Project deleted'),
                    backgroundColor: AppColors.info),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
