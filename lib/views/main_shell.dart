import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../repositories/saved_recipes_repository.dart';
import '../repositories/shopping_repository.dart';
import '../viewmodels/saved_viewmodel.dart';
import '../viewmodels/shopping_viewmodel.dart';
import 'saved_view.dart';
import 'search_view.dart';
import 'shopping_view.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    // Created here so it is removed when the user logs out.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SavedViewModel(SavedRecipesRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => ShoppingViewModel(ShoppingRepository()),
        ),
      ],
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: const [SearchView(), SavedView(), ShoppingView()],
        ),
        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.white,
          selectedIndex: _index,
          onDestinationSelected: (index) => setState(() => _index = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
            NavigationDestination(
              icon: Icon(Icons.bookmark_border),
              selectedIcon: Icon(Icons.bookmark),
              label: 'Saved',
            ),
            NavigationDestination(
              icon: Icon(Icons.shopping_bag_outlined),
              selectedIcon: Icon(Icons.shopping_bag),
              label: 'Shopping',
            ),
          ],
        ),
      ),
    );
  }
}