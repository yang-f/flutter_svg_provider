import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_svg_provider/flutter_svg_provider.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ui.Image> _loadImage(Svg provider) async {
  final stream = provider.resolve(
    const ImageConfiguration(
      size: Size(10, 10),
      devicePixelRatio: 1,
    ),
  );
  final completer = Completer<ui.Image>();
  final listener =
      ImageStreamListener((info, _) => completer.complete(info.image));
  stream.addListener(listener);
  final image = await completer.future;
  stream.removeListener(listener);
  return image;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10" viewBox="0 0 10 10">
  <rect width="10" height="10" fill="#000000" />
</svg>
''';

  test('color tints explicit SVG fill colors', () async {
    final image = await _loadImage(
      const Svg(
        svg,
        source: SvgSource.raw,
        size: Size(10, 10),
        color: Color(0xffff0000),
      ),
    );
    addTearDown(image.dispose);

    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final center = ((5 * 10) + 5) * 4;
    expect(bytes!.getUint8(center), 255);
    expect(bytes.getUint8(center + 1), 0);
    expect(bytes.getUint8(center + 2), 0);
    expect(bytes.getUint8(center + 3), 255);
  });

  test('preserves original SVG colors when color is not provided', () async {
    final image = await _loadImage(
      const Svg(
        svg,
        source: SvgSource.raw,
        size: Size(10, 10),
      ),
    );
    addTearDown(image.dispose);

    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final center = ((5 * 10) + 5) * 4;
    expect(bytes!.getUint8(center), 0);
    expect(bytes.getUint8(center + 1), 0);
    expect(bytes.getUint8(center + 2), 0);
    expect(bytes.getUint8(center + 3), 255);
  });

  test('distinguishes omitted color from transparent color in image key',
      () async {
    const svg =
        '<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"/>';
    const config = ImageConfiguration(
      size: Size(10, 10),
      devicePixelRatio: 1,
    );
    final noColorKey = await const Svg(
      svg,
      source: SvgSource.raw,
      size: Size(10, 10),
    ).obtainKey(config);
    final transparentKey = await const Svg(
      svg,
      source: SvgSource.raw,
      size: Size(10, 10),
      color: Color(0x00000000),
    ).obtainKey(config);

    expect(noColorKey, isNot(equals(transparentKey)));
  });
}
