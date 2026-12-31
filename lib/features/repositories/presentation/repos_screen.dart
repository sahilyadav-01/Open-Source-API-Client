import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/repo_card.dart';
import 'repos_controller.dart';

class ReposScreen extends ConsumerStatefulWidget {
  final String username;

  const ReposScreen({super.key, required this.username});

  @override
  ConsumerState<ReposScreen> createState() => _ReposScreenState();
}

class _ReposScreenState extends ConsumerState<ReposScreen> {
  final ScrollController _scrollController = ScrollController();
  int _page = 1;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _onScroll() async {
    if (_isLoadingMore) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _isLoadingMore = true;
      _page++;
      try {
        await ref
            .read(reposControllerProvider(widget.username).notifier)
            .loadMore(widget.username, _page);
      } finally {
        _isLoadingMore = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reposAsync = ref.watch(reposControllerProvider(widget.username));

    return Scaffold(
      appBar: AppBar(title: const Text('Repositories')),
      body: reposAsync.when(
        data: (repos) {
          if (repos.isEmpty) {
            return const EmptyStateView(
              icon: LucideIcons.folder,
              title: 'No repositories found',
              subtitle: 'Pull down to refresh or check your connection.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              _page = 1;
              await ref.read(reposControllerProvider(widget.username).notifier).refresh();
            },
            child: ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.all(16.0),
              itemCount: repos.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final repo = repos[index];
                return RepoCard(
                  repo: repo,
                  onTap: () {
                    context.push('/repo_detail', extra: {
                      'owner': repo.owner.login,
                      'repoName': repo.name,
                    });
                  },
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => ErrorView(
          message: 'Error loading repositories: $err',
          onRetry: () => ref.read(reposControllerProvider(widget.username).notifier).refresh(),
        ),
      ),
    );
  }
}
