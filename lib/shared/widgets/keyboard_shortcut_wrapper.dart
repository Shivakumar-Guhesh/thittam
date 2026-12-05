import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class _FocusSearchIntent extends Intent {
  const _FocusSearchIntent();
}

class _DismissOverlayIntent extends Intent {
  const _DismissOverlayIntent();
}

class KeyboardShortcutWrapper extends StatelessWidget {
  final Widget child;
  final VoidCallback onFocusSearch;
  final VoidCallback onEscape;

  const KeyboardShortcutWrapper({
    super.key,
    required this.child,
    required this.onFocusSearch,
    required this.onEscape,
  });

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: {
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyK):
            const _FocusSearchIntent(),
        LogicalKeySet(LogicalKeyboardKey.meta, LogicalKeyboardKey.keyK):
            const _FocusSearchIntent(),
        const SingleActivator(LogicalKeyboardKey.escape):
            const _DismissOverlayIntent(),
      },
      child: Actions(
        actions: {
          _FocusSearchIntent: CallbackAction<_FocusSearchIntent>(
            onInvoke: (_) {
              onFocusSearch();
              return null;
            },
          ),
          _DismissOverlayIntent: CallbackAction<_DismissOverlayIntent>(
            onInvoke: (_) {
              onEscape();
              return null;
            },
          ),
        },
        child: Focus(autofocus: true, child: child),
      ),
    );
  }
}
