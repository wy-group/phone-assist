import 'package:flutter_test/flutter_test.dart';
import 'package:phone_assist/providers/common_provider.dart';

void main() {
  late CommonNotifier notifier;

  setUp(() {
    notifier = CommonNotifier();
  });

  tearDown(() {
    notifier.dispose();
  });

  group('parseClipboardHex', () {
    test('decodes UTF-16LE text from a service call Parcel dump', () {
      // Clipboard containing "Hello" — each 32-bit word holds two UTF-16
      // code units (little-endian).
      const raw = '''
Result: Parcel(
  0x00000000: 00000000 00000001 00000005 00650048 '............H.e.'
  0x00000010: 006c006c 0000006f 00000000 00000000 'l.l.o...........'
)''';
      expect(notifier.parseClipboardHex(raw), 'Hello');
    });

    test('decodes CJK text', () {
      // "你好" = U+4F60 U+597D → one word 0x597D4F60
      const raw = '''
Result: Parcel(
  0x00000000: 00000000 00000001 00000002 597d4f60 '............`O}Y'
  0x00000010: 00000000 00000000 00000000 00000000 '................'
)''';
      expect(notifier.parseClipboardHex(raw), '你好');
    });

    test('returns empty string for garbage or empty parcels', () {
      expect(notifier.parseClipboardHex(''), isEmpty);
      expect(notifier.parseClipboardHex('Result: Parcel(00000000)'), isEmpty);
      const zeros = '''
Result: Parcel(
  0x00000000: 00000000 00000000 00000000 00000000 '................'
)''';
      expect(notifier.parseClipboardHex(zeros), isEmpty);
    });
  });

  group('dialog state', () {
    test('showTip sets message and flag, dismissDialog clears both', () {
      notifier.showTip('hello');
      expect(notifier.state.showDialog, isTrue);
      expect(notifier.state.dialogMessage, 'hello');

      notifier.dismissDialog();
      expect(notifier.state.showDialog, isFalse);
      expect(notifier.state.dialogMessage, isNull);
    });

    test('input/port/usb dialog flags toggle independently', () {
      notifier.setShowInputDialog(true);
      notifier.setShowPortReverseDialog(true);
      notifier.setShowUsbInternetDialog(true);
      expect(notifier.state.showInputDialog, isTrue);
      expect(notifier.state.showPortReverseDialog, isTrue);
      expect(notifier.state.showUsbInternetDialog, isTrue);

      notifier.setShowPortReverseDialog(false);
      expect(notifier.state.showInputDialog, isTrue);
      expect(notifier.state.showPortReverseDialog, isFalse);
      expect(notifier.state.showUsbInternetDialog, isTrue);
    });
  });
}
