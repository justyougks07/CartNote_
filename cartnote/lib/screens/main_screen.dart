import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

import 'home_screen.dart';
import 'search_screen.dart';
import 'cart_screen.dart';
import 'history_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() =>
      _MainScreenState();
}

class _MainScreenState
    extends State<MainScreen> {
  int _currentIndex = 0;

  final _screens = const [
    HomeScreen(),
    SearchScreen(),
    CartScreen(),
    HistoryScreen(),
  ];

  final _titles = const [
    'Home',
    'Search',
    'Cart',
    'History',
  ];

  Future<void> _logout() async {
    final confirm = await showDialog(
      context: context,

      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(16),
        ),

        title: const Text('Logout'),

        content: const Text(
          'Yakin ingin keluar dari akun?',
        ),

        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(ctx, false),

            child: const Text('Batal'),
          ),

          ElevatedButton(
            onPressed: () =>
                Navigator.pop(ctx, true),

            style:
                ElevatedButton.styleFrom(
              backgroundColor:
                  Colors.red.shade600,

              foregroundColor:
                  Colors.white,
            ),

            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await context
          .read<AuthProvider>()
          .signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF7FAF3),

      appBar: AppBar(
        elevation: 0,

        backgroundColor: Colors.white,

        surfaceTintColor: Colors.white,

        title: Text(
          _titles[_currentIndex],

          style: const TextStyle(
            color: Color(0xFF3B6D11),
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          IconButton(
            onPressed: _logout,

            icon: const Icon(
              Icons.logout_rounded,
              color: Color(0xFF3B6D11),
            ),
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: _screens[_currentIndex],

      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,

        onDestinationSelected: (i) {
          setState(() {
            _currentIndex = i;
          });
        },

        backgroundColor: Colors.white,

        indicatorColor:
            const Color(0xFFEAF3DE),

        destinations: const [
          NavigationDestination(
            icon: Icon(
                Icons.home_outlined),

            selectedIcon: Icon(
              Icons.home_rounded,
              color: Color(0xFF3B6D11),
            ),

            label: 'Home',
          ),

          NavigationDestination(
            icon: Icon(
                Icons.search_outlined),

            selectedIcon: Icon(
              Icons.search,
              color: Color(0xFF3B6D11),
            ),

            label: 'Search',
          ),

          NavigationDestination(
            icon: Icon(Icons
                .shopping_cart_outlined),

            selectedIcon: Icon(
              Icons
                  .shopping_cart_rounded,
              color: Color(0xFF3B6D11),
            ),

            label: 'Cart',
          ),

          NavigationDestination(
            icon: Icon(
                Icons.history_outlined),

            selectedIcon: Icon(
              Icons.history,
              color: Color(0xFF3B6D11),
            ),

            label: 'History',
          ),
        ],
      ),
    );
  }
}