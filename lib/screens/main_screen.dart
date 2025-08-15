import 'package:flutter/material.dart';
import '../globals.dart';
import 'home_screen.dart';
import 'search_screen.dart';
import 'login_screen.dart';
import '../widgets/mini_player.dart';
import '../widgets/tab_navigator.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  bool _isInitialAuthCheckDone = false;

  final List<GlobalKey<NavigatorState>> _navigatorKeys = [
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];

  @override
  void initState() {
    super.initState();
    audioManager.addListener(_onAudioStateChanged);
    authManager.addListener(_onAuthStateChanged);
  }

  @override
  void dispose() {
    audioManager.removeListener(_onAudioStateChanged);
    authManager.removeListener(_onAuthStateChanged);
    super.dispose();
  }

  void _onAudioStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onAuthStateChanged() {
    if (mounted) {
      if (!_isInitialAuthCheckDone) {
        if (!authManager.isLoggedIn) {
          Future.delayed(const Duration(milliseconds: 100), () {
            if (mounted) {
              _showLoginOverlay();
            }
          });
        }
        _isInitialAuthCheckDone = true;
      }
      setState(() {});
    }
  }

  void _showLoginOverlay() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const LoginOverlay();
      },
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: <Widget>[
          TabNavigator(navigatorKey: _navigatorKeys[0], rootPage: const HomeScreen()),
          TabNavigator(navigatorKey: _navigatorKeys[1], rootPage: const SearchScreen()),
          TabNavigator(navigatorKey: _navigatorKeys[2], rootPage: const Center(child: Text('Library Screen'))),
        ],
      ),
      bottomSheet: audioManager.currentTrack != null
          ? MiniPlayer(
        track: audioManager.currentTrack!,
      )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_outlined),
            activeIcon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.library_music_outlined),
            activeIcon: Icon(Icons.library_music),
            label: 'Your Library',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
        unselectedItemColor: Colors.grey,
        backgroundColor: Theme.of(context).primaryColor,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
      ),
    );
  }
}
