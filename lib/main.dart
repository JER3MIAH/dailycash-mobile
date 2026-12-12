import 'package:dailycash/src/app.dart';
import 'package:dailycash/src/core/network/network_providers.dart';
import 'package:dailycash/src/core/providers/auth_provider.dart';
import 'package:dailycash/src/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox<dynamic>('prefs');
  await Hive.openBox<dynamic>('cache');

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  const secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  final localDatasource = AuthLocalDatasource(secureStorage: secureStorage);

  runApp(
    ProviderScope(
      overrides: [
        tokenStorageProvider.overrideWithValue(localDatasource),
        authLocalDatasourceProvider.overrideWithValue(localDatasource),
      ],
      child: const DailyCashApp(),
    ),
  );
}
