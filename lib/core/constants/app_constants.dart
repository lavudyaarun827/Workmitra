// App-wide constants for WorkMitra

class AppConstants {
  AppConstants._();

  static const String appName = 'WorkMitra';
  static const String appTagline = 'Find Work. Find Workers. Instantly.';

  // Roles
  static const String roleWorker = 'worker';
  static const String roleEmployer = 'employer';

  // Job Types
  static const List<String> jobTypes = [
    'Construction',
    'Plumbing',
    'Electrical',
    'Painting',
    'Carpentry',
    'Masonry',
    'Welding',
    'Tiling',
    'Roofing',
    'Landscaping',
    'Cleaning',
    'General Labour',
  ];

  // Skills (same as job types for matching)
  static const List<String> skills = jobTypes;

  // Urgency Levels
  static const List<String> urgencyLevels = [
    'Low',
    'Medium',
    'High',
    'Urgent',
  ];

  // Cities (mock location data for MVP)
  static const List<String> cities = [
    'Mumbai',
    'Delhi',
    'Bangalore',
    'Hyderabad',
    'Ahmedabad',
    'Chennai',
    'Kolkata',
    'Pune',
    'Jaipur',
    'Lucknow',
    'Kanpur',
    'Nagpur',
    'Indore',
    'Thane',
    'Bhopal',
    'Visakhapatnam',
    'Patna',
    'Vadodara',
    'Ghaziabad',
    'Ludhiana',
  ];

  // Job Status
  static const String jobStatusOpen = 'open';
  static const String jobStatusInProgress = 'in_progress';
  static const String jobStatusCompleted = 'completed';
  static const String jobStatusCancelled = 'cancelled';

  // Application Status
  static const String applicationPending = 'pending';
  static const String applicationAccepted = 'accepted';
  static const String applicationRejected = 'rejected';
  static const String applicationCompleted = 'completed';
}
