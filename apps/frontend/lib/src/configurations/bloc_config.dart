import 'package:chopper/chopper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/single_child_widget.dart';
import 'package:trendo/src/bloc/ai_stylist/ai_stylist_cubit.dart';
import 'package:trendo/src/bloc/auth/auth_cubit.dart';
import 'package:trendo/src/bloc/inspiration/inspiration_cubit.dart';
import 'package:trendo/src/bloc/preferences/preferences_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/shopping/shopping_cubit.dart';
import 'package:trendo/src/bloc/subscriptions/subscriptions_cubit.dart';
import 'package:trendo/src/bloc/app/app_cubit.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_cubit.dart';
import 'package:trendo/src/configurations/chopper_config.dart';
import 'package:trendo/src/domain/api_clients/ai_stylist_api_client.dart';
import 'package:trendo/src/domain/api_clients/auth_api_client.dart';
import 'package:trendo/src/domain/api_clients/inspiration_api_client.dart';
import 'package:trendo/src/domain/api_clients/non_auth_ai_stylist_api_client.dart';
import 'package:trendo/src/domain/api_clients/profile_api_client.dart';
import 'package:trendo/src/domain/api_clients/profile_preferences_api_client.dart';
import 'package:trendo/src/domain/api_clients/shopping_api_client.dart';
import 'package:trendo/src/domain/api_clients/subscriptions_api_client.dart';
import 'package:trendo/src/domain/api_clients/wardrobe_api_client.dart';
import 'package:trendo/src/domain/interceptors/refresh_token_authenticator.dart';
import 'package:trendo/src/domain/interceptors/api_interceptor.dart';
import 'package:trendo/src/domain/repositories/ai_stylist_repository.dart';
import 'package:trendo/src/domain/repositories/auth_repository.dart';
import 'package:trendo/src/domain/repositories/inspiration_repository.dart';
import 'package:trendo/src/domain/repositories/profile_preferences_repository.dart';
import 'package:trendo/src/domain/repositories/profile_repository.dart';
import 'package:trendo/src/domain/repositories/shopping_repository.dart';
import 'package:trendo/src/domain/repositories/wardrobe_repository.dart';
import 'package:trendo/src/domain/services/admob_service.dart';
import 'package:trendo/src/domain/services/camera_service.dart';
import 'package:trendo/src/domain/services/geolocation_service.dart';
import 'package:trendo/src/domain/services/in_app_purchase_service.dart';
import 'package:trendo/src/domain/services/network_service.dart';
import 'package:trendo/src/domain/services/storage_service.dart';

/// Init services
final AppStorageService _appStorageService = AppStorageService();
final CameraService _cameraService = CameraService();
final GeolocationService _geolocationService = GeolocationService();
final InAppPurchaseService _inAppPurchaseService = InAppPurchaseService();
final NetworkService _networkService = NetworkService();
final AdMobService _adMobService = AdMobService();

/// Init API client for unauthorized requests
final ChopperClient _chopperClient = initChopperClient(authorised: false);

/// Init auth repository
final AuthRepository _authRepository = AuthRepository(
  authApiClient: _chopperClient.getService<AuthApiClient>(),
  appStorageService: _appStorageService,
);

/// Init auth cubit
final AuthCubit _authCubit = AuthCubit(authRepository: _authRepository);

/// Init interceptors
final ApiInterceptor _requestInterceptor = ApiInterceptor(_authRepository, _authCubit);
final RefreshTokenAuthenticator _refreshTokenAuthenticator = RefreshTokenAuthenticator(_authRepository);

/// Init API client for authorized requests
final ChopperClient _chopperClientWithAuth = initChopperClient(interceptors: [_requestInterceptor], authenticator: _refreshTokenAuthenticator);

/// Init main repositories
final ProfileRepository _profileRepository = ProfileRepository(
  profileApiClient: _chopperClientWithAuth.getService<ProfileApiClient>(),
  appStorageService: _appStorageService,
  geolocationService: _geolocationService,
  cameraService: _cameraService,
);
final ProfilePreferencesRepository _profilePreferencesRepository = ProfilePreferencesRepository(
  profilePreferencesApiClient: _chopperClientWithAuth.getService<ProfilePreferencesApiClient>(),
  appStorageService: _appStorageService,
);
final WardrobeRepository _wardrobeRepository = WardrobeRepository(
  wardrobeApiClient: _chopperClientWithAuth.getService<WardrobeApiClient>(),
  cameraService: _cameraService,
  appStorageService: _appStorageService,
);

final AiStylistRepository _aiStylistRepository = AiStylistRepository(
  cameraService: _cameraService,
  aiStylistApiClient: _chopperClientWithAuth.getService<AiStylistApiClient>(),
  appStorageService: _appStorageService,
  nonAuthAiStylistApiClient: _chopperClient.getService<NonAuthAiStylistApiClient>(),
);
final InspirationRepository _inspirationRepository = InspirationRepository(
  inspirationApiClient: _chopperClientWithAuth.getService<InspirationApiClient>(),
  appStorageService: _appStorageService,
);

final ShoppingRepository _shoppingRepository = ShoppingRepository(
  shoppingApiClient: _chopperClientWithAuth.getService<ShoppingApiClient>(),
  storageService: _appStorageService,
);

List<SingleChildWidget> getRepositories() => [
      RepositoryProvider.value(value: _authRepository),
      RepositoryProvider.value(value: _profileRepository),
      RepositoryProvider.value(value: _profilePreferencesRepository),
      RepositoryProvider.value(value: _wardrobeRepository),
      RepositoryProvider.value(value: _aiStylistRepository),
      RepositoryProvider.value(value: _shoppingRepository),
      RepositoryProvider.value(value: _inspirationRepository),
    ];

/// Init main cubits
final WardrobeCubit _wardrobeCubit = WardrobeCubit(wardrobeRepository: _wardrobeRepository);
final PreferencesCubit _preferencesCubit = PreferencesCubit(profilePreferencesRepository: _profilePreferencesRepository);
final ProfileCubit _profileCubit = ProfileCubit(profileRepository: _profileRepository);
final AiStylistCubit _aiStylistCubit = AiStylistCubit(aiStylistRepository: _aiStylistRepository);
final ShoppingCubit _shoppingCubit = ShoppingCubit(shoppingRepository: _shoppingRepository, wardrobeRepository: _wardrobeRepository, preferencesRepository: _profilePreferencesRepository);
final InspirationCubit _inspirationCubit = InspirationCubit(inspirationRepository: _inspirationRepository);
final SubscriptionsCubit _subscriptionCubit = SubscriptionsCubit(inAppPurchaseService: _inAppPurchaseService, subscriptionsApiClient: _chopperClientWithAuth.getService<SubscriptionsApiClient>());
final AppCubit _themeCubit = AppCubit(appStorageService: _appStorageService, networkService: _networkService, admobService: _adMobService);

List<SingleChildWidget> getCubits() => [
      BlocProvider.value(value: _authCubit),
      BlocProvider.value(value: _wardrobeCubit),
      BlocProvider.value(value: _preferencesCubit),
      BlocProvider.value(value: _profileCubit),
      BlocProvider.value(value: _aiStylistCubit),
      BlocProvider.value(value: _inspirationCubit),
      BlocProvider.value(value: _shoppingCubit),
      BlocProvider.value(value: _subscriptionCubit),
      BlocProvider.value(value: _themeCubit),
    ];
