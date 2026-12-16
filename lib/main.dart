import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'core/app_theme.dart';
import 'view/detail.dart';
import 'view/game_picker.dart';
import 'view/main_shell.dart';
import 'service/snapshot_store.dart';
import 'service/url_opener.dart';
import 'viewmodel/comparison_viewmodel.dart';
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
  const MyApp({super.key, this.api, this.store, this.urlOpener});

  final GameApiService? api;
  final SnapshotStore? store;
  final UrlOpener? urlOpener;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _tab = ValueNotifier<MainTab>(MainTab.home);
  late final _api = widget.api ?? GameApiService();
  late final CatalogViewModel _catalog;
  late final LibraryViewModel _library;
  late final LibraryViewModel _history;
  late final ComparisonViewModel _compare;

  @override
  void initState() {
    super.initState();
    _catalog = CatalogViewModel(_api)..load();
    final store = widget.store ?? PreferencesSnapshotStore();
    _library = LibraryViewModel(store)..restore();
    _history = LibraryViewModel(store, kind: CollectionKind.history)..restore();
    _compare = ComparisonViewModel(_api);
  }

  @override
  void dispose() {
    _tab.dispose();
    _catalog.dispose();
    _library.dispose();
    _history.dispose();
    _compare.dispose();
    if (widget.api == null) _api.close();
    super.dispose();
  }

  void _openCompare() {
    _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    _tab.value = MainTab.compare;
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: _navigatorKey,
    debugShowCheckedModeBanner: false,
    title: 'NexusGame Store',
    theme: appTheme,
    locale: const Locale('id'),
    supportedLocales: const [Locale('id')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,

    routes: {
      '/': (context) => MainShell(
        catalog: _catalog,
        library: _library,
        history: _history,
        compare: _compare,
        tab: _tab,
        onOpenCompare: _openCompare,
      ),
      '/detail': (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        return Detail(
          gameTerpilih: args is int ? args : null,
          api: _api,
          library: _library,
          history: _history,
          catalog: _catalog,
          compare: _compare,
          onOpenCompare: _openCompare,
          urlOpener: widget.urlOpener ?? openGameWebsite,
        );
      },
      '/compare/select': (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        final pickerArgs = args is GamePickerArgs
            ? args
            : const GamePickerArgs(slotLabel: 'Game');
        return GamePickerPage(
          catalog: _catalog,
          slotLabel: pickerArgs.slotLabel,
          excludedId: pickerArgs.excludedId,
        );
      },
    },
  );
}
