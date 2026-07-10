import 'package:flutter/material.dart';
import 'package:phone_assist/l10n/app_localizations.dart';

class TipDialog extends StatelessWidget {
  final String text;

  const TipDialog({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.tipTitle),
      content: SelectableText(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.confirm),
        ),
      ],
    );
  }
}

NavigatorState? _openTipNavigator;
Route<void>? _openTipRoute;

/// Shows a tip dialog. If a tip is already open (e.g. "Installing..."
/// followed by "Installation successful"), it is replaced instead of
/// stacking a second dialog on top of it.
void showTipDialog(BuildContext context, String text) {
  final previousRoute = _openTipRoute;
  if (previousRoute != null && previousRoute.isActive) {
    _openTipNavigator?.removeRoute(previousRoute);
  }
  _openTipRoute = null;
  _openTipNavigator = null;

  final navigator = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<void>(
    context: context,
    builder: (_) => TipDialog(text: text),
  );
  _openTipNavigator = navigator;
  _openTipRoute = route;
  navigator.push(route).whenComplete(() {
    if (identical(_openTipRoute, route)) {
      _openTipRoute = null;
      _openTipNavigator = null;
    }
  });
}
