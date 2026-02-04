import 'package:flutter/material.dart';
import 'ui/screens/game_screen.dart';
import 'ui/screens/loading_screen.dart';

/// Main application widget
class SandCrushApp extends StatelessWidget {
  const SandCrushApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sand Crush',
      home: const _AppNavigator(),
    );
  }
}

class _AppNavigator extends StatefulWidget {
  const _AppNavigator();

  @override
  State<_AppNavigator> createState() => _AppNavigatorState();
}

class _AppNavigatorState extends State<_AppNavigator> {
  bool _isLoading = true;

  void _onLoadingComplete() {
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return LoadingScreen(onLoadingComplete: _onLoadingComplete);
    }
    return const GameScreen();
  }
}
