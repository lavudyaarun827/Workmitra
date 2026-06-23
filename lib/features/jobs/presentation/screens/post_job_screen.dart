import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:workmitra/core/constants/app_constants.dart';
import 'package:workmitra/core/theme/app_theme.dart';
import 'package:workmitra/core/widgets/shared_widgets.dart';
import 'package:workmitra/features/auth/presentation/providers/auth_providers.dart';
import 'package:workmitra/features/jobs/domain/job_model.dart';
import 'package:workmitra/features/jobs/presentation/providers/job_providers.dart';

class PostJobScreen extends ConsumerStatefulWidget {
  const PostJobScreen({super.key});

  @override
  ConsumerState<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends ConsumerState<PostJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  final _wageController = TextEditingController();
  final _workersController = TextEditingController(text: '1');
  final _durationController = TextEditingController();

  String _selectedCity = '';
  String _selectedJobType = '';
  String _selectedUrgency = 'Medium';
  DateTime _startDate = DateTime.now().add(const Duration(days: 1));

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _locationController.dispose();
    _wageController.dispose();
    _workersController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(primary: AppTheme.primaryColor),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _postJob() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCity.isEmpty || _selectedJobType.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    final user = ref.read(currentUserProvider)!;
    final job = JobModel(
      jobId: 'job_${DateTime.now().millisecondsSinceEpoch}',
      employerId: user.uid,
      employerName: user.name,
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      location: _locationController.text.trim(),
      city: _selectedCity,
      jobType: _selectedJobType,
      workersNeeded: int.tryParse(_workersController.text) ?? 1,
      dailyWage: double.tryParse(_wageController.text) ?? 0,
      urgency: _selectedUrgency,
      status: 'open',
      startDate: _startDate,
      duration: _durationController.text.trim(),
      applicantCount: 0,
      createdAt: DateTime.now(),
    );

    await ref.read(jobsProvider.notifier).postJob(job);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Job posted successfully! 🎉'),
          backgroundColor: AppTheme.successColor,
        ),
      );
      context.pop();
    }
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(color: AppTheme.textSecondary)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceDark,
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(color: AppTheme.dividerDark),
          ),
          child: DropdownButtonFormField<String>(
            value: value?.isEmpty == true ? null : value,
            hint: Text('Select $label'),
            dropdownColor: AppTheme.cardDark,
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            items: items
                .map((i) => DropdownMenuItem(value: i, child: Text(i)))
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final jobsState = ref.watch(jobsProvider);
    final isLoading = jobsState.isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Post a Job')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                label: 'Job Title *',
                hint: 'e.g. Plumber needed for bathroom',
                controller: _titleController,
                prefixIcon: Icons.work_rounded,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Enter job title' : null,
              ).animate().fadeIn(delay: 50.ms),
              const SizedBox(height: 16),

              AppTextField(
                label: 'Job Description *',
                hint: 'Describe the work in detail...',
                controller: _descController,
                prefixIcon: Icons.description_rounded,
                maxLines: 4,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Enter description' : null,
              ).animate().fadeIn(delay: 100.ms),
              const SizedBox(height: 16),

              AppTextField(
                label: 'Location / Address',
                hint: 'e.g. 12, MG Road, Koramangala',
                controller: _locationController,
                prefixIcon: Icons.location_on_rounded,
              ).animate().fadeIn(delay: 150.ms),
              const SizedBox(height: 16),

              _buildDropdown(
                label: 'City *',
                value: _selectedCity,
                items: AppConstants.cities,
                onChanged: (v) => setState(() => _selectedCity = v ?? ''),
              ).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 16),

              _buildDropdown(
                label: 'Job Type *',
                value: _selectedJobType,
                items: AppConstants.jobTypes,
                onChanged: (v) => setState(() => _selectedJobType = v ?? ''),
              ).animate().fadeIn(delay: 250.ms),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Daily Wage (₹) *',
                      hint: '700',
                      controller: _wageController,
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.currency_rupee_rounded,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'Workers Needed *',
                      hint: '1',
                      controller: _workersController,
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.people_rounded,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 300.ms),
              const SizedBox(height: 16),

              AppTextField(
                label: 'Duration',
                hint: 'e.g. 3 days',
                controller: _durationController,
                prefixIcon: Icons.calendar_today_rounded,
              ).animate().fadeIn(delay: 350.ms),
              const SizedBox(height: 16),

              _buildDropdown(
                label: 'Urgency',
                value: _selectedUrgency,
                items: AppConstants.urgencyLevels,
                onChanged: (v) => setState(() => _selectedUrgency = v ?? 'Medium'),
              ).animate().fadeIn(delay: 400.ms),
              const SizedBox(height: 16),

              // Start date picker
              GlassCard(
                onTap: _pickDate,
                child: Row(
                  children: [
                    const Icon(Icons.event_rounded, color: AppTheme.primaryColor),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Start Date',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppTheme.textSecondary)),
                        Text(
                          '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Icon(Icons.chevron_right_rounded,
                        color: AppTheme.textSecondary),
                  ],
                ),
              ).animate().fadeIn(delay: 450.ms),

              const SizedBox(height: 28),
              GradientButton(
                text: 'Post Job',
                icon: Icons.publish_rounded,
                isLoading: isLoading,
                onPressed: _postJob,
              ).animate().fadeIn(delay: 500.ms),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
