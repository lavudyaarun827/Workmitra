import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:workmitra/core/constants/app_constants.dart';
import 'package:workmitra/core/theme/app_theme.dart';
import 'package:workmitra/core/widgets/shared_widgets.dart';
import 'package:workmitra/features/jobs/domain/job_model.dart';
import 'package:workmitra/features/jobs/presentation/providers/job_providers.dart';

class JobFeedScreen extends ConsumerWidget {
  const JobFeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsState = ref.watch(jobsProvider);
    final filter = ref.watch(jobFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Jobs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(jobsProvider.notifier).loadJobs(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter bar
          _FilterBar(filter: filter, ref: ref),
          // Job list
          Expanded(
            child: jobsState.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppTheme.primaryColor),
              ),
              error: (e, _) => EmptyStateWidget(
                icon: Icons.error_outline_rounded,
                title: 'Something went wrong',
                subtitle: e.toString(),
                buttonText: 'Retry',
                onButtonPressed: () =>
                    ref.read(jobsProvider.notifier).loadJobs(),
              ),
              data: (jobs) {
                if (jobs.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.work_off_rounded,
                    title: 'No Jobs Found',
                    subtitle:
                        'No open jobs found. Try adjusting your filters.',
                    buttonText: 'Clear Filters',
                    onButtonPressed: () => ref
                        .read(jobFilterProvider.notifier)
                        .state = const JobFilter(),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: jobs.length,
                  itemBuilder: (context, index) {
                    return JobCard(
                      job: jobs[index],
                      onTap: () =>
                          context.push('/job-detail/${jobs[index].jobId}'),
                    ).animate().fadeIn(
                          delay: Duration(milliseconds: index * 80),
                          duration: 400.ms,
                        );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final JobFilter filter;
  final WidgetRef ref;

  const _FilterBar({required this.filter, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: AppTheme.surfaceDark,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // City filter
            _FilterChip(
              label: filter.city.isEmpty ? 'All Cities' : filter.city,
              icon: Icons.location_on_rounded,
              isActive: filter.city.isNotEmpty,
              onTap: () => _showCityPicker(context),
            ),
            const SizedBox(width: 8),
            // Job type filter
            _FilterChip(
              label: filter.jobType.isEmpty ? 'All Types' : filter.jobType,
              icon: Icons.work_rounded,
              isActive: filter.jobType.isNotEmpty,
              onTap: () => _showJobTypePicker(context),
            ),
            if (filter.city.isNotEmpty || filter.jobType.isNotEmpty) ...[
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Clear',
                icon: Icons.close_rounded,
                isActive: false,
                onTap: () => ref.read(jobFilterProvider.notifier).state =
                    const JobFilter(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showCityPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Select City',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary),
            ),
          ),
          ...AppConstants.cities.map(
            (city) => ListTile(
              title: Text(city, style: const TextStyle(color: AppTheme.textPrimary)),
              trailing: filter.city == city
                  ? const Icon(Icons.check_rounded, color: AppTheme.primaryColor)
                  : null,
              onTap: () {
                ref.read(jobFilterProvider.notifier).state =
                    filter.copyWith(city: city);
                Navigator.pop(ctx);
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showJobTypePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Select Job Type',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary),
            ),
          ),
          ...AppConstants.jobTypes.map(
            (type) => ListTile(
              title: Text(type, style: const TextStyle(color: AppTheme.textPrimary)),
              trailing: filter.jobType == type
                  ? const Icon(Icons.check_rounded, color: AppTheme.primaryColor)
                  : null,
              onTap: () {
                ref.read(jobFilterProvider.notifier).state =
                    filter.copyWith(jobType: type);
                Navigator.pop(ctx);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? AppTheme.primaryColor.withValues(alpha: 0.15)
              : AppTheme.cardDark,
          borderRadius: BorderRadius.circular(AppTheme.radiusRound),
          border: Border.all(
            color: isActive ? AppTheme.primaryColor : AppTheme.dividerDark,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 14,
                color:
                    isActive ? AppTheme.primaryColor : AppTheme.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color:
                    isActive ? AppTheme.primaryColor : AppTheme.textSecondary,
                fontWeight:
                    isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class JobCard extends StatelessWidget {
  final JobModel job;
  final VoidCallback onTap;

  const JobCard({super.key, required this.job, required this.onTap});

  Color get _urgencyColor {
    switch (job.urgency.toLowerCase()) {
      case 'urgent':
        return AppTheme.errorColor;
      case 'high':
        return AppTheme.accentColor;
      case 'medium':
        return AppTheme.warningColor;
      default:
        return AppTheme.successColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Job type icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                ),
                child: const Icon(Icons.work_rounded,
                    color: AppTheme.primaryColor, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      job.employerName,
                      style: const TextStyle(
                          fontSize: 13, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              StatusBadge(
                text: job.urgency,
                color: _urgencyColor,
                icon: Icons.bolt_rounded,
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Info chips row
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _InfoChip(
                  icon: Icons.location_on_rounded,
                  label: job.city,
                  color: AppTheme.infoColor),
              _InfoChip(
                  icon: Icons.currency_rupee_rounded,
                  label: '₹${job.dailyWage.toInt()}/day',
                  color: AppTheme.successColor),
              _InfoChip(
                  icon: Icons.people_rounded,
                  label: '${job.workersNeeded} workers',
                  color: AppTheme.primaryColor),
              if (job.duration.isNotEmpty)
                _InfoChip(
                    icon: Icons.schedule_rounded,
                    label: job.duration,
                    color: AppTheme.warningColor),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: AppTheme.dividerDark, height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.people_outline_rounded,
                  size: 14, color: AppTheme.textSecondary),
              const SizedBox(width: 4),
              Text(
                '${job.applicantCount} applied',
                style: const TextStyle(
                    fontSize: 12, color: AppTheme.textSecondary),
              ),
              const Spacer(),
              const Icon(Icons.access_time_rounded,
                  size: 14, color: AppTheme.textSecondary),
              const SizedBox(width: 4),
              Text(
                timeago.format(job.createdAt),
                style: const TextStyle(
                    fontSize: 12, color: AppTheme.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  fontSize: 12, color: color, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
