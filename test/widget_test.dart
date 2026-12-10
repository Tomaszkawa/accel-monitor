import 'package:flutter_test/flutter_test.dart';

import 'package:accel_monitor/main.dart';

void main() {
  testWidgets('Accel Monitor shows title', (tester) async {
    await tester.pumpWidget(const AccelMonitorApp());
    await tester.pump();
    expect(find.textContaining('Accel Monitor'), findsWidgets);
  });
}
