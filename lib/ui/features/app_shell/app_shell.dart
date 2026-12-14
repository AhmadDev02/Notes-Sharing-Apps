import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/data/repositories/note_repository.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/custom_bottom_navigation.dart';
import 'package:noteapps_ahmaddev02/ui/features/favorites/views/favorites_screen.dart';
import 'package:noteapps_ahmaddev02/ui/features/home/view_models/home_view_model.dart';
import 'package:noteapps_ahmaddev02/ui/features/home/views/home_screen.dart';
import 'package:noteapps_ahmaddev02/ui/features/settings/view_models/settings_view_model.dart';
import 'package:noteapps_ahmaddev02/ui/features/settings/views/settings_screen.dart';

/// Top-level app shell hosting Home, Favorites, and Settings destinations
/// with smooth horizontal PageView swipe transitions and a draggable glass nav pill.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.homeViewModel,
    required this.noteRepository,
    required this.settingsViewModel,
  });

  final HomeViewModel homeViewModel;
  final NoteRepository noteRepository;
  final SettingsViewModel settingsViewModel;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late final PageController _pageController;
  int _currentIndex = 0;

  static const List<NavDestinationItem> _destinations = <NavDestinationItem>[
    NavDestinationItem(
      label: 'Home',
      icon: Symbols.home_rounded,
      activeIcon: Symbols.home_rounded,
    ),
    NavDestinationItem(
      label: 'Favorites',
      icon: Symbols.favorite_rounded,
      activeIcon: Symbols.favorite_rounded,
    ),
    NavDestinationItem(
      label: 'Settings',
      icon: Symbols.settings_rounded,
      activeIcon: Symbols.settings_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _animateToTab(int index) {
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_currentIndex != index) {
      setState(() => _currentIndex = index);
    }
    if (!_pageController.hasClients) return;
    if (disableAnimations) {
      _pageController.jumpToPage(index);
    } else {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _handleNavDragFraction(double pageFraction) {
    if (!_pageController.hasClients ||
        !_pageController.position.haveDimensions) {
      return;
    }
    final viewportWidth = _pageController.position.viewportDimension;
    final targetPixels = pageFraction * viewportWidth;
    _pageController.position.jumpTo(
      targetPixels.clamp(
        _pageController.position.minScrollExtent,
        _pageController.position.maxScrollExtent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          if (_currentIndex != index) {
            setState(() => _currentIndex = index);
          }
        },
        children: <Widget>[
          HomeScreen(
            homeViewModel: widget.homeViewModel,
            noteRepository: widget.noteRepository,
            settingsViewModel: widget.settingsViewModel,
            onOpenSettings: () => _animateToTab(2),
          ),
          FavoritesScreen(
            homeViewModel: widget.homeViewModel,
            noteRepository: widget.noteRepository,
            settingsViewModel: widget.settingsViewModel,
            onBrowseAll: () => _animateToTab(0),
          ),
          SettingsScreen(
            settingsViewModel: widget.settingsViewModel,
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavigation(
        currentIndex: _currentIndex,
        pageController: _pageController,
        onTap: _animateToTab,
        onDragFractionChanged: _handleNavDragFraction,
        onDragEnd: _animateToTab,
        items: _destinations,
      ),
    );
  }
}
