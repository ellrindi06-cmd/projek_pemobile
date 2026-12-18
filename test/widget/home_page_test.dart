import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profil_mahasiswa/models/user.dart';
import 'package:profil_mahasiswa/pages/home_page.dart';
import 'package:profil_mahasiswa/state/account_state.dart';
import '../helpers/fakes.dart';

void main() {
  late FakeAuthService auth;
  late AccountState account;

  setUp(() async {
    auth = FakeAuthService();
    final profiles = FakeProfileService();
    profiles.store['uid-elisabetrhii@mail.com'] = const User(
      name: 'Elisabet Rindi',
      nim: '241011062',
      email: 'elisabetrhii@mail.com',
      age: 20,
      role: 'Mahasiswa',
    );
    account = makeAccount(auth: auth, profiles: profiles);
    await account.login('elisabetrhii@mail.com', 'rahasia1');
  });

  Future<void> openHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      buildTestApp(home: const HomePage(), account: account),
    );
  }

  Future<void> openDrawer(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan data pengguna dari state', (tester) async {
    await openHome(tester);

    expect(find.textContaining('Elisabet Rindi'), findsOneWidget);
    expect(find.text('241011062'), findsWidgets);
    expect(find.text('elisabetrhii@mail.com'), findsWidgets);
  });

  testWidgets('Drawer menampilkan seluruh menu', (tester) async {
    await openHome(tester);
    await openDrawer(tester);

    expect(find.text('Riwayat Aktivitas'), findsOneWidget);
    expect(find.text('Data Cloud'), findsOneWidget);
    expect(find.text('Catatan Cloud'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);
  });

  testWidgets('Batal pada dialog tidak melakukan logout', (tester) async {
    await openHome(tester);
    await openDrawer(tester);

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Konfirmasi Keluar'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi Keluar'), findsNothing);
    expect(account.isLoggedIn, isTrue);
    expect(auth.logoutCalls, 0);
  });

  testWidgets('Keluar pada dialog memanggil logout', (tester) async {
    await openHome(tester);
    await openDrawer(tester);

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Keluar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(auth.logoutCalls, 1);
    expect(account.isLoggedIn, isFalse);
  });
}
