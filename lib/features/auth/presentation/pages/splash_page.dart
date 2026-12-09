import 'package:material_ui/material_ui.dart';

/// Shown until the first auth-state event, so a signed-in user never sees
/// the login screen on restart (AC7).
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
