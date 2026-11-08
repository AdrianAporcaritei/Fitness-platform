import 'package:flutter/widgets.dart';

import '../../home/home_page.dart';

/// The client's home inside [ClientShell]. For now the same greeting, profile
/// entry and sign-out as the placeholder home; the workouts home replaces it.
class ClientHomePage extends StatelessWidget {
  const ClientHomePage({super.key});

  @override
  Widget build(BuildContext context) => const HomePage(showBanner: false);
}
