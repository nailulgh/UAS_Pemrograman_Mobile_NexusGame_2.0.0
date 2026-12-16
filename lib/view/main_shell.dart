import 'package:material_ui/material_ui.dart';

import '../viewmodel/catalog_viewmodel.dart';
import '../viewmodel/library_viewmodel.dart';
import 'home.dart';
import 'explore.dart';
import 'library.dart';

enum MainTab { home, explore, library }

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.catalog,
    required this.library,
    required this.history,
  });

  final CatalogViewModel catalog;
  final LibraryViewModel library;
  final LibraryViewModel history;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  MainTab _tab = MainTab.home;

  void _select(MainTab tab) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _tab == MainTab.home,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && _tab != MainTab.home) _select(MainTab.home);
    },
    child: Scaffold(
      body: IndexedStack(
        index: MainTab.values.indexOf(_tab),
        children: [
          Home(
            catalog: widget.catalog,
            library: widget.library,
            onExplore: () => _select(MainTab.explore),
          ),
          ExplorePage(catalog: widget.catalog, library: widget.library),
          LibraryPage(
            library: widget.library,
            history: widget.history,
            onBrowse: () => _select(MainTab.explore),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: MainTab.values.indexOf(_tab),
        onDestinationSelected: (index) => _select(MainTab.values[index]),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmarks_outlined),
            selectedIcon: Icon(Icons.bookmarks),
            label: 'Library',
          ),
        ],
      ),
    ),
  );
}
