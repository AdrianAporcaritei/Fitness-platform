import 'package:ana_fit_lab/features/account/account_card.dart';
import 'package:flutter_test/flutter_test.dart';

import '../coach/coach_test_support.dart';

void main() {
  testWidgets('has the account card and the legal links', (t) async {
    await pumpCoach(t, location: '/coach/profile');
    expect(find.text('My profile'), findsOneWidget);
    expect(find.byType(AccountCard), findsOneWidget);
    expect(find.text('Terms of use'), findsOneWidget);
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Delete account'), findsNothing);
    // The text about health data is the client's.
    expect(find.textContaining('health data'), findsNothing);
  });
}
