import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/widgets/error_view.dart';
import 'repo_detail_controller.dart';
import '../../issues/presentation/widgets/issues_tab.dart';
import '../../pull_requests/presentation/widgets/pull_requests_tab.dart';

class RepoDetailScreen extends ConsumerWidget {
  final String owner;
  final String repoName;

  const RepoDetailScreen({
    super.key,
    required this.owner,
    required this.repoName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readmeAsync = ref.watch(repoReadmeControllerProvider(owner, repoName));
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            children: [
              Text(repoName, overflow: TextOverflow.ellipsis),
              Text(
                owner,
                style: textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(LucideIcons.externalLink),
              tooltip: 'Open on GitHub',
              onPressed: () async {
                final url = Uri.parse('https://github.com/$owner/$repoName');
                if (await canLaunchUrl(url)) {
                  await launchUrl(url);
                }
              },
            ),
          ],
          bottom: TabBar(
            indicatorColor: colorScheme.primary,
            labelColor: colorScheme.primary,
            unselectedLabelColor: colorScheme.onSurfaceVariant,
            tabs: const [
              Tab(text: 'README'),
              Tab(text: 'Issues'),
              Tab(text: 'Pull Requests'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // README Tab
            readmeAsync.when(
              data: (readmeContent) {
                if (readmeContent == null || readmeContent.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(LucideIcons.fileText, size: 48, color: colorScheme.onSurfaceVariant),
                        const SizedBox(height: 12),
                        Text('No README.md found.', style: textTheme.bodyLarge),
                      ],
                    ),
                  );
                }
                return Markdown(
                  data: readmeContent,
                  padding: const EdgeInsets.all(20),
                  styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
                    codeblockDecoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colorScheme.outline),
                    ),
                    blockquoteDecoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border(
                        left: BorderSide(color: colorScheme.primary, width: 3),
                      ),
                    ),
                  ),
                  onTapLink: (text, href, title) async {
                    if (href != null) {
                      final url = Uri.parse(href);
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url);
                      }
                    }
                  },
                  selectable: true,
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => ErrorView(
                message: 'Failed to load README.',
                onRetry: () => ref.invalidate(repoReadmeControllerProvider(owner, repoName)),
              ),
            ),
            // Issues Tab
            IssuesTab(owner: owner, repo: repoName),
            // Pull Requests Tab
            PullRequestsTab(owner: owner, repo: repoName),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            ref.read(repoStarControllerProvider(owner, repoName).notifier).starRepo();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Repo queued for starring! It will sync when online.')),
            );
          },
          icon: const Icon(LucideIcons.star),
          label: const Text('Star Repo'),
        ),
      ),
    );
  }
}
