import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg_provider/flutter_svg_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('includes package in SvgImageKey', () async {
    const provider = Svg('assets/icon.svg', package: 'some_package');
    final key = await provider.obtainKey(ImageConfiguration.empty);
    expect(key.package, 'some_package');
  });

  test('treats keys with different packages as different images', () async {
    final keyA = await const Svg('assets/icon.svg', package: 'package_a')
        .obtainKey(ImageConfiguration.empty);
    final keyB = await const Svg('assets/icon.svg', package: 'package_b')
        .obtainKey(ImageConfiguration.empty);
    final keyNoPackage =
        await const Svg('assets/icon.svg').obtainKey(ImageConfiguration.empty);

    expect(keyA, isNot(equals(keyB)));
    expect(keyA, isNot(equals(keyNoPackage)));
    expect(keyA, equals(keyA));
  });

  testWidgets('loads packaged assets from packages/<package>/<path>',
      (tester) async {
    const svg =
        '<svg xmlns="http://www.w3.org/2000/svg" width="4" height="4"/>';
    String? requestedKey;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMessageHandler('flutter/assets', (message) async {
      requestedKey = const StringCodec().decodeMessage(message);
      return const StringCodec().encodeMessage(svg);
    });
    addTearDown(() {
      messenger.setMockMessageHandler('flutter/assets', null);
      rootBundle.clear();
    });

    final provider = const Svg(
      'assets/package_test_icon.svg',
      package: 'some_package',
    );
    final stream = provider.resolve(ImageConfiguration.empty);
    final completer = Completer<ui.Image>();
    final listener =
        ImageStreamListener((info, _) => completer.complete(info.image));
    stream.addListener(listener);
    final image = await completer.future;
    addTearDown(image.dispose);
    stream.removeListener(listener);

    expect(requestedKey, 'packages/some_package/assets/package_test_icon.svg');
  });
}
