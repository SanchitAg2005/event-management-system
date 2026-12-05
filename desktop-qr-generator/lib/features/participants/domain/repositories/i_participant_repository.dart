import '../entities/participant.dart';

abstract class IParticipantRepository {
  Future<bool> testConnection();
  Future<List<Participant>> fetchParticipants({String? searchQuery});
  Future<Participant?> getParticipantById(String registrationId);
  Future<Map<String, int>> getStatistics();
  bool checkQrExists(String registrationId);
}
