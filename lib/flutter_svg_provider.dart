library flutter_svg_provider;

import 'dart:io';
import 'dart:async';
import 'dart:ui' as ui show PictureRecorder;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/services.dart' show rootBundle;

/// Get svg string.
typedef SvgStringGetter = Future<String?> Function(SvgImageKey key);

/// An [Enum] of the possible image path sources.
enum SvgSource {
  file,
  asset,
  network,
  raw,
}

/// Rasterizes given svg picture for displaying in [Image] widget:
///
/// ```dart
/// Image(
///   width: 32,
///   height: 32,
///   image: Svg('assets/my_icon.svg'),
/// )
/// ```
class Svg extends ImageProvider<SvgImageKey> {
  /// Path to svg file or asset
  final String path;

  /// Size in logical pixels to render.
  /// Useful for [DecorationImage].
  /// If not specified, will use size from [Image].
  /// If [Image] not specifies size too, will use default size 100x100.
  final Size? size;

  /// Color to tint the SVG
  final Color? color;

  /// Source of svg image
  final SvgSource source;

  /// Package name used to load an asset SVG.
  ///
  /// Only used when [source] is [SvgSource.asset].
  final String? package;

  /// Http headers to access network svg
  /// Only for network svg
  final Map<String, String>? httpHeaders;

  /// Image scale.
  final double? scale;

  /// Get svg string.
  /// Override the default get method.
  /// When returning null, use the default method.
  final SvgStringGetter? svgGetter;

  /// Width and height can also be specified from [Image] constructor.
  /// Default size is 100x100 logical pixels.
  /// Different size can be specified in [Image] parameters
  const Svg(
    this.path, {
    this.size,
    this.scale,
    this.color,
    this.source = SvgSource.asset,
    this.package,
    this.httpHeaders,
    this.svgGetter,
  });

  @override
  Future<SvgImageKey> obtainKey(ImageConfiguration configuration) {
    const Color transparent = Color(0x00000000);
    final Color color = this.color ?? transparent;
    final double scale = this.scale ?? configuration.devicePixelRatio ?? 1.0;
    final double logicWidth = size?.width ?? configuration.size?.width ?? 100;
    final double logicHeight =
        size?.height ?? configuration.size?.height ?? 100;

    return SynchronousFuture<SvgImageKey>(
      SvgImageKey(
        path: path,
        scale: scale,
        color: color,
        source: source,
        package: package,
        httpHeaders: httpHeaders,
        pixelWidth: (logicWidth * scale).round(),
        pixelHeight: (logicHeight * scale).round(),
        svgGetter: svgGetter,
      ),
    );
  }

  @override
  ImageStreamCompleter loadImage(SvgImageKey key, ImageDecoderCallback decode) {
    return OneFrameImageStreamCompleter(
      _loadAsync(key, getFilterColor(color), color),
    );
  }

  static Future<String> _getSvgString(SvgImageKey key) async {
    if (key.svgGetter != null) {
      final rawSvg = await key.svgGetter!(key);
      if (rawSvg != null) {
        return rawSvg;
      }
    }
    switch (key.source) {
      case SvgSource.network:
        return await http.read(Uri.parse(key.path), headers: key.httpHeaders);
      case SvgSource.asset:
        final assetPath = key.package == null
            ? key.path
            : 'packages/${key.package}/${key.path}';
        return await rootBundle.loadString(assetPath);
      case SvgSource.file:
        return await File(key.path).readAsString();
      case SvgSource.raw:
        return key.path;
    }
  }

  static Future<ImageInfo> _loadAsync(
    SvgImageKey key,
    Color color,
    Color? tintColor,
  ) async {
    final rawSvg = await _getSvgString(key);
    final pictureInfo = await vg.loadPicture(
      SvgStringLoader(rawSvg, theme: SvgTheme(currentColor: color)),
      null,
      clipViewbox: false,
    );

    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      if (pictureInfo.size.width > 0 && pictureInfo.size.height > 0) {
        canvas.scale(
          key.pixelWidth / pictureInfo.size.width,
          key.pixelHeight / pictureInfo.size.height,
        );
      }
      if (tintColor != null) {
        canvas.saveLayer(
          Offset.zero & pictureInfo.size,
          Paint()..colorFilter = ColorFilter.mode(tintColor, BlendMode.srcIn),
        );
      }
      canvas.drawPicture(pictureInfo.picture);
      if (tintColor != null) {
        canvas.restore();
      }
      final picture = recorder.endRecording();
      try {
        final image = kIsWeb
            ? await picture.toImage(key.pixelWidth, key.pixelHeight)
            : picture.toImageSync(key.pixelWidth, key.pixelHeight);
        return ImageInfo(
          image: image,
          scale: key.scale,
        );
      } finally {
        picture.dispose();
      }
    } finally {
      // Dispose of the Picture to release resources
      pictureInfo.picture.dispose();
    }
  }

  // Note: == and hashCode not overrided as changes in properties
  // (width, height and scale) are not observable from the here.
  // [SvgImageKey] instances will be compared instead.
  @override
  String toString() => '$runtimeType(${describeIdentity(path)})';

  // Running on web with a transparent color may throw the exception `Expected a value of type 'SkDeletable', but got one of type 'Null'`.
  static Color getFilterColor(Color? color) {
    const Color transparent = Color(0x00000000);
    if (kIsWeb && color == transparent) {
      return const Color(0x01ffffff);
    } else {
      return color ?? transparent;
    }
  }
}

@immutable
class SvgImageKey {
  const SvgImageKey({
    required this.path,
    required this.pixelWidth,
    required this.pixelHeight,
    required this.scale,
    required this.source,
    this.package,
    this.httpHeaders,
    this.color,
    this.svgGetter,
  });

  /// Path to svg asset.
  final String path;

  /// Width in physical pixels.
  /// Used when raterizing.
  final int pixelWidth;

  /// Height in physical pixels.
  /// Used when raterizing.
  final int pixelHeight;

  /// Color to tint the SVG
  final Color? color;

  /// Image source.
  final SvgSource source;

  /// Package name used to load an asset SVG.
  ///
  /// Only used when [source] is [SvgSource.asset].
  final String? package;

  /// Http headers to access network svg
  /// Only for network svg
  final Map<String, String>? httpHeaders;

  /// Used to calculate logical size from physical, i.e.
  /// logicalWidth = [pixelWidth] / [scale],
  /// logicalHeight = [pixelHeight] / [scale].
  /// Should be equal to [MediaQueryData.devicePixelRatio].
  final double scale;

  /// Svg string getter.
  final SvgStringGetter? svgGetter;

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) {
      return false;
    }

    return other is SvgImageKey &&
        other.path == path &&
        other.pixelWidth == pixelWidth &&
        other.pixelHeight == pixelHeight &&
        other.scale == scale &&
        other.source == source &&
        other.package == package &&
        mapEquals(other.httpHeaders, httpHeaders) && // Compare httpHeaders
        other.svgGetter == svgGetter &&
        other.color == color;
  }

  @override
  int get hashCode => Object.hash(path, pixelWidth, pixelHeight, scale, source,
      package, httpHeaders, svgGetter, color);

  @override
  String toString() => '${objectRuntimeType(this, 'SvgImageKey')}'
      '(path: "$path", pixelWidth: $pixelWidth, pixelHeight: $pixelHeight, color: $color, scale: $scale, source: $source, package: $package, httpHeaders: $httpHeaders)';
}
