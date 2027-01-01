import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders SVG provider demo sections', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Svg Provider Example'), findsOneWidget);
    expect(find.text('Repeated background, Svg.size = 40x40'), findsOneWidget);
    expect(
        find.text('Original color vs Svg(color: Colors.red)'), findsOneWidget);
    expect(
      find.text('Asset from another package (package: demo_assets)'),
      findsOneWidget,
    );
    expect(find.text('Large raw SVG rendered at 240x240'), findsOneWidget);
  });
}
