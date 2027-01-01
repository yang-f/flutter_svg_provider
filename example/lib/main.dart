import 'package:flutter/material.dart';
import 'package:flutter_svg_provider/flutter_svg_provider.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: MyHomePage());
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Svg Provider Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Repeated background, Svg.size = 40x40'),
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black12),
                image: DecorationImage(
                  repeat: ImageRepeat.repeat,
                  image: const Svg(
                    'assets/test.svg',
                    size: Size.square(40),
                    color: Color(0xff336699),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Original color vs Svg(color: Colors.red)'),
          const SizedBox(height: 8),
          Row(
            children: [
              Image(
                width: 160,
                height: 160,
                image: const Svg('assets/test.svg', size: Size.square(160)),
              ),
              const SizedBox(width: 16),
              Image(
                width: 160,
                height: 160,
                image: const Svg(
                  'assets/test.svg',
                  size: Size.square(160),
                  color: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Asset from another package (package: demo_assets)'),
          const SizedBox(height: 8),
          Image(
            width: 80,
            height: 80,
            image: const Svg(
              'assets/test.svg',
              package: 'demo_assets',
              size: Size.square(80),
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 24),
          const Text('Large raw SVG rendered at 240x240'),
          const SizedBox(height: 8),
          Image(
            width: 240,
            height: 240,
            image: const Svg(
              '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"><defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#f00"/><stop offset="1" stop-color="#00f"/></linearGradient></defs><circle cx="12" cy="12" r="10" fill="url(#g)"/><path d="M4 12h16M12 4v16" stroke="#fff" stroke-width="1"/></svg>',
              source: SvgSource.raw,
              size: Size.square(240),
            ),
          ),
        ],
      ),
    );
  }
}
