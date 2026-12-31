import 'package:flutter_test/flutter_test.dart';
import 'package:groundtruth_citizen_app/main.dart';

void main() {
  testWidgets('GroundTruth AI app renders auth gate without crashing', (
    tester,
  ) async {
    await tester.pumpWidget(const GroundTruthCitizenApp());
    await tester.pump();
    expect(find.byType(GroundTruthCitizenApp), findsOneWidget);
  });
}
