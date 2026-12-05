import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dan_app/state.dart';
import 'package:dan_app/services/backend_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppState Unit Tests', () {
    late AppState state;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      state = AppState();
      await state.load();
    });

    test('Initial state contains rich seed datasets', () {
      expect(state.posts.length, greaterThanOrEqualTo(8));
      expect(state.startups.length, greaterThanOrEqualTo(3));
      expect(state.members.length, greaterThanOrEqualTo(6));
      expect(state.role, isNull);
    });

    test('signIn and signOut updates role and persists', () {
      state.signIn(Role.investor, 'Rajesh Mittal', signup: false);
      expect(state.role, equals(Role.investor));
      expect(state.name, equals('Rajesh Mittal'));
      expect(state.onboarded, isTrue);

      state.signOut();
      expect(state.role, isNull);
    });

    test('signup flag sets onboarded to false', () {
      state.signIn(Role.founder, 'Aarav Mehta', signup: true);
      expect(state.role, equals(Role.founder));
      expect(state.name, equals('Aarav Mehta'));
      expect(state.onboarded, isFalse);

      state.finishOnboarding({'stage': 'Seed', 'round': '₹1.5 Cr'});
      expect(state.onboarded, isTrue);
      expect(state.prefs['stage'], equals('Seed'));
    });

    test('toggleLike toggles user like on post using unique userId', () {
      state.signIn(Role.investor, 'Vikram Test');
      final post = state.posts.first;
      final initialLikes = post.likes.length;
      final uid = state.userId;
      expect(uid, equals('usr_vikram_test'));

      state.toggleLike(post);
      expect(post.likes.contains(uid), isTrue);
      expect(post.likes.length, equals(initialLikes + 1));

      state.toggleLike(post);
      expect(post.likes.contains(uid), isFalse);
      expect(post.likes.length, equals(initialLikes));
    });

    test('toggleInterest registers and removes investor interest using unique userId', () {
      state.signIn(Role.investor, 'Investor X');
      final post = state.posts.firstWhere((p) => p.cat == 'Founder Spotlight');
      final uid = state.userId;
      expect(uid, equals('usr_investor_x'));
      expect(post.interested.contains(uid), isFalse);

      state.toggleInterest(post);
      expect(post.interested.contains(uid), isTrue);

      state.toggleInterest(post);
      expect(post.interested.contains(uid), isFalse);
    });

    test('addComment appends comment with author and timestamp', () {
      state.signIn(Role.operator, 'Desk Officer');
      final post = state.posts.first;
      final initialCount = post.comments.length;

      state.addComment(post, 'Due diligence cleared by committee.');
      expect(post.comments.length, equals(initialCount + 1));
      expect(post.comments.last.author, equals('Desk Officer'));
      expect(post.comments.last.text, equals('Due diligence cleared by committee.'));
      expect(post.comments.last.createdAt, isA<DateTime>());
      expect(post.comments.last.time, isNotEmpty);
    });

    test('addPost prepends post to community feed and notifies', () {
      state.signIn(Role.operator, 'Desk Admin');
      final initialPosts = state.posts.length;
      final newPost = Post(
        id: 'test_post_1',
        title: 'New Syndicate Deal Opened',
        body: 'Pre-vetted allocation now available.',
        cat: 'Deal Alert',
        author: 'Desk Admin',
      );

      state.addPost(newPost);
      expect(state.posts.length, equals(initialPosts + 1));
      expect(state.posts.first.title, equals('New Syndicate Deal Opened'));
      expect(state.posts.first.createdAt, isA<DateTime>());
      expect(state.posts.first.timeAgo, isNotEmpty);
      expect(state.notifications.first.text, contains('New post published'));
    });

    test('commit records capital commitment and committer details', () {
      state.signIn(Role.investor, 'Angel Kumar');
      final startup = state.startups.first;
      final initialCommitted = startup.committed;

      state.commit(startup, 25, utr: 'HDFC998234');
      expect(startup.committed, equals(initialCommitted + 25));
      expect(startup.committers.last, contains('Angel Kumar · ₹25L · UTR: HDFC998234'));
      expect(state.notifications.first.text, contains('Capital commitment'));
    });

    test('requestAllocation and confirmAllocation update capital ledger and committer tags', () {
      state.signIn(Role.investor, 'Pooja Agarwal');
      final startup = state.startups.first;
      final initialCommitted = startup.committed;

      state.requestAllocation(startup, 50, note: 'Syndicate cheque reservation');
      expect(startup.committers.last, contains('Pooja Agarwal · Requested ₹50L'));

      final committerIndex = startup.committers.length - 1;
      state.confirmAllocation(startup, committerIndex);
      expect(startup.committed, equals(initialCommitted + 50));
      expect(startup.committers.last, contains('Confirmed by Desk'));
      expect(state.notifications.first.text, contains('Capital commitment of ₹50L to AeroTech AI Labs recorded'));

      // Confirming an already confirmed entry should not duplicate ledger allocation
      state.confirmAllocation(startup, committerIndex);
      expect(startup.committed, equals(initialCommitted + 50));
    });

    test('formatTimeAgo converts durations to clean human readable strings', () {
      final now = DateTime.now();
      expect(formatTimeAgo(now), equals('Just now'));
      expect(formatTimeAgo(now.subtract(const Duration(minutes: 5))), equals('5m ago'));
      expect(formatTimeAgo(now.subtract(const Duration(hours: 3))), equals('3h ago'));
      expect(formatTimeAgo(now.subtract(const Duration(days: 1))), equals('Yesterday'));
      expect(formatTimeAgo(now.subtract(const Duration(days: 45))), contains('202'));
    });

    test('resolveUserId produces stable sanitized IDs', () {
      expect(resolveUserId('Rajesh Mittal', Role.investor), equals('usr_rajesh'));
      expect(resolveUserId('Aarav Mehta', Role.founder), equals('usr_aarav'));
      expect(resolveUserId('Raushan Kumar', Role.operator), equals('usr_operator'));
      expect(resolveUserId('', Role.investor), equals('usr_investor'));
      expect(resolveUserId('Custom Angel', null), equals('usr_custom_angel'));
    });

    test('resolveDisplayName maps unique IDs to clean human names', () {
      expect(state.resolveDisplayName('usr_rajesh'), equals('Rajesh Mittal'));
      expect(state.resolveDisplayName('usr_aarav'), equals('Aarav Mehta'));
      expect(state.resolveDisplayName('usr_operator'), equals('Raushan Kumar'));
      expect(state.resolveDisplayName('usr_custom_angel'), equals('Custom Angel'));
      expect(state.resolveDisplayName('Normal Name'), equals('Normal Name'));
    });

    test('ask and answer records Q&A interaction', () {
      state.signIn(Role.investor, 'Curious Angel');
      final startup = state.startups.first;

      state.ask(startup, 'What is the gross margin on maintenance contracts?');
      expect(startup.qa.last.q, equals('What is the gross margin on maintenance contracts?'));
      expect(startup.qa.last.by, equals('Curious Angel'));
      expect(startup.qa.last.a, isNull);

      state.answer(startup.qa.last, 'Gross margin is 68%.');
      expect(startup.qa.last.a, equals('Gross margin is 68%.'));
    });

    test('booking session and cancelling session', () {
      state.book('Pitch Deck Mentorship · 12/11 · 11:00 AM');
      expect(state.bookings.length, equals(1));
      expect(state.bookings.first, contains('Pitch Deck Mentorship'));

      state.cancelBooking('Pitch Deck Mentorship · 12/11 · 11:00 AM');
      expect(state.bookings.isEmpty, isTrue);
    });

    test('apply and setStatus pipeline progression', () {
      state.signIn(Role.founder, 'Founder Tara');
      final newStartup = Startup(
        id: 'st_tara',
        name: 'Tara Quantum AI',
        sector: 'AI',
        stage: 'Seed',
        target: 200,
        status: 'pending',
      );

      state.apply(newStartup);
      expect(state.startups.any((s) => s.id == 'st_tara'), isTrue);
      expect(state.pending.any((s) => s.id == 'st_tara'), isTrue);

      state.setStatus(newStartup, 'live');
      expect(state.live.any((s) => s.id == 'st_tara'), isTrue);
      expect(state.posts.any((p) => p.title.contains('Tara Quantum AI is now raising')), isTrue);
    });

    test('dispatchIntro records notification in AppState and notifies', () {
      state.dispatchIntro('Rajesh Mittal', 'AeroTech AI Labs');
      expect(state.notifications.first.text, contains('3-way intro dispatched between Rajesh Mittal and AeroTech AI Labs'));
    });

    test('BackendService.openUrl rejects empty or invalid schemes safely', () async {
      expect(await BackendService.openUrl(''), isFalse);
      expect(await BackendService.openUrl('   '), isFalse);
    });

    test('resetData restores verified seed datasets', () {
      state.posts.clear();
      state.startups.clear();
      expect(state.posts.isEmpty, isTrue);
      expect(state.startups.isEmpty, isTrue);

      state.resetData();
      expect(state.posts.length, greaterThanOrEqualTo(8));
      expect(state.startups.length, greaterThanOrEqualTo(3));
      expect(state.members.length, greaterThanOrEqualTo(6));
    });

    test('notifications unread tracking and clearing', () {
      state.clearNotifications();
      expect(state.notifications.isEmpty, isTrue);
      expect(state.unreadNotificationsCount, equals(0));

      state.notifications.add(DanNotification(text: 'Test Notification 1'));
      state.notifications.add(DanNotification(text: 'Test Notification 2'));
      expect(state.unreadNotificationsCount, equals(2));

      state.markNotificationsRead();
      expect(state.unreadNotificationsCount, equals(0));
      expect(state.notifications.length, equals(2));

      state.removeNotification(0);
      expect(state.notifications.length, equals(1));

      state.clearNotifications();
      expect(state.notifications.isEmpty, isTrue);
    });

    test('toggleWatchlist adds and removes startup ID from watchlist', () {
      final state = AppState();
      expect(state.isWatchlisted('s1'), isFalse);

      state.toggleWatchlist('s1');
      expect(state.isWatchlisted('s1'), isTrue);
      expect(state.watchlist.contains('s1'), isTrue);

      state.toggleWatchlist('s1');
      expect(state.isWatchlisted('s1'), isFalse);
      expect(state.watchlist.contains('s1'), isFalse);
    });

    test('rsvpEvent tracks and toggles event registration status', () {
      final state = AppState();
      const eventName = 'DAN Winter Pitch Day 2026';
      expect(state.isRsvped(eventName), isFalse);

      state.rsvpEvent(eventName);
      expect(state.isRsvped(eventName), isTrue);
      expect(state.rsvps.contains(eventName), isTrue);

      state.rsvpEvent(eventName);
      expect(state.isRsvped(eventName), isFalse);
      expect(state.rsvps.contains(eventName), isFalse);
    });

    test('rejectAllocation updates committer tag and commitment status', () {
      final state = AppState();
      final startup = state.startups.first;
      state.signIn(Role.investor, 'Rajesh Mittal');
      state.requestAllocation(startup, 25);

      final idx = startup.committers.length - 1;
      expect(startup.committers[idx], contains('Requested ₹25L'));

      state.rejectAllocation(startup, idx, reason: 'Over-subscribed');
      expect(startup.committers[idx], contains('Rejected by Desk (Over-subscribed)'));
      expect(startup.commitments.last.status, equals('rejected'));
    });

    test('activateMembershipPlan stores plan and membershipId and clears on signOut', () {
      final state = AppState();
      state.signIn(Role.investor, 'Rajesh Mittal');
      expect(state.activePlan, isEmpty);

      state.activateMembershipPlan(
        plan: 'Platinum Investor',
        membershipId: 'DAN-MEM-000042',
        receiptNo: 'DAN-REC-000042',
        paymentId: 'pay_test123',
      );
      expect(state.activePlan, equals('Platinum Investor'));
      expect(state.membershipId, equals('DAN-MEM-000042'));
      expect(state.receiptNo, equals('DAN-REC-000042'));
      expect(state.paymentId, equals('pay_test123'));

      state.signOut();
      expect(state.activePlan, isEmpty);
      expect(state.membershipId, isEmpty);
    });

    test('completeInvestorRegistration sets isVerifiedInvestor and resets on signOut', () {
      final state = AppState();
      state.signIn(Role.investor, 'New Investor', signup: true);
      expect(state.isVerifiedInvestor, isFalse);

      state.completeInvestorRegistration();
      expect(state.isVerifiedInvestor, isTrue);

      state.signOut();
      expect(state.isVerifiedInvestor, isFalse);
    });

    test('reportPost and blockAuthor hide offending posts and deleteAccount signs out', () async {
      final state = AppState();
      state.signIn(Role.investor, 'Tester');
      final initialCount = state.visible.length;
      final firstPost = state.visible.first;

      state.reportPost(firstPost, reason: 'Spam');
      expect(state.visible.any((p) => p.id == firstPost.id), isFalse);
      expect(state.visible.length, lessThan(initialCount));

      final nextPost = state.visible.first;
      state.blockAuthor(nextPost.author);
      expect(state.visible.any((p) => p.author == nextPost.author), isFalse);

      final delRes = await state.deleteAccount();
      expect(delRes['success'], isTrue);
      expect(state.role, isNull);
    });
  });
}
