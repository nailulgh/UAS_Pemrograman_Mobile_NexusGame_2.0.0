import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'core/app_theme.dart';
import 'view/detail.dart';
import 'view/main_shell.dart';
import 'service/snapshot_store.dart';
import 'viewmodel/library_viewmodel.dart';
import 'viewmodel/catalog_viewmodel.dart';
import 'viewmodel/fetchgame.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: bgPrimary,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.api, this.store});

  final GameApiService? api;
  final SnapshotStore? store;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final _api = widget.api ?? GameApiService();
  late final CatalogViewModel _catalog;
  late final LibraryViewModel _library;

  @override
  void initState() {
    super.initState();
    _catalog = CatalogViewModel(_api)..load();
    _library = LibraryViewModel(widget.store ?? PreferencesSnapshotStore())
      ..restore();
  }

  @override
  void dispose() {
    _catalog.dispose();
    _library.dispose();
    if (widget.api == null) _api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'NexusGame Store',
    theme: appTheme,
    locale: const Locale('id'),
    supportedLocales: const [Locale('id')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,

    routes: {
      '/': (context) => MainShell(catalog: _catalog, library: _library),
      '/detail': (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        return Detail(
          gameTerpilih: args is int ? args : null,
          api: _api,
          library: _library,
        );
      },
    },
  );
}
