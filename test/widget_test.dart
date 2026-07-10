import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phone_assist/l10n/app_localizations.dart';
import 'package:phone_assist/widgets/tip_dialog.dart';

Future<BuildContext> pumpHost(WidgetTester tester) async {
  late BuildContext ctx;
  await tester.pumpWidget(MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(builder: (c) {
      ctx = c;
      return const SizedBox();
    }),
  ));
  return ctx;
}

void main() {
  testWidgets('showTipDialog shows a dismissible tip', (tester) async {
    final ctx = await pumpHost(tester);

    showTipDialog(ctx, 'hello tip');
    await tester.pumpAndSettle();
    expect(find.byType(TipDialog), findsOneWidget);
    expect(find.text('hello tip'), findsOneWidget);

    // The confirm button closes it.
    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();
    expect(find.byType(TipDialog), findsNothing);
  });

  testWidgets('a second tip replaces the first instead of stacking',
      (tester) async {
    final ctx = await pumpHost(tester);

    // e.g. "Installing..." immediately followed by "Installation successful"
    showTipDialog(ctx, 'Installing...');
    await tester.pumpAndSettle();
    showTipDialog(ctx, 'Installation successful');
    await tester.pumpAndSettle();

    expect(find.byType(TipDialog), findsOneWidget);
    expect(find.text('Installing...'), findsNothing);
    expect(find.text('Installation successful'), findsOneWidget);

    // One tap closes everything — no ghost dialog left underneath.
    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();
    expect(find.byType(TipDialog), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('tips can be shown again after dismissal', (tester) async {
    final ctx = await pumpHost(tester);

    showTipDialog(ctx, 'first');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();

    showTipDialog(ctx, 'second');
    await tester.pumpAndSettle();
    expect(find.text('second'), findsOneWidget);
    expect(find.byType(TipDialog), findsOneWidget);
  });
}
