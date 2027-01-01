import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_svg_provider/flutter_svg_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('rasterizes SVG at the requested pixel size', () async {
    const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10" viewBox="0 0 10 10">
  <rect width="10" height="10" fill="#ff0000" />
</svg>
''';
    final provider = Svg(
      svg,
      source: SvgSource.raw,
      size: const Size(40, 40),
    );

    final stream = provider.resolve(
      const ImageConfiguration(
        size: Size(40, 40),
        devicePixelRatio: 1,
      ),
    );
    final completer = Completer<ui.Image>();
    late ImageStreamListener listener;
    listener = ImageStreamListener((info, _) => completer.complete(info.image));
    stream.addListener(listener);

    final image = await completer.future;
    addTearDown(image.dispose);
    stream.removeListener(listener);

    expect(image.width, 40);
    expect(image.height, 40);

    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final center = ((20 * 40) + 20) * 4;
    expect(bytes!.getUint8(center), 255);
    expect(bytes.getUint8(center + 1), 0);
    expect(bytes.getUint8(center + 2), 0);
    expect(bytes.getUint8(center + 3), 255);
  });

  test('preserves logical dimensions with devicePixelRatio', () async {
    const svg =
        '<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"/>';
    const provider = Svg(
      svg,
      source: SvgSource.raw,
      size: Size(20, 20),
    );
    final stream = provider.resolve(
      const ImageConfiguration(
        size: Size(20, 20),
        devicePixelRatio: 2,
      ),
    );
    final completer = Completer<ImageInfo>();
    final listener = ImageStreamListener((info, _) => completer.complete(info));
    stream.addListener(listener);
    final info = await completer.future;
    addTearDown(info.image.dispose);
    stream.removeListener(listener);

    expect(info.image.width, 40);
    expect(info.image.height, 40);
    expect(info.scale, 2);
  });
}
