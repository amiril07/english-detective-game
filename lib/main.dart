import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/fullscreen_controller.dart';
import 'app/game_settings.dart';
import 'app/level_progress.dart';
import 'audio/menu_music_controller.dart';
import 'game/ui_theme.dart';
import 'ui/screens/game_screen.dart';
import 'ui/screens/level_select_screen.dart';
import 'ui/screens/main_menu_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await FullscreenController.instance.initialize();
  await LevelProgress.instance.load();
  runApp(const TagQuestApp());
}

/// Which screen the app shell is showing.
enum AppScreen { menu, levelSelect, game }

class TagQuestApp extends StatefulWidget {
  const TagQuestApp({super.key});

  @override
  State<TagQuestApp> createState() => _TagQuestAppState();
}

class _TagQuestAppState extends State<TagQuestApp>
    with WidgetsBindingObserver {
  AppScreen _screen = AppScreen.menu;
  int _level = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(MenuMusicController.instance.start());
    GameSettings.instance.musicEnabled.addListener(_onMusicSettingChanged);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    GameSettings.instance.musicEnabled.removeListener(_onMusicSettingChanged);
    unawaited(MenuMusicController.instance.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Android re-shows the system bars after returning from the background.
    if (state == AppLifecycleState.resumed) {
      unawaited(FullscreenController.instance.restore());
    }
  }

  void _onMusicSettingChanged() {
    unawaited(
      MenuMusicController.instance.syncWithSettings(
        onMenu: _screen != AppScreen.game,
      ),
    );
  }

  void _setScreen(AppScreen screen) {
    setState(() => _screen = screen);
    // Menu music lives on the shell screens only; the interrogation has its
    // own theme, so silence this one before the case starts.
    unawaited(
      MenuMusicController.instance.syncWithSettings(
        onMenu: screen != AppScreen.game,
      ),
    );
  }

  void _showMenu() => _setScreen(AppScreen.menu);

  void _showLevels() => _setScreen(AppScreen.levelSelect);

  void _startLevel(int level) {
    _level = level;
    _setScreen(AppScreen.game);
  }

  Widget _currentScreen() {
    return switch (_screen) {
      AppScreen.menu => MainMenuScreen(
          key: const ValueKey('menu'),
          onPlay: _showLevels,
        ),
      AppScreen.levelSelect => LevelSelectScreen(
          key: const ValueKey('levels'),
          onBack: _showMenu,
          onSelectLevel: _startLevel,
        ),
      AppScreen.game => GameScreen(
          key: ValueKey('game-$_level'),
          level: _level,
          onExitToMenu: _showMenu,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tag Quest',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: UiTheme.bodyFamily,
      ),
      home: Scaffold(
        backgroundColor: Colors.black,
        // A first tap is the browser's cue that audio may start. Retrying here
        // is harmless on other platforms (a running track is left alone).
        body: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) {
            if (_screen != AppScreen.game) {
              unawaited(MenuMusicController.instance.start());
            }
          },
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) {
              final scale = Tween<double>(begin: 0.985, end: 1).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOut),
              );
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: scale, child: child),
              );
            },
            child: _currentScreen(),
          ),
        ),
      ),
    );
  }
}
