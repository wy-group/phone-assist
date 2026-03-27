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

void showTipDialog(BuildContext context, String text) {
  showDialog(
    context: context,
    builder: (_) => TipDialog(text: text),
  );
}
