import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppRestartScope extends StatefulWidget {
  final Widget child;

  const AppRestartScope({super.key, required this.child});

  static void restart(BuildContext context) {
    final state = context.findAncestorStateOfType<_AppRestartScopeState>();

    if (state == null) {
      throw StateError('AppRestartScope tidak ditemukan.');
    }

    state.restartApp();
  }

  @override
  State<AppRestartScope> createState() => _AppRestartScopeState();
}

class _AppRestartScopeState extends State<AppRestartScope> {
  Key _scopeKey = UniqueKey();

  void restartApp() {
    setState(() {
      _scopeKey = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ProviderScope(key: _scopeKey, child: widget.child);
  }
}
