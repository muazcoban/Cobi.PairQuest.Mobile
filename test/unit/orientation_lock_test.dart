import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pair_quest/core/utils/orientation_lock.dart';

void main() {
  group('preferredFor', () {
    List<DeviceOrientation>? on(TargetPlatform platform, Size size) =>
        OrientationLock.preferredFor(platform: platform, logicalSize: size);

    test('an Android phone stays in portrait, held either way', () {
      expect(on(TargetPlatform.android, const Size(393, 851)), [DeviceOrientation.portraitUp]);
      expect(on(TargetPlatform.android, const Size(851, 393)), [DeviceOrientation.portraitUp]);
    });

    test('an Android tablet is free to turn', () {
      expect(on(TargetPlatform.android, const Size(800, 1280)), isEmpty);
      expect(on(TargetPlatform.android, const Size(1280, 800)), isEmpty);
    });

    test('iOS is left to Info.plist', () {
      expect(on(TargetPlatform.iOS, const Size(390, 844)), isNull);
      expect(on(TargetPlatform.iOS, const Size(1024, 1366)), isNull);
    });

    test('a window with no size yet changes nothing', () {
      expect(on(TargetPlatform.android, Size.zero), isNull);
    });
  });

  testWidgets('a foldable locks when closed and unlocks when opened', (tester) async {
    final requests = <List<String>>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemChrome.setPreferredOrientations') {
        requests.add(List<String>.from(call.arguments as List));
      }
      return null;
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 880); // folded
    final lock = OrientationLock();
    addTearDown(() {
      lock.stop();
      tester.view.reset();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null);
    });

    lock.start();
    expect(requests, [
      ['DeviceOrientation.portraitUp'],
    ]);

    tester.view.physicalSize = const Size(880, 840); // opened
    await tester.pump();
    expect(requests.last, isEmpty);

    // The same size again sends nothing new.
    final sent = requests.length;
    tester.view.physicalSize = const Size(880, 840);
    await tester.pump();
    expect(requests.length, sent);

    tester.view.physicalSize = const Size(400, 880); // folded again
    await tester.pump();
    expect(requests.last, ['DeviceOrientation.portraitUp']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
