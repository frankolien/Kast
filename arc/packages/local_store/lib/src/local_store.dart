import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

abstract final class LocalStore {
  static Future<void> init() async {
    await Hive.initFlutter('kast');
    final dir = await getApplicationSupportDirectory();
    HydratedBloc.storage = await HydratedStorage.build(
      storageDirectory: kIsWeb ? HydratedStorageDirectory.web : HydratedStorageDirectory('${dir.path}/hydrated'),
    );
  }

  static Future<Box<String>> openBox(String name) => Hive.openBox<String>(name);

  static Future<void> clear() async {
    await HydratedBloc.storage.clear();
    await Hive.deleteFromDisk();
  }
}
