import 'dart:async';

import 'package:flutter/material.dart';

import 'data/db/database.dart';
import 'screens/ai_scan_screen.dart';
import 'screens/grocery_screen.dart';
import 'screens/hacks_screen.dart';
import 'screens/home_screen.dart';
import 'state/app_state.dart';

class KitchenApp extends StatefulWidget {
  const KitchenApp({super.key, required this.database});

  final KitchenDatabase database;

  @override
  State<KitchenApp> createState() => _KitchenAppState();
}

class _KitchenAppState extends State<KitchenApp> {
  late final AppState _appState;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _appState = AppState(widget.database);
    unawaited(_appState.initialize());
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  static ThemeData _theme(Brightness brightness) {
    final base = ThemeData(
      colorSchemeSeed: Colors.green,
      useMaterial3: true,
      brightness: brightness,
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(fontSizeFactor: 1.1),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      HomeScreen(state: _appState),
      HacksScreen(state: _appState),
      GroceryScreen(state: _appState),
      const AiScanScreen(),
    ];

    return MaterialApp(
      title: 'KitchenAI',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: Scaffold(
        appBar: AppBar(title: const Text('KitchenAI')),
        body: AnimatedBuilder(
          animation: _appState,
          builder: (context, _) {
            if (_appState.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (_appState.errorMessage != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Could not load local data: ${_appState.errorMessage}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _appState.initialize,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }
            return IndexedStack(index: _index, children: screens);
          },
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (index) => setState(() => _index = index),
          destinations: const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.kitchen_outlined),
              selectedIcon: Icon(Icons.kitchen),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.lightbulb_outline),
              selectedIcon: Icon(Icons.lightbulb),
              label: 'Hacks',
            ),
            NavigationDestination(
              icon: Icon(Icons.shopping_basket_outlined),
              selectedIcon: Icon(Icons.shopping_basket),
              label: 'Grocery',
            ),
            NavigationDestination(
              icon: Icon(Icons.document_scanner_outlined),
              selectedIcon: Icon(Icons.document_scanner),
              label: 'AI Scan',
            ),
          ],
        ),
      ),
    );
  }
}
