import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/database/entities/search_history_entity.dart';
import '../../../core/utils/language_colors.dart';
import '../../repositories/domain/github_repo.dart';
import 'search_controller.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedLanguage;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _triggerSearch() {
    final baseQuery = _searchController.text.trim();
    if (baseQuery.isEmpty) {
      ref.read(searchQueryControllerProvider.notifier).clearSearch();
      return;
    }
    var fullQuery = baseQuery;
    if (_selectedLanguage != null) {
      fullQuery += ' language:$_selectedLanguage';
    }
    ref.read(searchQueryControllerProvider.notifier).search(fullQuery);
  }

  @override
  Widget build(BuildContext context) {
    final searchResults = ref.watch(searchQueryControllerProvider);
    final recentSearches = ref.watch(recentSearchesControllerProvider);
    final isQueryEmpty = _searchController.text.trim().isEmpty;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(124),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search repositories...',
                    prefixIcon: const Icon(LucideIcons.search, size: 18),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(LucideIcons.x, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              ref.read(searchQueryControllerProvider.notifier).clearSearch();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                  onChanged: (val) {
                    setState(() {});
                    _triggerSearch();
                  },
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    Icon(LucideIcons.slidersHorizontal, size: 16, color: colorScheme.onSurfaceVariant),
                    const SizedBox(width: 10),
                    ...['Dart', 'Python', 'JavaScript', 'Java', 'Rust', 'Go'].map((lang) {
                      final isSelected = _selectedLanguage == lang;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(lang),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedLanguage = selected ? lang : null;
                            });
                            _triggerSearch();
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: isQueryEmpty
          ? _buildRecentSearches(recentSearches)
          : _buildSearchResults(searchResults),
    );
  }

  Widget _buildRecentSearches(AsyncValue<List<SearchHistoryEntity>> recentSearchesAsync) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return recentSearchesAsync.when(
      data: (searches) {
        if (searches.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.search, size: 48, color: colorScheme.onSurfaceVariant),
                const SizedBox(height: 12),
                Text('No recent searches.', style: textTheme.bodyLarge),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent Searches', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  TextButton(
                    onPressed: () {
                      ref.read(recentSearchesControllerProvider.notifier).clearHistory();
                    },
                    child: const Text('Clear'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                itemCount: searches.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final search = searches[index];
                  return Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      leading: Icon(LucideIcons.history, size: 18, color: colorScheme.onSurfaceVariant),
                      title: Text(search.query),
                      trailing: Icon(LucideIcons.arrowUpLeft, size: 16, color: colorScheme.onSurfaceVariant),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      onTap: () {
                        _searchController.text = search.query;
                        setState(() {
                          _selectedLanguage = null;
                        });
                        _triggerSearch();
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildSearchResults(AsyncValue<List<GithubRepo>> searchResultsAsync) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return searchResultsAsync.when(
      data: (results) {
        if (results.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.folderSearch, size: 48, color: colorScheme.onSurfaceVariant),
                const SizedBox(height: 12),
                Text('No repositories found.', style: textTheme.bodyLarge),
              ],
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          itemCount: results.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final repo = results[index];
            return Card(
              margin: EdgeInsets.zero,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  context.push('/repo_detail', extra: {
                    'owner': repo.owner.login,
                    'repoName': repo.name,
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(LucideIcons.book, size: 18, color: colorScheme.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              repo.fullName,
                              style: textTheme.titleMedium?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (repo.description != null && repo.description!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          repo.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (repo.language != null) ...[
                            Icon(Icons.circle, size: 10, color: getLanguageColor(repo.language)),
                            const SizedBox(width: 6),
                            Text(
                              repo.language!,
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 16),
                          ],
                          Icon(LucideIcons.star, size: 14, color: colorScheme.onSurfaceVariant),
                          const SizedBox(width: 4),
                          Text(
                            '${repo.stargazersCount}',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Icon(LucideIcons.gitFork, size: 14, color: colorScheme.onSurfaceVariant),
                          const SizedBox(width: 4),
                          Text(
                            '${repo.forksCount}',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Error: $e')),
    );
  }
}
