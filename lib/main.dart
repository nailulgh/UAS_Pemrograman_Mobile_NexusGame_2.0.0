import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'core/app_theme.dart';
import 'view/detail.dart';
import 'view/home.dart';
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
  const MyApp({super.key, this.api});

  final GameApiService? api;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final _api = widget.api ?? GameApiService();
  late final CatalogViewModel _catalog;

  @override
  void initState() {
    super.initState();
    _catalog = CatalogViewModel(_api)..load();
  }

  @override
  void dispose() {
    _catalog.dispose();
    if (widget.api == null) _api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'NexusGame Store',
    theme: appTheme,
    routes: {
      '/': (context) => Scaffold(body: Home(catalog: _catalog)),
      '/detail': (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        return Detail(gameTerpilih: args is int ? args : null, api: _api);
      },
    },
  );
}
