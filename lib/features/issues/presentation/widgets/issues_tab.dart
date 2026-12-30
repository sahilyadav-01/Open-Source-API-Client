import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/widgets/error_view.dart';
import '../issues_controller.dart';

class IssuesTab extends ConsumerWidget {
  final String owner;
  final String repo;

  const IssuesTab({
    super.key,
    required this.owner,
    required this.repo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issuesState = ref.watch(issuesControllerProvider(owner, repo));
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return issuesState.when(
      data: (issues) {
        if (issues.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.circleDot, size: 48, color: colorScheme.onSurfaceVariant),
                const SizedBox(height: 12),
                Text('No open issues found.', style: textTheme.bodyLarge),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () => ref.read(issuesControllerProvider(owner, repo).notifier).refresh(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16.0),
            itemCount: issues.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final issue = issues[index];
              return Card(
                margin: EdgeInsets.zero,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () async {
                    final url = Uri.parse(issue.htmlUrl);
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
                                LucideIcons.circleDot,
                                size: 18,
                                color: Color(0xFFA3BE8C), // Nord14 Green
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                issue.title,
                                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '#${issue.number} opened ${DateFormat.yMMMd().format(issue.createdAt)} by ${issue.user.login}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            if (issue.comments > 0) ...[
                              Icon(LucideIcons.messageSquare, size: 14, color: colorScheme.onSurfaceVariant),
                              const SizedBox(width: 4),
                              Text(
                                '${issue.comments}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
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
        message: 'Error loading issues: $error',
        onRetry: () => ref.read(issuesControllerProvider(owner, repo).notifier).refresh(),
      ),
    );
  }
}
