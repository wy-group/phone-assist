import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:phone_assist/l10n/app_localizations.dart';
import 'features/app_manager/app_screen.dart';
import 'features/common/common_screen.dart';
import 'features/file_browser/file_browser_screen.dart';
import 'features/home/home_screen.dart';
import 'features/screen_mirror/screen_mirror_screen.dart';
import 'features/settings/settings_screen.dart';
import 'providers/settings_provider.dart';

/// Current active tab index, used to prevent DropTarget conflicts in IndexedStack
final activeTabProvider = StateProvider<int>((ref) => 0);

class PhoneAssistApp extends ConsumerWidget {
  const PhoneAssistApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'Phone Assist',
      debugShowCheckedModeBanner: false,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      home: const _AppShell(),
    );
  }
}

class _AppShell extends ConsumerStatefulWidget {
  const _AppShell();

  @override
  ConsumerState<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<_AppShell> {
  int _selectedIndex = 0;

  static const _screens = [
    HomeScreen(),
    CommonScreen(),
    AppScreen(),
    FileBrowserScreen(),
    ScreenMirrorScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: Row(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 30),
                child: Image.asset('assets/icons/ic_logo.png',
                    width: 36, height: 36),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (i) {
                    setState(() => _selectedIndex = i);
                    ref.read(activeTabProvider.notifier).state = i;
                  },
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.home_outlined),
                      selectedIcon: const Icon(Icons.home),
                      label: Text(l10n.home),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.info_outline),
                      selectedIcon: const Icon(Icons.info),
                      label: Text(l10n.common),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.apps_outlined),
                      selectedIcon: const Icon(Icons.apps),
                      label: Text(l10n.app),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.folder_outlined),
                      selectedIcon: const Icon(Icons.folder),
                      label: Text(l10n.fileBrowser),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.phonelink_outlined),
                      selectedIcon: const Icon(Icons.phonelink),
                      label: Text(l10n.screenMirror),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.settings_outlined),
                      selectedIcon: const Icon(Icons.settings),
                      label: Text(l10n.settings),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: _screens,
            ),
          ),
        ],
      ),
    );
  }
}
