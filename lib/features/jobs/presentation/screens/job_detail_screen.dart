import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:workmitra/core/theme/app_theme.dart';
import 'package:workmitra/core/widgets/shared_widgets.dart';
import 'package:workmitra/features/applications/presentation/providers/application_providers.dart';
import 'package:workmitra/features/auth/presentation/providers/auth_providers.dart';
import 'package:workmitra/features/jobs/domain/job_model.dart';
import 'package:workmitra/features/jobs/presentation/providers/job_providers.dart';
import 'package:workmitra/features/jobs/presentation/screens/job_feed_screen.dart';

class JobDetailScreen extends ConsumerWidget {
  final String jobId;

  const JobDetailScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobAsync = ref.watch(jobDetailProvider(jobId));
    final user = ref.watch(currentUserProvider);
    final isWorker = user?.isWorker ?? false;

    return jobAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppTheme.primaryColor)),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Error: $e')),
      ),
      data: (job) {
        if (job == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Job not found')),
          );
        }
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // Header SliverAppBar
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 60),
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.work_rounded,
                                size: 36, color: Colors.white),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            job.jobType,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
                  title: Text(
                    job.title,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Urgency badge
                      Row(
                        children: [
                          StatusBadge(
                            text: job.urgency,
                            color: job.urgency == 'Urgent'
                                ? AppTheme.errorColor
                                : job.urgency == 'High'
                                    ? AppTheme.accentColor
                                    : AppTheme.warningColor,
                            icon: Icons.bolt_rounded,
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(
                            text: job.status.toUpperCase(),
                            color: job.isOpen
                                ? AppTheme.successColor
                                : AppTheme.textSecondary,
                          ),
                        ],
                      ).animate().fadeIn(delay: 100.ms),
                      const SizedBox(height: 20),

                      // Key stats grid
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 2.5,
                        children: [
                          _StatTile(
                            icon: Icons.currency_rupee_rounded,
                            label: 'Daily Wage',
                            value: '₹${job.dailyWage.toInt()}',
                            color: AppTheme.successColor,
                          ),
                          _StatTile(
                            icon: Icons.people_rounded,
                            label: 'Workers Needed',
                            value: '${job.workersNeeded}',
                            color: AppTheme.primaryColor,
                          ),
                          _StatTile(
                            icon: Icons.schedule_rounded,
                            label: 'Duration',
                            value: job.duration.isEmpty ? 'Not set' : job.duration,
                            color: AppTheme.warningColor,
                          ),
                          _StatTile(
                            icon: Icons.event_rounded,
                            label: 'Start Date',
                            value:
                                '${job.startDate.day}/${job.startDate.month}/${job.startDate.year}',
                            color: AppTheme.infoColor,
                          ),
                        ],
                      ).animate().fadeIn(delay: 150.ms),
                      const SizedBox(height: 20),

                      // Employer info
                      GlassCard(
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: AppTheme.accentColor.withValues(alpha: 0.2),
                              child: const Icon(Icons.business_rounded,
                                  color: AppTheme.accentColor),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(job.employerName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.textPrimary)),
                                Text('Posted ${timeago.format(job.createdAt)}',
                                    style: const TextStyle(
                                        fontSize: 12, color: AppTheme.textSecondary)),
                              ],
                            ),
                            const Spacer(),
                            const Icon(Icons.verified_rounded,
                                color: AppTheme.primaryColor),
                          ],
                        ),
                      ).animate().fadeIn(delay: 200.ms),
                      const SizedBox(height: 16),

                      // Location
                      GlassCard(
                        child: Row(
                          children: [
                            const Icon(Icons.location_on_rounded,
                                color: AppTheme.errorColor),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Location',
                                      style: TextStyle(
                                          fontSize: 12, color: AppTheme.textSecondary)),
                                  Text(
                                    job.location.isEmpty ? job.city : '${job.location}, ${job.city}',
                                    style: const TextStyle(
                                        color: AppTheme.textPrimary,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 250.ms),
                      const SizedBox(height: 16),

                      // Description
                      Text('Job Description',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(
                        job.description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              height: 1.6,
                            ),
                      ).animate().fadeIn(delay: 300.ms),
                      const SizedBox(height: 16),

                      // Applicants count
                      Row(
                        children: [
                          const Icon(Icons.people_outline_rounded,
                              size: 16, color: AppTheme.textSecondary),
                          const SizedBox(width: 6),
                          Text('${job.applicantCount} people have applied',
                              style: const TextStyle(
                                  color: AppTheme.textSecondary, fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 28),

                      // Action buttons
                      if (isWorker && job.isOpen)
                        _ApplyButton(job: job)
                      else if (!isWorker)
                        OutlinedButton.icon(
                          onPressed: () =>
                              context.push('/applicants/${job.jobId}'),
                          icon: const Icon(Icons.people_rounded),
                          label: Text(
                              'View Applicants (${job.applicantCount})'),
                        ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatTile(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 10, color: AppTheme.textSecondary)),
                Text(value,
                    style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold, color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplyButton extends ConsumerStatefulWidget {
  final JobModel job;

  const _ApplyButton({required this.job});

  @override
  ConsumerState<_ApplyButton> createState() => _ApplyButtonState();
}

class _ApplyButtonState extends ConsumerState<_ApplyButton> {
  final _msgController = TextEditingController();

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  void _showApplyDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Apply for this Job',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(widget.job.title,
                style: const TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 20),
            AppTextField(
              label: 'Message to Employer (Optional)',
              hint: 'Tell them why you are the right person for this job...',
              controller: _msgController,
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            GradientButton(
              text: 'Submit Application',
              icon: Icons.send_rounded,
              onPressed: () async {
                final user = ref.read(currentUserProvider)!;
                final success = await ref
                    .read(applicationsNotifierProvider.notifier)
                    .apply(
                      jobId: widget.job.jobId,
                      jobTitle: widget.job.title,
                      workerId: user.uid,
                      workerName: user.name,
                      workerPhone: user.phone,
                      message: _msgController.text.trim(),
                    );
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted && success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Application submitted! 🎉'),
                      backgroundColor: AppTheme.successColor,
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasApplied = ref.watch(hasAppliedProvider(widget.job.jobId));
    return hasApplied.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (applied) => applied
          ? Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: AppTheme.successColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                border: Border.all(color: AppTheme.successColor),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_rounded, color: AppTheme.successColor),
                  SizedBox(width: 8),
                  Text('Already Applied',
                      style: TextStyle(
                          color: AppTheme.successColor,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            )
          : GradientButton(
              text: 'Apply for This Job',
              icon: Icons.send_rounded,
              onPressed: _showApplyDialog,
            ),
    );
  }
}
