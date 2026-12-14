import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dan_app/main.dart';
import 'package:dan_app/state.dart';
import 'package:dan_app/community.dart';
import 'package:dan_app/more.dart';
import 'package:dan_app/website_pages.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await app.load();
  });

  testWidgets('DanApp displays AuthScreen when role is null', (tester) async {
    app.signOut();
    app.signOut();
    await tester.pumpWidget(const DanApp());
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Delhi Angel Network'), findsWidgets);
    expect(find.text('Backing high-velocity founders.'), findsOneWidget);
    expect(find.text('I AM JOINING AS'), findsOneWidget);
    expect(find.text('DAN Operator'), findsNothing);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Signing in opens Shell and HomePage with active persona', (tester) async {
    app.signIn(Role.investor, 'Rajesh Mittal');
    await tester.pumpWidget(const DanApp());
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Delhi Angel Network'), findsWidgets);
    expect(find.text("India's Operator-Led Syndicate"), findsOneWidget);
    expect(find.text('Backing High-Velocity Founders.'), findsOneWidget);
    expect(find.text('Mobilizing Smart Capital.'), findsOneWidget);
    expect(find.text('Welcome, Rajesh Mittal. Browse vetted founder spotlights and tell the desk who you want to meet.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Community tab displays post cards and navigates to PostDetailPage', (tester) async {
    app.signIn(Role.investor, 'Rajesh Mittal');
    await tester.pumpWidget(const DanApp());
    await tester.pump(const Duration(milliseconds: 300));

    // Tap Community tab
    final communityNav = find.byIcon(Icons.forum_outlined);
    expect(communityNav, findsOneWidget);
    await tester.tap(communityNav);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Community'), findsWidgets);
    expect(find.byType(PostCard), findsWidgets);

    // Tap the first post card to open PostDetailPage
    final firstPost = find.byType(PostCard).first;
    await tester.tap(firstPost);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(PostDetailPage), findsOneWidget);
    expect(find.byIcon(Icons.share_outlined), findsWidgets);
    expect(find.textContaining('Discussion Thread'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('More tab opens Network Members directory and navigates to MemberProfilePage', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    app.signIn(Role.investor, 'Rajesh Mittal');
    await tester.pumpWidget(const DanApp());
    await tester.pump(const Duration(milliseconds: 300));

    // Tap More tab
    final moreNav = find.byIcon(Icons.grid_view_outlined);
    expect(moreNav, findsOneWidget);
    await tester.tap(moreNav);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Explore DAN'), findsOneWidget);

    // Tap Network Members tile inside MoreHubPage
    await tester.tap(find.text('Network Members'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(TextField), findsOneWidget); // Search bar

    // Search for a specific member
    await tester.enterText(find.byType(TextField), 'Priya');
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Priya Sharma'), findsOneWidget);
    expect(find.text('Rajesh Mittal'), findsNothing);

    // Tap Priya Sharma to open MemberProfilePage
    await tester.tap(find.text('Priya Sharma'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(MemberProfilePage), findsOneWidget);
    expect(find.text('SECTOR FOCUS'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('ServicesPage displays pre-selected track banner and interactive booking options', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ServicesPage(initialTrack: 'Pitch Deck Engineering'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('VENTURE SERVICES DESK'), findsOneWidget);
    expect(find.text('Pre-selected Advisory Track: Pitch Deck Engineering'), findsOneWidget);
    expect(find.text('Book Pitch Deck Engineering Advisory'), findsOneWidget);
    expect(find.byIcon(Icons.calendar_month), findsWidgets);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Compose post modal validates empty fields', (tester) async {
    app.signIn(Role.operator, 'Raushan Kumar');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => composePost(ctx),
              child: const Text('Open Composer'),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    // Tap to open post composer
    await tester.tap(find.text('Open Composer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Publish Syndicate Post'), findsOneWidget);
    expect(find.text('Category'), findsOneWidget);

    // Tap Publish without filling fields
    final publishButton = find.text('Publish to Network');
    expect(publishButton, findsOneWidget);
    await tester.tap(publishButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Please enter a headline or title for your post.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('commitSheet defaults accredited investor checkbox to false (unchecked)', (tester) async {
    app.signIn(Role.investor, 'Rajesh Mittal');
    final s = app.startups.first;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => commitSheet(ctx, s),
              child: const Text('Open Commit Sheet'),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Open Commit Sheet'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('Request Allocation · ${s.name}'), findsOneWidget);
    final checkboxFinder = find.byType(Checkbox);
    expect(checkboxFinder, findsOneWidget);
    final Checkbox cb = tester.widget(checkboxFinder);
    expect(cb.value, isFalse); // Defaults to false, requiring explicit opt-in
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('PartnerPage displays DPDP Act 2023 compliance notice', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PartnerPage(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('ECOSYSTEM PIPELINE'), findsOneWidget);
    expect(find.text('Apply for Partner ID'), findsOneWidget);

    // Tap apply button to open partner modal
    await tester.tap(find.text('Apply for Partner ID'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('DPDP Act 2023 Compliance Notice'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('openPitchRoom isolates Q&A reply textboxes across unanswered questions', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    addTearDown(tester.view.resetPhysicalSize);

    app.signIn(Role.founder, 'Aarav Mehta');
    final s = Startup(
      id: 'test_qa_startup',
      name: 'QATest Startup',
      sector: 'AI',
      stage: 'Seed',
      target: 100,
      qa: [
        QA('Question 1: What is MRR?', 'Angel 1'),
        QA('Question 2: What is CAC?', 'Angel 2'),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => openPitchRoom(ctx, s),
              child: const Text('Open Pitch Room'),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Open Pitch Room'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Scroll past video and slides directly into the Q&A section
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Question 1: What is MRR?'), findsOneWidget);
    expect(find.text('Question 2: What is CAC?'), findsOneWidget);

    final replyFields = find.widgetWithText(TextField, 'Reply as founder...');
    expect(replyFields, findsNWidgets(2));

    // Type in the first question's reply box
    await tester.enterText(replyFields.first, 'Our MRR is ₹20L.');
    await tester.pump();

    // Verify first field has text and second field remains untouched and empty
    final TextField firstField = tester.widget(replyFields.first);
    final TextField secondField = tester.widget(replyFields.last);
    expect(firstField.controller?.text, equals('Our MRR is ₹20L.'));
    expect(secondField.controller?.text, equals(''));

    // Tap send on the first answer
    final sendIcons = find.byIcon(Icons.send);
    await tester.tap(sendIcons.first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(s.qa[0].a, equals('Our MRR is ₹20L.'));
    expect(s.qa[1].a, isNull);

    // Close pitch room modal and ensure clean disposal
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('MentorshipPage modal cleanly initializes and disposes all 10 controllers', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: MentorshipPage(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    // Drag until button is well into view
    final enrollBtn = find.text('Enroll (₹1,999)');
    await tester.dragUntilVisible(enrollBtn, find.byType(ListView), const Offset(0, -200));
    await tester.pump(const Duration(milliseconds: 300));

    expect(enrollBtn, findsOneWidget);
    await tester.tap(enrollBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Mentorship Application'), findsOneWidget);
    expect(find.text('Founder Full Name'), findsOneWidget);

    // Close modal sheet to verify dispose() executes without exceptions
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('AuthScreen displays Google Sign-In and no sample demo pills', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    app.signOut();
    await tester.pumpWidget(const DanApp());
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Google'), findsOneWidget);
    expect(find.text('Investor'), findsOneWidget); // Only the role card, no mini demo pill
    expect(find.text('Founder'), findsOneWidget);
    expect(find.text('SMS OTP'), findsOneWidget);

    await tester.tap(find.text('SMS OTP'));
    await tester.pump();
    expect(find.text('10-digit Mobile Number (+91)'), findsOneWidget);
    expect(find.text('Send SMS OTP'), findsOneWidget);

    // Verify 10-digit numeric cap
    await tester.enterText(find.byType(TextField).first, '98765432101234');
    await tester.pump();
    expect(find.text('9876543210'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });
}
