import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A stand-in page that shows [text], for routes outside the test's focus.
Widget stubPage(String text) => Scaffold(body: Center(child: Text(text)));

/// Pumps a real GoRouter over [routes] at [initialLocation], so path
/// parameters, `extra`, `push` and `pop` behave as in the app. Pass
/// `settle: false` when a spinner is on screen. [wrap] puts app-wide
/// providers (e.g. `AuthCubit`) above the app, as `app.dart` does.
Future<GoRouter> pumpRouter(
  WidgetTester tester, {
  required List<RouteBase> routes,
  required String initialLocation,
  Object? initialExtra,
  bool settle = true,
  Widget Function(Widget app)? wrap,
}) async {
  final router = GoRouter(
    initialLocation: initialLocation,
    initialExtra: initialExtra,
    routes: routes,
  );
  addTearDown(router.dispose);
  final app = MaterialApp.router(routerConfig: router);
  await tester.pumpWidget(wrap == null ? app : wrap(app));
  await settleOrPump(tester, settle: settle);
  return router;
}

/// `pumpAndSettle`, or a couple of frames when a spinner never settles.
Future<void> settleOrPump(WidgetTester tester, {bool settle = true}) async {
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }
}
