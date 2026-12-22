import 'package:dio/dio.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_cards/feature_cards.dart';
import 'package:feature_home/feature_home.dart';
import 'package:feature_onboarding/feature_onboarding.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:kast_api_client/kast_api_client.dart';
import 'package:kast_consumer/env.dart';
import 'package:kast_local_store/kast_local_store.dart';

Future<void> configureDependencies(GetIt sl) async {
  final secure = SecureStore();
  sl.registerSingleton<SecureStore>(secure);

  registerAuthFeature(sl);

  sl.registerSingleton<Dio>(
    createKastDio(
      baseUrl: Env.apiUrl,
      tokens: sl<SessionTokens>(),
      clientInfo: ClientInfo(
        deviceId: await secure.deviceId(),
        appVersion: Env.appVersion,
        platform: defaultTargetPlatform.name,
      ),
    ),
  );

  registerOnboardingFeature(sl);
  registerHomeFeature(sl, cache: JsonBox(await LocalStore.openBox(homeCacheBox)));
  registerCardsFeature(sl, cache: JsonBox(await LocalStore.openBox(cardsCacheBox)));
}
