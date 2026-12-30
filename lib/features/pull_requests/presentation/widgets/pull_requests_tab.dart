import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/widgets/error_view.dart';
import '../pull_requests_controller.dart';

class PullRequestsTab extends ConsumerWidget {
  final String owner;
  final String repo;

  const PullRequestsTab({
    super.key,
    required this.owner,
    required this.repo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prsState = ref.watch(pullRequestsControllerProvider(owner, repo));
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return prsState.when(
      data: (prs) {
        if (prs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.gitPullRequest, size: 48, color: colorScheme.onSurfaceVariant),
                const SizedBox(height: 12),
                Text('No open pull requests found.', style: textTheme.bodyLarge),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () => ref.read(pullRequestsControllerProvider(owner, repo).notifier).refresh(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16.0),
            itemCount: prs.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final pr = prs[index];
              return Card(
                margin: EdgeInsets.zero,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () async {
                    final url = Uri.parse(pr.htmlUrl);
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                LucideIcons.gitPullRequest,
                                size: 18,
                                color: Color(0xFFB48EAD), // Nord15 Purple
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                pr.title,
                                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '#${pr.number} opened ${DateFormat.yMMMd().format(pr.createdAt)} by ${pr.user.login}',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => ErrorView(
        message: 'Error loading pull requests: $error',
        onRetry: () => ref.read(pullRequestsControllerProvider(owner, repo).notifier).refresh(),
      ),
    );
  }
}
