import 'package:qr_management_software/features/participants/domain/entities/participant.dart';
import 'package:qr_management_software/features/participants/domain/repositories/i_participant_repository.dart';
import 'package:qr_management_software/features/participants/data/datasources/mongo_datasource.dart';

class ParticipantRepositoryImpl implements IParticipantRepository {
  final MongoDatasource _datasource;

  ParticipantRepositoryImpl({
    MongoDatasource? datasource,
  }) : _datasource = datasource ?? MongoDatasource();

  @override
  Future<bool> testConnection() async {
    return await _datasource.connect();
  }

  @override
  Future<List<Participant>> fetchParticipants({String? searchQuery}) async {
    return await _datasource.fetchAllParticipants(query: searchQuery);
  }

  @override
  Future<Participant?> getParticipantById(String registrationId) async {
    return await _datasource.fetchParticipantById(registrationId);
  }

  @override
  bool checkQrExists(String registrationId) {
    return _datasource.isQrFilePresent(registrationId);
  }

  @override
  Future<Map<String, int>> getStatistics() async {
    final participants = await fetchParticipants();
    int generatedCount = 0;
    int pendingCount = 0;

    for (final p in participants) {
      if (checkQrExists(p.registrationId)) {
        generatedCount++;
      } else {
        pendingCount++;
      }
    }

    return {
      'total': participants.length,
      'generated': generatedCount,
      'pending': pendingCount,
    };
  }
}
