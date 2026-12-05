class ApiEndpoints {
  static const String login = '/login';
  static const String logout = '/logout';
  static const String assignment = '/assignment';
  static const String events = '/events';
  static String eventDetails(String eventId) => '/events/$eventId';
  static String eventLifecycle(String eventId) => '/events/$eventId/lifecycle';
  static String eventParticipants(String eventId) => '/events/$eventId/participants';
  static String eventAttendance(String eventId) => '/events/$eventId/attendance';
  static String markAttendance(String eventId) => '/events/$eventId/attendance';
  static String declareWinner(String eventId) => '/events/$eventId/winners';
  static String eventWinners(String eventId) => '/events/$eventId/winners';
  static const String notifications = '/notifications';
  static const String sosContacts = '/sos';
  static const String health = '/health';
}
