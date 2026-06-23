import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';
import 'package:workmitra/core/theme/app_theme.dart';
import 'package:workmitra/core/widgets/shared_widgets.dart';
import 'package:workmitra/features/applications/domain/application_model.dart';
import 'package:workmitra/features/applications/presentation/providers/application_providers.dart';

class ViewApplicantsScreen extends ConsumerWidget {
  final String jobId;

  const ViewApplicantsScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applicantsAsync = ref.watch(jobApplicationsProvider(jobId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Applicants'),
      ),
      body: applicantsAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (applicants) {
          if (applicants.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.people_outline_rounded,
              title: 'No Applicants Yet',
              subtitle: 'Workers will appear here when they apply for this job.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: applicants.length,
            itemBuilder: (context, index) {
              return ApplicantCard(
                application: applicants[index],
                onAccept: () async {
                  await ref
                      .read(applicationsNotifierProvider.notifier)
                      .updateStatus(applicants[index].applicationId, 'accepted');
                  ref.invalidate(jobApplicationsProvider(jobId));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Worker accepted! ✅'),
                        backgroundColor: AppTheme.successColor,
                      ),
                    );
                  }
                },
                onReject: () async {
                  await ref
                      .read(applicationsNotifierProvider.notifier)
                      .updateStatus(applicants[index].applicationId, 'rejected');
                  ref.invalidate(jobApplicationsProvider(jobId));
                },
                onRate: () => context.push(
                  '/rate/${applicants[index].jobId}/${applicants[index].workerId}/${applicants[index].applicationId}',
                ),
              ).animate().fadeIn(delay: Duration(milliseconds: index * 80));
            },
          );
        },
      ),
    );
  }
}

class ApplicantCard extends StatelessWidget {
  final ApplicationModel application;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onRate;

  const ApplicantCard({
    super.key,
    required this.application,
    required this.onAccept,
    required this.onReject,
    required this.onRate,
  });

  Color get _statusColor {
    switch (application.status) {
      case 'accepted':
        return AppTheme.successColor;
      case 'rejected':
        return AppTheme.errorColor;
      case 'completed':
        return AppTheme.infoColor;
      default:
        return AppTheme.warningColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                child: Text(
                  application.workerName.isNotEmpty
                      ? application.workerName[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                      fontSize: 18),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(application.workerName,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                            fontSize: 15)),
                    Text(application.workerPhone,
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
              StatusBadge(
                text: application.status.toUpperCase(),
                color: _statusColor,
              ),
            ],
          ),

          if (application.message.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceDark,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              ),
              child: Text(
                '"${application.message}"',
                style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                    fontStyle: FontStyle.italic),
              ),
            ),
          ],

          const SizedBox(height: 12),
          Text(
            'Applied ${timeago.format(application.appliedAt)}',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),

          if (application.isPending) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.errorColor,
                      side: const BorderSide(color: AppTheme.errorColor),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onAccept,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successColor,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text('Accept'),
                  ),
                ),
              ],
            ),
          ],

          if (application.isAccepted) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final uri = Uri(scheme: 'tel', path: application.workerPhone);
                      if (await canLaunchUrl(uri)) await launchUrl(uri);
                    },
                    icon: const Icon(Icons.call_rounded, size: 16),
                    label: const Text('Call Worker'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onRate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentColor,
                    ),
                    icon: const Icon(Icons.star_rounded, size: 16),
                    label: const Text('Rate'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
