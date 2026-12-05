import 'package:get_it/get_it.dart';
import 'package:qr_management_software/core/config/config_manager.dart';
import 'package:qr_management_software/core/crypto/aes_gcm_encryptor.dart';
import 'package:qr_management_software/features/participants/data/datasources/mongo_datasource.dart';
import 'package:qr_management_software/features/participants/data/repositories/participant_repository_impl.dart';
import 'package:qr_management_software/features/participants/domain/repositories/i_participant_repository.dart';
import 'package:qr_management_software/features/participants/presentation/bloc/participant_bloc.dart';
import 'package:qr_management_software/features/qr_generator/infrastructure/qr_render_engine.dart';
import 'package:qr_management_software/features/qr_generator/infrastructure/isolate_qr_worker.dart';
import 'package:qr_management_software/features/qr_generator/presentation/bloc/qr_generation_bloc.dart';
import 'package:qr_management_software/features/delivery/data/datasources/sqlite_email_history_datasource.dart';
import 'package:qr_management_software/features/delivery/data/repositories/email_history_repository_impl.dart';
import 'package:qr_management_software/features/delivery/domain/repositories/i_email_history_repository.dart';
import 'package:qr_management_software/features/delivery/infrastructure/smtp_mailer.dart';
import 'package:qr_management_software/features/delivery/infrastructure/badge_printer.dart';
import 'package:qr_management_software/features/delivery/presentation/bloc/delivery_bloc.dart';

final sl = GetIt.instance;

Future<void> initServiceLocator() async {
  // Core Singletons
  final configManager = ConfigManager();
  await configManager.initialize();
  sl.registerSingleton<ConfigManager>(configManager);

  sl.registerLazySingleton<AesGcmEncryptor>(() => AesGcmEncryptor(configManager: sl()));

  // Data Sources & Repositories
  sl.registerLazySingleton<MongoDatasource>(() => MongoDatasource(configManager: sl()));
  sl.registerLazySingleton<IParticipantRepository>(
    () => ParticipantRepositoryImpl(datasource: sl()),
  );

  sl.registerLazySingleton<SqliteEmailHistoryDatasource>(() => SqliteEmailHistoryDatasource());
  sl.registerLazySingleton<IEmailHistoryRepository>(
    () => EmailHistoryRepositoryImpl(datasource: sl()),
  );

  // QR Services
  sl.registerLazySingleton<QrRenderEngine>(
    () => QrRenderEngine(configManager: sl(), encryptor: sl()),
  );
  sl.registerLazySingleton<IsolateQrWorker>(
    () => IsolateQrWorker(),
  );

  // Delivery Services
  sl.registerLazySingleton<SmtpMailer>(() => SmtpMailer(configManager: sl()));
  sl.registerLazySingleton<BadgePrinter>(() => BadgePrinter(configManager: sl()));

  // Blocs
  sl.registerFactory<ParticipantBloc>(() => ParticipantBloc(repository: sl()));
  sl.registerFactory<QrGenerationBloc>(() => QrGenerationBloc(worker: sl()));
  sl.registerFactory<DeliveryBloc>(
    () => DeliveryBloc(mailer: sl(), printer: sl(), historyRepo: sl()),
  );
}
