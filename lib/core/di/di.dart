import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../../features/auth/data/auth_api.dart';
import '../../features/auth/data/google_auth_service.dart';
import '../../features/auth/store/auth_store.dart';
import '../../features/calendar/data/calendar_api.dart';
import '../../features/calendar/store/calendar_store.dart';
import '../../features/chat/data/chat_api.dart';
import '../../features/chat/store/chat_store.dart';
import '../../features/memories/data/memory_api.dart';
import '../../features/memories/store/memory_store.dart';
import '../../features/onboarding/store/onboarding_store.dart';
import '../../features/outlook/data/microsoft_auth_service.dart';
import '../../features/outlook/store/outlook_store.dart';
import '../../features/place/data/place_api.dart';
import '../../features/place/data/place_lookup.dart';
import '../../features/place/store/place_store.dart';
import '../../features/reminders/data/reminder_api.dart';
import '../../features/reminders/data/reminder_scheduler.dart';
import '../network/api_client.dart';
import '../network/secure_storage_service.dart';
import '../voice/voice_input.dart';

final getIt = GetIt.instance;

/// MUST be called before runApp().
Future<void> initDI({
  http.Client? httpClient,
  GoogleAuthService? google,
  MicrosoftAuthService? microsoft,
  VoiceInput? voice,
  PlaceLookup? placeLookup,
  ReminderScheduler? reminders,
}) async {
  // Core
  getIt.registerSingleton<SecureStorageService>(SecureStorageService());
  getIt.registerSingleton<ApiClient>(
    ApiClient(storage: getIt<SecureStorageService>(), client: httpClient),
  );

  // APIs
  getIt.registerSingleton<AuthApi>(AuthApi(getIt<ApiClient>()));
  getIt.registerSingleton<ChatApi>(ChatApi(getIt<ApiClient>()));
  getIt.registerSingleton<MemoryApi>(MemoryApi(getIt<ApiClient>()));
  getIt.registerSingleton<CalendarApi>(CalendarApi(getIt<ApiClient>()));
  getIt.registerSingleton<GoogleAuthService>(google ?? GoogleAuthService());
  getIt.registerSingleton<MicrosoftAuthService>(
    microsoft ?? MicrosoftAuthService(),
  );
  getIt.registerSingleton<PlaceApi>(PlaceApi(getIt<ApiClient>()));
  getIt.registerSingleton<ReminderApi>(ReminderApi(getIt<ApiClient>()));

  // On-device
  getIt.registerSingleton<VoiceInput>(voice ?? DeviceVoiceInput());
  getIt.registerSingleton<ReminderScheduler>(
    reminders ?? DeviceReminderScheduler(),
  );

  // Stores
  getIt.registerSingleton<AuthStore>(
    AuthStore(
      api: getIt<AuthApi>(),
      client: getIt<ApiClient>(),
      google: getIt<GoogleAuthService>(),
      storage: getIt<SecureStorageService>(),
    ),
  );
  getIt.registerSingleton<OnboardingStore>(
    OnboardingStore(
      memoryApi: getIt<MemoryApi>(),
      storage: getIt<SecureStorageService>(),
    ),
  );
  getIt.registerSingleton<MemoryStore>(MemoryStore(getIt<MemoryApi>()));
  getIt.registerSingleton<CalendarStore>(
    CalendarStore(
      google: getIt<GoogleAuthService>(),
      storage: getIt<SecureStorageService>(),
    ),
  );
  getIt.registerSingleton<OutlookStore>(
    OutlookStore(
      microsoft: getIt<MicrosoftAuthService>(),
      storage: getIt<SecureStorageService>(),
    ),
  );
  getIt.registerSingleton<PlaceStore>(
    PlaceStore(
      api: getIt<PlaceApi>(),
      lookup: placeLookup ?? DevicePlaceLookup(),
    ),
  );
  getIt.registerSingleton<ChatStore>(
    ChatStore(
      api: getIt<ChatApi>(),
      memoryApi: getIt<MemoryApi>(),
      onboarding: getIt<OnboardingStore>(),
      calendar: getIt<CalendarStore>(),
      calendarApi: getIt<CalendarApi>(),
      reminderApi: getIt<ReminderApi>(),
      reminders: getIt<ReminderScheduler>(),
      outlook: getIt<OutlookStore>(),
    ),
  );
}

/// Clears per-user state on sign-out.
void resetUserStores() {
  getIt<ChatStore>().reset();
  getIt<CalendarStore>().reset();
  getIt<OutlookStore>().reset();
  getIt<PlaceStore>().reset();
  getIt<MemoryStore>().reset();
  getIt<OnboardingStore>().reset();
}
