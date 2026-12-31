import '../../core/di/service_locator.dart';
import '../router/app_routes.dart';
import '../../core/widgets/app_drawer.dart';
import '../../features/home/presentation/view/widgets/home_drawer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/network/api_consumer.dart';
import '../../core/network/network_info.dart';
import '../../core/notifications/local_notifications.dart';
import '../../core/notifications/notification_badge.dart';
import '../../core/notifications/push_notifications.dart';
import '../../features/notifications/data/repositories/api_device_token_repository.dart';
import '../../features/notifications/data/repositories/api_notifications_repository.dart';
import '../../features/notifications/domain/repositories/device_token_repository.dart';
import '../../features/notifications/domain/repositories/notifications_repository.dart';
import '../../features/notifications/presentation/cubit/notification_badge_controller.dart';
import '../../features/notifications/presentation/cubit/workspace_badges.dart';
import '../../core/storage/app_preferences.dart';
import '../../core/storage/secure_app_preferences.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/api_auth_repository.dart';
import '../../features/auth/data/repositories/password_recovery_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/data/repositories/plugin_google_sign_in_client.dart';
import '../../features/auth/domain/repositories/google_sign_in_client.dart';
import '../../features/auth/presentation/cubit/auth_session_cubit.dart';
import '../../features/offers/data/repositories/api_offers_repository.dart';
import '../../features/access_control/data/repositories/api_access_control_repository.dart';
import '../../features/access_control/domain/repositories/access_control_repository.dart';
import '../../features/help_requests/data/repositories/api_help_requests_repository.dart';
import '../../features/help_requests/domain/repositories/help_requests_repository.dart';
import '../../features/hiring/data/repositories/api_hiring_repository.dart';
import '../../features/hiring/domain/repositories/hiring_repository.dart';
import '../../features/offers/domain/repositories/offers_repository.dart';
import '../../features/talent_profile/data/repositories/api_talent_evaluation_repository.dart';
import '../../features/talent_profile/data/repositories/api_talent_profile_repository.dart';
import '../../features/talent_profile/domain/repositories/talent_evaluation_repository.dart';
import '../../features/talent_profile/domain/repositories/talent_profile_repository.dart';
import '../../features/settings/data/repositories/api_account_repository.dart';
import '../../features/settings/domain/repositories/account_repository.dart';
import '../../features/profile_setup/data/repositories/api_profile_edit_repository.dart';
import '../../features/profile_setup/domain/repositories/profile_edit_repository.dart';
import '../../features/profile_setup/domain/repositories/professional_fields_repository.dart';
import '../../features/profile_setup/data/repositories/api_professional_fields_repository.dart';
import '../../features/profile_setup/domain/repositories/onboarding_steps_repository.dart';
import '../../features/profile_setup/data/repositories/api_onboarding_steps_repository.dart';
import '../../features/profile_setup/domain/repositories/profile_lookups_repository.dart';
import '../../features/profile_setup/data/repositories/api_profile_lookups_repository.dart';
import '../../features/profile_setup/domain/repositories/onboarding_progress_repository.dart';
import '../../features/profile_setup/data/repositories/api_onboarding_progress_repository.dart';

import '../../features/home/data/repositories/api_application_repository.dart';
import '../../features/application_quiz/data/repositories/api_quiz_repository.dart';
import '../../features/application_quiz/domain/repositories/quiz_repository.dart';
import '../../features/home/domain/repositories/application_repository.dart';
import '../../features/talent_marketplace/data/repositories/api_marketplace_repository.dart';
import '../../features/talent_marketplace/domain/repositories/marketplace_repository.dart';
import '../../features/workspaces/data/repositories/api_workspaces_repository.dart';
import '../../features/workspaces/domain/repositories/workspaces_repository.dart';

export '../../core/di/service_locator.dart';

/// Composition root: registers every dependency and wires the
/// cross-feature slots (side drawer, router).
Future<void> initServiceLocator({AppPreferences? preferencesOverride}) async {
  final preferences = await SharedPreferences.getInstance();
  AppRouter.configure(buildAppRouter);
  // Features build the side drawer through this slot (no cross imports).
  AppDrawer.register(
    (current, preview) => HomeDrawer(current: current, preview: preview),
  );
  sl.registerLazySingleton<SharedPreferences>(() => preferences);
  sl.registerSingleton<AppPreferences>(
    preferencesOverride ?? await SecureAppPreferences.create(preferences),
  );
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());
  sl.registerLazySingleton<ApiConsumer>(() => DioConsumer());
  sl.registerLazySingleton<PushNotifications>(
    () => FirebasePushNotifications(),
  );
  sl.registerLazySingleton<LocalNotifications>(
    () => PluginLocalNotifications(),
  );
  sl.registerLazySingleton<ProfessionalFieldsRepository>(
    () => ApiProfessionalFieldsRepository(sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<OnboardingProgressRepository>(
    () => ApiOnboardingProgressRepository(sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<OnboardingStepsRepository>(
    () => ApiOnboardingStepsRepository(sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<ProfileLookupsRepository>(
    () => ApiProfileLookupsRepository(sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => ApiAuthRepository(sl<AuthRemoteDataSource>(), sl<AppPreferences>()),
  );
  sl.registerLazySingleton<PasswordRecoveryRepository>(
    () => PasswordRecoveryRepository(
      sl<AuthRemoteDataSource>(),
      sl<AppPreferences>(),
    ),
  );
  sl.registerLazySingleton<GoogleSignInClient>(
    () => PluginGoogleSignInClient(),
  );
  sl.registerLazySingleton<ApplicationRepository>(
    () => ApiApplicationRepository(sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<QuizRepository>(
    () => ApiQuizRepository(sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<ProfileEditRepository>(
    () => ApiProfileEditRepository(sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<OffersRepository>(
    () => ApiOffersRepository(sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<NotificationsRepository>(
    () => ApiNotificationsRepository(sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<DeviceTokenRepository>(
    () => ApiDeviceTokenRepository(
      sl<ApiConsumer>(),
      role: () => sl<AppPreferences>().getAccountRole(),
    ),
  );
  sl.registerLazySingleton<NotificationBadge>(
    () => NotificationBadgeController(
      sl<NotificationsRepository>(),
      // The talent's bell; a client's belongs to one workspace (below).
      isSignedIn: () =>
          sl<AppPreferences>().isLoggedIn &&
          sl<AppPreferences>().getAccountRole() != 'client',
    ),
    dispose: (badge) => (badge as NotificationBadgeController).dispose(),
  );
  sl.registerLazySingleton<WorkspaceNotificationBadges>(
    () => WorkspaceBadges(
      (workspace) =>
          ApiNotificationsRepository.client(sl<ApiConsumer>(), workspace),
      isSignedIn: () =>
          sl<AppPreferences>().isLoggedIn &&
          sl<AppPreferences>().getAccountRole() == 'client',
    ),
    dispose: (badges) => (badges as WorkspaceBadges).dispose(),
  );
  sl.registerLazySingleton<AccountRepository>(
    () => ApiAccountRepository(sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<TalentProfileRepository>(
    () => ApiTalentProfileRepository(sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<TalentEvaluationRepository>(
    () => ApiTalentEvaluationRepository(sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<MarketplaceRepository>(
    () => ApiMarketplaceRepository(sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<AccessControlRepository>(
    () => ApiAccessControlRepository(sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<HelpRequestsRepository>(
    () => ApiHelpRequestsRepository(sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<HiringRepository>(
    () => ApiHiringRepository(sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<WorkspacesRepository>(
    () => ApiWorkspacesRepository(sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<AuthSessionCubit>(
    () => AuthSessionCubit(sl<AuthRepository>(), sl<AppPreferences>()),
    dispose: (cubit) => cubit.close(),
  );
}
