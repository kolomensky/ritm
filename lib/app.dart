import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'design/ritm_theme.dart';
import 'design/ritm_widgets.dart';
import 'features/auth/auth_screen.dart';
import 'features/disk/disk_screen.dart';
import 'features/library/library_screen.dart';
import 'features/library/library_store.dart';
import 'features/player/mini_player.dart';
import 'features/player/player_screen.dart';
import 'features/player/player_service.dart';

class MusicOneApp extends StatelessWidget {
  const MusicOneApp({super.key, required this.handler});
  final MusicAudioHandler handler;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'ritm',
        debugShowCheckedModeBanner: false,
        theme: buildRitmTheme(),
        home: AnnotatedRegion<SystemUiOverlayStyle>(value: SystemUiOverlayStyle.light, child: RitmShell(handler: handler)),
      );
}

/// Каркас: три вкладки, мини-плеер и нижняя навигация. У библиотеки свой Navigator,
/// чтобы экран альбома открывался внутри вкладки и не прятал мини-плеер.
class RitmShell extends StatefulWidget {
  const RitmShell({super.key, required this.handler});
  final MusicAudioHandler handler;

  @override
  State<RitmShell> createState() => _RitmShellState();
}

class _RitmShellState extends State<RitmShell> {
  final _store = LibraryStore();
  final _libraryNav = GlobalKey<NavigatorState>();
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _store.load();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _import() async {
    final added = await _store.importFromFiles();
    if (!mounted) return;
    if (_store.error != null) {
      _toast(_store.error!);
    } else if (added > 0) {
      _libraryNav.currentState?.popUntil((route) => route.isFirst);
      setState(() => _tab = 0);
      _toast('${added == 1 ? 'Добавлен' : 'Добавлено'} ${plural(added, 'файл', 'файла', 'файлов')}');
    }
  }

  void _toast(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  void _selectTab(int index) {
    if (index == _tab && index == 0) {
      // Повторный тап по «Библиотеке» возвращает к её корню.
      _libraryNav.currentState?.popUntil((route) => route.isFirst);
    }
    setState(() => _tab = index);
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && _tab == 0) _libraryNav.currentState?.maybePop();
        },
        child: Scaffold(
          body: ListenableBuilder(
            listenable: _store,
            builder: (context, _) => Column(children: [
              Expanded(
                child: IndexedStack(index: _tab, children: [
                  Navigator(
                    key: _libraryNav,
                    onGenerateRoute: (_) => ritmPage((_) => LibraryScreen(store: _store, handler: widget.handler, onImport: _import)),
                  ),
                  DiskScreen(onImport: _import, importing: _store.busy),
                  AuthScreen(onImport: _import, importing: _store.busy, onConnectDisk: () => _toast('Вход через Яндекс появится в следующей версии')),
                ]),
              ),
              MiniPlayer(handler: widget.handler, store: _store, onOpen: () => Navigator.of(context).push(PlayerScreen.route(widget.handler, _store))),
              _BottomNav(index: _tab, onSelect: _selectTab),
            ]),
          ),
        ),
      );
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.index, required this.onSelect});
  final int index;
  final ValueChanged<int> onSelect;

  static const _items = [
    (Icons.library_music_outlined, 'Библиотека'),
    (Icons.cloud_outlined, 'Диск'),
    (Icons.person_outline_rounded, 'Профиль'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      height: 56 + (bottom > 0 ? bottom - 8 : 8),
      padding: EdgeInsets.fromLTRB(24, 8, 24, bottom > 0 ? bottom - 8 : 8),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: RitmColors.border))),
      child: Row(children: [
        for (var i = 0; i < _items.length; i++)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == index,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(i),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(_items[i].$1, size: 22, color: i == index ? RitmColors.orange : RitmColors.textMuted),
                  const SizedBox(height: 4),
                  Text(_items[i].$2, style: RitmText.onest(11, 14, i == index ? FontWeight.w600 : FontWeight.w500, color: i == index ? RitmColors.orange : RitmColors.textMuted)),
                ]),
              ),
            ),
          ),
      ]),
    );
  }
}
