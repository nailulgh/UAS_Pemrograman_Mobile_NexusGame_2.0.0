import 'package:material_ui/material_ui.dart';

import '../viewmodel/catalog_viewmodel.dart';
import '../viewmodel/comparison_viewmodel.dart';
import '../viewmodel/library_viewmodel.dart';
import 'compare.dart';
import 'explore.dart';
import 'home.dart';
import 'library.dart';

enum MainTab { home, explore, library, compare }

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.catalog,
    required this.library,
    required this.history,
    required this.compare,
    required this.tab,
    required this.onOpenCompare,
  });

  final CatalogViewModel catalog;
  final LibraryViewModel library;
  final LibraryViewModel history;
  final ComparisonViewModel compare;
  final ValueNotifier<MainTab> tab;
  final VoidCallback onOpenCompare;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  void _select(MainTab tab) {
    FocusManager.instance.primaryFocus?.unfocus();
    widget.tab.value = tab;
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<MainTab>(
    valueListenable: widget.tab,
    builder: (context, tab, _) => PopScope(
      canPop: tab == MainTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && tab != MainTab.home) _select(MainTab.home);
      },
      child: Scaffold(
        body: IndexedStack(
          index: MainTab.values.indexOf(tab),
          children: [
            Home(
              catalog: widget.catalog,
              library: widget.library,
              compare: widget.compare,
              onExplore: () => _select(MainTab.explore),
              onOpenCompare: widget.onOpenCompare,
            ),
            ExplorePage(
              catalog: widget.catalog,
              library: widget.library,
              compare: widget.compare,
              onOpenCompare: widget.onOpenCompare,
            ),
            LibraryPage(
              library: widget.library,
              history: widget.history,
              compare: widget.compare,
              onBrowse: () => _select(MainTab.explore),
              onOpenCompare: widget.onOpenCompare,
            ),
            ComparePage(compare: widget.compare),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: MainTab.values.indexOf(tab),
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
            NavigationDestination(
              icon: Icon(Icons.compare_arrows_outlined),
              selectedIcon: Icon(Icons.compare_arrows),
              label: 'Compare',
            ),
          ],
        ),
      ),
    ),
  );
}
