/// App-wide constants. Keeping names here avoids typos in Firestore paths.
class AppConstants {
  AppConstants._();

  static const String appName = 'GymPass';

  // Firestore collection names (see firestore.rules).
  static const String usersCollection = 'users';
  static const String membershipsCollection = 'memberships';
  static const String classesCollection = 'classes';
  static const String bookingsCollection = 'bookings';
  static const String checkinsCollection = 'checkins';

  // User roles. New accounts are always members; staff are promoted
  // by the gym admin in the Firebase console.
  static const String roleMember = 'member';
  static const String roleStaff = 'staff';

  // Every new member gets a short trial plan so the app can be used right away.
  static const String trialPlanName = 'Trial';
  static const int trialDays = 7;

  // Home shows the expiry date in red this many days before it ends.
  static const int expiryWarningDays = 3;

  // Keeps live lists small so they stay within the Spark plan read quota.
  static const int historyLimit = 50;
  static const int classesLimit = 30;
}
