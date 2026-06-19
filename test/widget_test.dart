import 'package:flutter_test/flutter_test.dart';
import 'package:umbrella_reminder/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const UmbrellaApp());

    // 初始状态：加载中
    expect(find.text('加载中...'), findsOneWidget);

    // 等网络请求失败后显示错误（测试环境会返回 400）
    await tester.pumpAndSettle(const Duration(seconds: 15));
    expect(find.text('天气获取失败'), findsOneWidget);
  });
}
