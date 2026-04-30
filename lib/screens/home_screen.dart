import 'package:flutter/material.dart';
import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:nav_bars/l10n/app_localizations.dart';
import 'package:nav_bars/main.dart';

import 'package:nav_bars/screens/pages/main_screen.dart';
import 'package:nav_bars/screens/pages/profile_screen.dart';
import 'package:nav_bars/screens/pages/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int currentPageIndex = 1;
  late final PageController _pageController;
  late final TabController _tabController;
  late final ValueNotifier<int> _addPostTrigger;
  late final ValueNotifier<int> _refreshTrigger;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: currentPageIndex);
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: currentPageIndex,
    );
    _addPostTrigger = ValueNotifier<int>(0);
    _refreshTrigger = ValueNotifier<int>(0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _tabController.dispose();
    _addPostTrigger.dispose();
    _refreshTrigger.dispose();
    super.dispose();
  }

  void _openAddPostDialog() {
    _addPostTrigger.value++;
  }

  void _onPageChanged(int index) {
    setState(() {
      currentPageIndex = index;
    });
    _tabController.animateTo(index);
  }

  void _triggerRefresh() {
    _refreshTrigger.value++;
  }

  void _onNavTap(int index) {
    setState(() => currentPageIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    _tabController.animateTo(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: AnimatedBottomNavigationBar(
            icons: const [Icons.person_rounded, Icons.home_rounded, Icons.settings_rounded],
            activeIndex: currentPageIndex,
            gapLocation: GapLocation.none,
            notchSmoothness: NotchSmoothness.verySmoothEdge,
            onTap: _onNavTap,
            activeColor: Theme.of(context).colorScheme.primary,
            inactiveColor: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            backgroundColor: Theme.of(context).colorScheme.surface,
          ),
        ),
      ),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.homeScreen,
          style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: -1),
        ),
        leading: IconButton(
          onPressed: () {
            final currentLocale = Localizations.localeOf(context).languageCode;
            MainApp.setLocale(
              context,
              currentLocale == 'pl' ? const Locale('en') : const Locale('pl'),
            );
          },
          icon: Text(
            Localizations.localeOf(context).languageCode.toUpperCase(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        actions: [
          IconButton(
            onPressed: _triggerRefresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            onPressed: () {
              final isDark = Theme.of(context).brightness == Brightness.dark;
              MainApp.setThemeMode(
                context,
                isDark ? ThemeMode.light : ThemeMode.dark,
              );
            },
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
          ),
          if (currentPageIndex == 1)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: IconButton(
                onPressed: _openAddPostDialog,
                tooltip: AppLocalizations.of(context)!.newPost,
                icon: Icon(
                  Icons.add_circle,
                  size: 32,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
        ],
      ),

      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        children: <Widget>[
          const ProfileScreen(),
          MainScreen(
            addPostTrigger: _addPostTrigger,
            refreshTrigger: _refreshTrigger,
          ),
          SettingsScreen(),
        ],
      ),
    );
  }
}
