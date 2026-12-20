import 'package:curely/core/global_cubits/active_profile_cubit/active_dependent_cubit.dart';
import 'package:curely/core/global_cubits/theme_cubit/theme_cubit.dart';
import 'package:curely/core/repos/images_repo/images_repo.dart';
import 'package:curely/core/repos/images_repo/images_repo_impl.dart';
import 'package:curely/core/repos/user_data_repo/user_data_repo.dart';
import 'package:curely/core/repos/user_data_repo/user_data_repo_impl.dart';
import 'package:curely/core/services/database_service.dart';
import 'package:curely/core/services/file_downloader.dart';
import 'package:curely/core/services/firebase_auth_services.dart';
import 'package:curely/core/services/firestore_services.dart';
import 'package:curely/core/services/ai_chat_service.dart';
import 'package:curely/core/services/location_service.dart';
import 'package:curely/core/services/network_manager.dart';
import 'package:curely/core/services/local_notifications_service.dart';
import 'package:curely/core/services/storage_services.dart';
import 'package:curely/core/services/supabase_storage.dart';
import 'package:curely/core/services/url_service.dart';
import 'package:curely/features/auth/data/repos_impl/auth_repo_impl.dart';
import 'package:curely/features/auth/domain/repos/auth_repo.dart';
import 'package:curely/features/home/data/repos_impl/home_repo_impl.dart';
import 'package:curely/features/profile/data/repos_impl/dependents_repo_impl.dart';
import 'package:curely/features/profile/data/repos_impl/notes_repo_impl.dart';
import 'package:curely/features/profile/data/repos_impl/profile_repo_impl.dart';
import 'package:curely/features/records/data/repos_impl/analysis_repo_impl.dart';
import 'package:curely/features/records/data/repos_impl/medicine_notification_repo_impl.dart';
import 'package:curely/features/records/data/repos_impl/medicine_repo_impl.dart';
import 'package:curely/features/records/data/repos_impl/prescription_notification_repo_impl.dart';
import 'package:curely/features/records/data/repos_impl/prescription_repo_impl.dart';
import 'package:curely/features/records/data/repos_impl/rays_repo_impl.dart';
import 'package:curely/features/records/domain/repos/analysis_repo.dart';
import 'package:curely/features/records/domain/repos/medicine_notification_repo.dart';
import 'package:curely/features/records/domain/repos/medicine_repo.dart';
import 'package:curely/features/records/domain/repos/prescription_notification_repo.dart';
import 'package:curely/features/records/domain/repos/prescription_repo.dart';
import 'package:curely/features/records/domain/repos/rays_repo.dart';
import 'package:curely/features/home/domain/repos/home_repo.dart';
import 'package:curely/features/profile/domain/repos/dependents_repo.dart';
import 'package:curely/features/profile/domain/repos/notes_repo.dart';
import 'package:curely/features/profile/domain/repos/profile_repo.dart';
import 'package:curely/features/welcome/presentation/cubits/language_cubit.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

void setupGetIt() {
  getIt.registerFactory<LanguageCubit>(() => LanguageCubit());
  getIt.registerFactory<ThemeCubit>(() => ThemeCubit());
  getIt.registerLazySingleton<ActiveDependentCubit>(
    () => ActiveDependentCubit(userDataRepo: getIt<UserDataRepo>()),
  );
  getIt.registerLazySingleton<FirebaseAuthServices>(
    () => FirebaseAuthServices(),
  );
  getIt.registerLazySingleton<DatabaseService>(() => FirestoreServices());
  getIt.registerLazySingleton<UrlService>(() => UrlService());
  getIt.registerLazySingleton<LocalNotificationsService>(
    () => LocalNotificationsService(),
  );
  getIt.registerLazySingleton<StorageServices>(() => SupabaseStorage());
  getIt.registerLazySingleton<FileDownloader>(() => FileDownloader());
  getIt.registerLazySingleton<NetworkManager>(() => NetworkManager());
  getIt.registerLazySingleton<LocationService>(() => LocationService());
  getIt.registerLazySingleton<AiChatService>(() => AiChatService());
  getIt.registerLazySingleton<UserDataRepo>(
    () => UserDataRepoImpl(databaseService: getIt<DatabaseService>()),
  );
  getIt.registerLazySingleton<AuthRepo>(
    () => AuthRepoImpl(
      firebaseAuthServices: getIt<FirebaseAuthServices>(),
      userDataRepo: getIt<UserDataRepo>(),
      networkManager: getIt<NetworkManager>(),
      urlService: getIt<UrlService>(),
    ),
  );
  getIt.registerLazySingleton<ProfileRepo>(
    () => ProfileRepoImpl(
      userDataRepo: getIt<UserDataRepo>(),
      networkManager: getIt<NetworkManager>(),
    ),
  );
  getIt.registerLazySingleton<DependentsRepo>(
    () => DependentsRepoImpl(
      databaseService: getIt<DatabaseService>(),
      networkManager: getIt<NetworkManager>(),
      userDataRepo: getIt<UserDataRepo>(),
    ),
  );
  getIt.registerLazySingleton<ImagesRepo>(
    () => ImagesRepoImpl(
      storageServices: getIt<StorageServices>(),
      fileDownloader: getIt<FileDownloader>(),
      networkManager: getIt<NetworkManager>(),
    ),
  );
  getIt.registerLazySingleton<MedicineNotificationRepo>(
    () => MedicineNotificationRepoImpl(
      notificationService: getIt<LocalNotificationsService>(),
    ),
  );
  getIt.registerLazySingleton<MedicineRepo>(
    () => MedicineRepoImpl(
      databaseService: getIt<DatabaseService>(),
      networkManager: getIt<NetworkManager>(),
      userDataRepo: getIt<UserDataRepo>(),
    ),
  );
  getIt.registerLazySingleton<PrescriptionNotificationRepo>(
    () => PrescriptionNotificationRepoImpl(
      notificationService: getIt<LocalNotificationsService>(),
    ),
  );
  getIt.registerLazySingleton<PrescriptionRepo>(
    () => PrescriptionRepoImpl(
      databaseService: getIt<DatabaseService>(),
      networkManager: getIt<NetworkManager>(),
      userDataRepo: getIt<UserDataRepo>(),
    ),
  );
  getIt.registerLazySingleton<RaysRepo>(
    () => RaysRepoImpl(
      databaseService: getIt<DatabaseService>(),
      networkManager: getIt<NetworkManager>(),
      userDataRepo: getIt<UserDataRepo>(),
    ),
  );
  getIt.registerLazySingleton<AnalysisRepo>(
    () => AnalysisRepoImpl(
      databaseService: getIt<DatabaseService>(),
      networkManager: getIt<NetworkManager>(),
      userDataRepo: getIt<UserDataRepo>(),
    ),
  );
  getIt.registerLazySingleton<NotesRepo>(
    () => NotesRepoImpl(
      databaseService: getIt<DatabaseService>(),
      networkManager: getIt<NetworkManager>(),
      userDataRepo: getIt<UserDataRepo>(),
    ),
  );
  getIt.registerLazySingleton<HomeRepo>(
    () => HomeRepoImpl(
      urlService: getIt<UrlService>(),
      locationService: getIt<LocationService>(),
      geminiChatService: getIt<AiChatService>(),
      networkManager: getIt<NetworkManager>(),
    ),
  );
}
