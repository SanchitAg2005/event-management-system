import 'dart:io';
import 'package:mongo_dart/mongo_dart.dart';
import '../../../../core/config/config_manager.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/entities/participant.dart';
import 'package:path/path.dart' as p;

class MongoDatasource {
  final ConfigManager _configManager;
  Db? _db;

  MongoDatasource({ConfigManager? configManager})
      : _configManager = configManager ?? ConfigManager();

  Db get db {
    if (_db == null || !_db!.isConnected) {
      throw StateError('MongoDB is not connected. Please connect first.');
    }
    return _db!;
  }

  bool get isConnected => _db != null && _db!.isConnected;

  Future<bool> connect() async {
    try {
      if (_db != null && _db!.isConnected) {
        return true;
      }

      final uri = _configManager.appConfig.mongoUri;
      AppLogger.info('Connecting to MongoDB Atlas at: $uri');
      
      _db = await Db.create(uri);
      await _db!.open().timeout(
        Duration(seconds: _configManager.appConfig.connectionTimeoutSeconds),
      );
      
      AppLogger.info('MongoDB connected successfully. Ready to stream participant records.');
      return true;
    } catch (e, stack) {
      AppLogger.error('Failed to connect to MongoDB', e, stack);
      return false;
    }
  }

  Future<void> disconnect() async {
    try {
      if (_db != null && _db!.isConnected) {
        await _db!.close();
        AppLogger.info('MongoDB connection closed.');
      }
    } catch (e) {
      AppLogger.error('Error closing MongoDB connection: $e');
    }
  }

  bool isQrFilePresent(String registrationId) {
    try {
      final outDir = _configManager.appConfig.outputDirectory;
      final file = File(p.join(outDir, '$registrationId.png'));
      return file.existsSync();
    } catch (_) {
      return false;
    }
  }

  Future<List<Participant>> fetchAllParticipants({String? query}) async {
    await connect();

    final usersColl = db.collection('users');
    final registrationsColl = db.collection('registrations');
    final eventsColl = db.collection('events');
    final teamsColl = db.collection('teams');
    final teamMembersColl = db.collection('teammembers');

    // 1. Fetch Events map for O(1) enrichment
    final rawEvents = await eventsColl.find().toList();
    final eventsMap = <String, Map<String, dynamic>>{};
    for (final e in rawEvents) {
      eventsMap[e['eventId'] as String? ?? ''] = e;
    }

    // 2. Query Users with optional search filter
    SelectorBuilder selector = where;
    if (query != null && query.trim().isNotEmpty) {
      final q = query.trim();
      final regex = RegExp(RegExp.escape(q), caseSensitive: false);
      selector = where
          .match('name', regex.pattern, caseInsensitive: true)
          .or(where.match('registrationId', regex.pattern, caseInsensitive: true))
          .or(where.match('email', regex.pattern, caseInsensitive: true))
          .or(where.match('whatsapp', regex.pattern, caseInsensitive: true))
          .or(where.match('institution', regex.pattern, caseInsensitive: true));
    }

    final rawUsers = await usersColl.find(selector.sortBy('createdAt', descending: true)).toList();

    // 3. Batch fetch all Registrations for these users
    final userRegIds = rawUsers.map((u) => u['registrationId'] as String? ?? '').where((id) => id.isNotEmpty).toList();
    
    final rawRegistrations = await registrationsColl.find(
      where.oneFrom('registrationId', userRegIds),
    ).toList();

    // Group registrations by userId
    final registrationsByUser = <String, List<Map<String, dynamic>>>{};
    for (final r in rawRegistrations) {
      final uid = r['registrationId'] as String? ?? '';
      registrationsByUser.putIfAbsent(uid, () => []).add(r);
    }

    // 4. Batch fetch Team details for teams referenced in registrations
    final teamIds = rawRegistrations
        .map((r) => r['teamId'] as String?)
        .where((tid) => tid != null && tid.isNotEmpty)
        .cast<String>()
        .toSet()
        .toList();

    final teamsMap = <String, Map<String, dynamic>>{};
    if (teamIds.isNotEmpty) {
      final rawTeams = await teamsColl.find(where.oneFrom('teamId', teamIds)).toList();
      for (final t in rawTeams) {
        teamsMap[t['teamId'] as String? ?? ''] = t;
      }
    }

    // 5. Batch fetch Team Members (try 'teammembers', fallback gracefully if empty or error)
    final teamMembersByTeam = <String, List<Map<String, dynamic>>>{};
    if (teamIds.isNotEmpty) {
      try {
        final rawMembers = await teamMembersColl.find(where.oneFrom('teamId', teamIds)).toList();
        for (final m in rawMembers) {
          final tid = m['teamId'] as String? ?? '';
          teamMembersByTeam.putIfAbsent(tid, () => []).add(m);
        }
      } catch (e) {
        AppLogger.warn('Notice: Could not query teammembers collection ($e). Proceeding without member list.');
      }
    }

    // 6. Assemble complete Participant entities
    final participants = <Participant>[];

    for (final u in rawUsers) {
      final regId = (u['registrationId'] as String? ?? '').toUpperCase().trim();
      final userRegs = registrationsByUser[regId] ?? [];

      final enrolledEvents = <EnrolledEvent>[];
      final userTeams = <TeamInfo>[];

      for (final r in userRegs) {
        final evId = r['eventId'] as String? ?? '';
        final evMeta = eventsMap[evId] ?? {};
        final evName = evMeta['name'] as String? ?? evId;
        final evCat = evMeta['category'] as String? ?? 'General';
        final regType = r['registrationType'] as String? ?? 'INDIVIDUAL';
        final tid = r['teamId'] as String?;
        final status = r['status'] as String? ?? 'CONFIRMED';

        enrolledEvents.add(EnrolledEvent(
          eventId: evId,
          eventName: evName,
          category: evCat,
          registrationType: regType,
          teamId: tid,
          status: status,
        ));

        // If team registration, build TeamInfo
        if (tid != null && teamsMap.containsKey(tid)) {
          final tMeta = teamsMap[tid]!;
          final membersRaw = teamMembersByTeam[tid] ?? [];
          final memberList = membersRaw.map((m) {
            return TeamMemberInfo(
              userId: m['userId'] as String? ?? '',
              name: m['userId'] == regId ? (u['name'] as String? ?? '') : (m['userId'] as String? ?? ''),
              role: m['role'] as String? ?? 'Member',
            );
          }).toList();

          userTeams.add(TeamInfo(
            teamId: tid,
            eventId: evId,
            eventName: evName,
            leaderId: tMeta['leaderId'] as String? ?? '',
            leaderName: tMeta['leaderId'] == regId ? (u['name'] as String? ?? '') : (tMeta['leaderId'] as String? ?? ''),
            status: tMeta['status'] as String? ?? 'forming',
            memberCount: (tMeta['memberCount'] as num?)?.toInt() ?? 1,
            members: memberList,
          ));
        }
      }

      final inst = (u['institution'] as String? ?? u['college'] as String? ?? u['university'] as String? ?? '').trim();
      final crs = (u['course'] as String? ?? u['branch'] as String? ?? u['department'] as String? ?? u['dept'] as String? ?? '').trim();
      final sem = (u['semester']?.toString() ?? u['sem']?.toString() ?? u['semesterNo']?.toString() ?? u['year']?.toString() ?? u['academicYear']?.toString() ?? '').trim();

      participants.add(Participant(
        registrationId: regId,
        name: u['name'] as String? ?? 'Unknown',
        age: (u['age'] as num?)?.toInt() ?? 0,
        gender: u['gender'] as String? ?? 'Unspecified',
        email: u['email'] as String? ?? '',
        whatsapp: u['whatsapp'] as String? ?? '',
        institution: inst,
        course: crs,
        semester: sem,
        paymentUTR: u['paymentUTR'] as String? ?? '',
        paymentScreenshotUrl: u['paymentScreenshotUrl'] as String? ?? '',
        registeredAt: u['createdAt'] is DateTime ? u['createdAt'] as DateTime : DateTime.now(),
        enrolledEvents: enrolledEvents,
        teams: userTeams,
        isQrGenerated: isQrFilePresent(regId),
      ));
    }

    return participants;
  }

  Future<Participant?> fetchParticipantById(String registrationId) async {
    final list = await fetchAllParticipants(query: registrationId);
    for (final p in list) {
      if (p.registrationId.toUpperCase() == registrationId.toUpperCase()) {
        return p;
      }
    }
    return null;
  }
}
