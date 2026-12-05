import 'package:flutter/material.dart';
import 'community.dart';
import 'fx.dart';
import 'main.dart';
import 'more.dart';
import 'services/firebase_service.dart';
import 'state.dart';
import 'ui.dart';
import 'website_pages.dart';

class HomePage extends StatelessWidget {
  final void Function(int) go;
  const HomePage({super.key, required this.go});

  static const steps = [
    ('Rigorous Sourcing', 'Only a small share of applicants clear the DAN desk.'),
    ('Lead Due Diligence', 'Operators audit financials, market and team.'),
    ('Syndicate SPV Pool', 'Many investors, one line on your cap table.'),
    ('Scale & Follow-On', 'Mentorship, intros and follow-on rounds.'),
  ];

  static const services = [
    ('Pitch Deck Engineering', Icons.slideshow),
    ('Financial Modeling', Icons.calculate_outlined),
    ('Valuation Reports', Icons.assessment_outlined),
    ('1-on-1 Mentorship', Icons.people_alt_outlined),
    ('Due Diligence Audit', Icons.fact_check_outlined),
    ('Investor Relations Desk', Icons.support_agent),
  ];

  static const operatorTools = [
    ('Deal Vetting Queue', Icons.fact_check_outlined),
    ('SPV Escrows & Banking', Icons.account_balance_outlined),
    ('Syndicate Broadcasts', Icons.campaign_outlined),
    ('Investor Allocations', Icons.price_check_outlined),
    ('Member & Investor CRM', Icons.badge_outlined),
    ('IR & MIS Reporting', Icons.support_agent_outlined),
  ];

  static const portfolio = ['CRED', 'Lenskart', 'Meesho', 'Spinny', 'Unacademy', 'Urban Company', 'PhysicsWallah', 'BharatPe', 'Zypp'];

  static const partners = ['IIT Delhi', 'Delhi Technological University', 'Amity University Noida', 'NASSCOM Gurugram', 'IIM Calcutta', 'T-Hub'];

  static const websiteDirectory = [
    ('About DAN', 'Our mission, leadership & thesis', Icons.info_outline, AboutPage()),
    ('Syndicate Portfolio', '38+ backed ventures & ₹42.5Cr deployed', Icons.pie_chart_outline, PortfolioPage()),
    ('Venture Services', '6 founder acceleration tracks', Icons.business_center_outlined, ServicesPage()),
    ('Ecosystem Events', 'Demo days & masterclasses', Icons.event_available_outlined, EventsPage()),
    ('1-on-1 Mentorship', 'Direct advisory with operators', Icons.people_outline, MentorshipPage()),
    ('Investor Relations', 'Quarterly MIS & compliance', Icons.support_agent, InvestorRelationsPage()),
    ('Campus Partners', 'IIT Delhi, DTU & incubators', Icons.school_outlined, PartnerPage()),
    ('Knowledge Hub', 'Syndicate & pitch playbooks', Icons.menu_book_outlined, BlogsPage()),
    ('Executive Membership', 'Silver, Gold & Platinum tiers', Icons.stars_outlined, PlansPage()),
    ('Contact & Offices', 'Laxmi Nagar & Aerocity desk', Icons.location_on_outlined, ContactPage()),
    ('Careers at DAN', 'Join the investment team', Icons.work_outline, CareersPage()),
    ('Legal & Compliance', 'SEBI SPV guidelines & terms', Icons.gavel_outlined, LegalPage()),
  ];

  static void _push(BuildContext context, Widget w) => Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 520),
          reverseTransitionDuration: const Duration(milliseconds: 380),
          pageBuilder: (_, __, ___) => w,
          transitionsBuilder: (_, a, __, child) {
            final c = CurvedAnimation(parent: a, curve: easeLux);
            return FadeTransition(
              opacity: c,
              child: SlideTransition(position: Tween<Offset>(begin: const Offset(0, .04), end: Offset.zero).animate(c), child: child),
            );
          },
        ),
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final r = app.role ?? Role.investor;
          return page([
            // ── top bar ────────────────────────────────────────────────────────────
            Row(children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: gold.withValues(alpha: .4)), color: Colors.white.withValues(alpha: .04)),
                child: Image.asset('assets/logo.png', height: 30),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text('Delhi Angel Network', style: serif(18))),
              IconButton(
                icon: Stack(clipBehavior: Clip.none, children: [
                  const Icon(Icons.notifications_none, color: gold),
                  if (app.unreadNotificationsCount > 0)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                        constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                        child: Text('${app.unreadNotificationsCount}', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                      ),
                    ),
                ]),
                tooltip: 'Notifications',
                onPressed: () => showNotificationCenter(context),
              ),
              IconButton(
                icon: const Icon(Icons.explore_outlined, color: gold),
                tooltip: 'The Directory',
                onPressed: () => _openExploreSheet(context),
              ),
              IconButton(
                icon: const Icon(Icons.account_circle_outlined, color: gold),
                tooltip: 'Profile & Persona Switcher',
                onPressed: () => _openProfileSheet(context),
              ),
            ]),
            const SizedBox(height: 10),

            // ── hero ───────────────────────────────────────────────────────────────
            _Hero(role: r),
            const SizedBox(height: 16),
            Reveal(
              delay: const Duration(milliseconds: 350),
              child: switch (r) {
                Role.operator => GoldButton(
                    'Publish Syndicate Alert / Post',
                    icon: Icons.campaign,
                    onTap: () => composePost(context),
                  ),
                Role.founder => GoldButton(
                    'Apply for Funding',
                    icon: Icons.rocket_launch_outlined,
                    onTap: () => showApplicationSheet(context),
                  ),
                Role.investor => GoldButton(
                    app.isVerifiedInvestor ? 'Explore Live Syndicates' : 'Complete Investor Form',
                    icon: app.isVerifiedInvestor ? Icons.trending_up : Icons.assignment_outlined,
                    onTap: () => app.isVerifiedInvestor ? go(1) : showInvestorRegistrationSheet(context),
                  ),
              },
            ),
            const SizedBox(height: 10),
            switch (r) {
              Role.operator => GhostButton(
                  'Operator Pipeline & Escrows',
                  icon: Icons.account_tree_outlined,
                  onTap: () => go(1),
                ),
              Role.founder => GhostButton(
                  'Book 1-on-1 Meeting',
                  icon: Icons.calendar_month_outlined,
                  onTap: () => bookMeeting(context),
                ),
              Role.investor => GhostButton(
                  'Book Desk Meeting',
                  icon: Icons.calendar_month_outlined,
                  onTap: () => bookMeeting(context),
                ),
            },
            const SizedBox(height: 28),

      // ── ledger stats ───────────────────────────────────────────────────────
      const _Ledger(),

      // ── partner marquee ────────────────────────────────────────────────────
      const SizedBox(height: 22),
      _Marquee(items: partners, onTap: () => _push(context, const EventsPage())),

      // ── portfolio ──────────────────────────────────────────────────────────
      const Head('Portfolio', 'Founders our network has backed'),
      SizedBox(
        height: 128,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(),
          child: Row(children: [
            for (var n = 0; n < portfolio.length; n++) ...[
              SizedBox(width: 132, child: _PortfolioCard(portfolio[n])),
              if (n < portfolio.length - 1) const SizedBox(width: 12),
            ],
          ]),
        ),
      ),

      // ── lifecycle ──────────────────────────────────────────────────────────
      const Head('The DAN lifecycle', 'From first pitch to follow-on'),
      const _Timeline(steps: steps),

      // ── services / operator tools ──────────────────────────────────────────
      if (r == Role.operator) ...[
        const Head('Operator Command Center', 'Syndicate desk workflows & controls'),
        Column(children: [
          for (var n = 0; n < operatorTools.length; n += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(children: [
                Expanded(
                  child: _ServiceTile(
                    title: operatorTools[n].$1,
                    icon: operatorTools[n].$2,
                    onTap: () {
                      final title = operatorTools[n].$1;
                      if (title == 'Syndicate Broadcasts') {
                        composePost(context);
                      } else if (title == 'Member & Investor CRM') {
                        go(4);
                      } else if (title == 'IR & MIS Reporting') {
                        _push(context, const InvestorRelationsPage());
                      } else {
                        go(1);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                if (n + 1 < operatorTools.length)
                  Expanded(
                    child: _ServiceTile(
                      title: operatorTools[n + 1].$1,
                      icon: operatorTools[n + 1].$2,
                      onTap: () {
                        final title = operatorTools[n + 1].$1;
                        if (title == 'Syndicate Broadcasts') {
                          composePost(context);
                        } else if (title == 'Member & Investor CRM') {
                          go(4);
                        } else if (title == 'IR & MIS Reporting') {
                          _push(context, const InvestorRelationsPage());
                        } else {
                          go(1);
                        }
                      },
                    ),
                  )
                else
                  const Spacer(),
              ]),
            ),
        ]),
      ] else ...[
        const Head('Venture services', 'Tap to explore each program'),
        Column(children: [
          for (var n = 0; n < services.length; n += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(children: [
                Expanded(
                  child: _ServiceTile(
                    title: services[n].$1,
                    icon: services[n].$2,
                    onTap: () {
                      final s = services[n].$1;
                      if (s == '1-on-1 Mentorship') {
                        _push(context, const MentorshipPage());
                      } else if (s == 'Investor Relations Desk') {
                        _push(context, const InvestorRelationsPage());
                      } else {
                        _push(context, ServicesPage(initialTrack: s));
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                if (n + 1 < services.length)
                  Expanded(
                    child: _ServiceTile(
                      title: services[n + 1].$1,
                      icon: services[n + 1].$2,
                      onTap: () {
                        final s = services[n + 1].$1;
                        if (s == '1-on-1 Mentorship') {
                          _push(context, const MentorshipPage());
                        } else if (s == 'Investor Relations Desk') {
                          _push(context, const InvestorRelationsPage());
                        } else {
                          _push(context, ServicesPage(initialTrack: s));
                        }
                      },
                    ),
                  )
                else
                  const Spacer(),
              ]),
            ),
        ]),
      ],

      // ── ecosystem ──────────────────────────────────────────────────────────
      const Head('Ecosystem', 'Events & campus partners'),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final p in partners.take(4))
          Pressable(onTap: () => _push(context, const EventsPage()), child: Tag(p)),
      ]),

      // ── featured membership plans (matching website) ───────────────────────
      const Head('Investor membership plans', 'Structured syndicate participation'),
      for (final plan in const [
        (
          'Gold Investor',
          'Core Syndicate',
          '₹24,999',
          false,
          [
            'Guaranteed Round Allocation Rights',
            '30 Curated Startup Opportunities / Month',
            'Full Diligence & Financial Memos',
            'Closed-Room Pitch Dinners in Delhi',
            'Dedicated Relationship Manager',
          ],
          'Join Gold Syndicate',
        ),
        (
          'Platinum Investor',
          'Family Office & LP',
          '₹49,999',
          true,
          [
            'Pre-Emptive First-Look Allocation Rights',
            '100 Startup Opportunities / Month',
            'VIP Founder Dinners & Retreats',
            'Bespoke SPV Lead Sponsorship',
            'Personal Investment Manager',
          ],
          'Join Platinum Club',
        ),
        (
          'Elite Investor Club',
          'VIP Private Concierge',
          '₹99,999',
          false,
          [
            'Unlimited Curated Startup Dealflow',
            'Private Investor Dinners with Founders',
            'Family Office & CXO Networking',
            'Dedicated Research & Diligence Team',
            'Investment Concierge Service',
          ],
          'Join Elite Club',
        ),
      ])
        Panel(
          glow: plan.$4 || app.activePlan == plan.$1,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(plan.$1, style: serif(22)),
                  const SizedBox(height: 2),
                  Text(plan.$2, style: const TextStyle(color: gold, fontSize: 12, fontStyle: FontStyle.italic)),
                ]),
              ),
              if (app.activePlan == plan.$1)
                const Tag('Active Plan ✓')
              else if (plan.$4)
                const Tag('Most Active'),
            ]),
            const SizedBox(height: 10),
            Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              Text(plan.$3, style: serif(30, c: gold)),
              const SizedBox(width: 6),
              const Text('/ year', style: TextStyle(color: muted, fontSize: 13)),
            ]),
            const SizedBox(height: 12),
            for (final feat in plan.$5)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(children: [
                  const Icon(Icons.check_circle_outline, color: gold, size: 16),
                  const SizedBox(width: 8),
                  Expanded(child: Text(feat, style: const TextStyle(color: muted, fontSize: 12.5))),
                ]),
              ),
            const SizedBox(height: 14),
            GoldButton(
              app.activePlan == plan.$1 ? 'Active Membership ✓' : plan.$6,
              icon: app.activePlan == plan.$1 ? Icons.verified_outlined : Icons.stars_outlined,
              onTap: () => showMembershipCheckoutSheet(context, plan.$1, plan.$3),
            ),
          ]),
        ),
      const SizedBox(height: 8),

      // ── CTA ────────────────────────────────────────────────────────────────
      Panel(
        glow: true,
        pad: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('See what DAN is posting', style: serif(24)),
          const SizedBox(height: 8),
          Text('Founder spotlights, deal alerts and playbooks for your role.', style: sans(14, h: 1.55)),
          const SizedBox(height: 16),
          GoldButton('Open community', icon: Icons.arrow_forward, onTap: () => go(3)),
        ]),
      ),
    ]);
  },
);

  static void _openExploreSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.85,
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          border: Border.all(color: gold.withValues(alpha: .25)),
          gradient: const RadialGradient(center: Alignment(.9, -1), radius: 1.2, colors: [Color(0x15E5BE73), Color(0xFF222731)], stops: [0, .7]),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: line, borderRadius: BorderRadius.circular(4)))),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: Text('The Directory', style: serif(26))),
            IconButton(icon: const Icon(Icons.close, color: muted), onPressed: () => Navigator.pop(ctx)),
          ]),
          const Divider(color: line, height: 20),
          Expanded(
            child: ListView.separated(
              itemCount: websiteDirectory.length,
              separatorBuilder: (_, __) => Divider(color: line.withValues(alpha: .8), height: 1),
              itemBuilder: (_, i) => Reveal(
                index: i,
                dy: 14,
                child: _DirRow(
                  title: websiteDirectory[i].$1,
                  sub: websiteDirectory[i].$2,
                  icon: websiteDirectory[i].$3,
                  onTap: () {
                    Navigator.pop(ctx);
                    _push(context, websiteDirectory[i].$4);
                  },
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  static void _openProfileSheet(BuildContext context) {
    final r = app.role ?? Role.investor;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Container(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
          decoration: BoxDecoration(
            color: card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            border: Border.all(color: gold.withValues(alpha: .25)),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: line, borderRadius: BorderRadius.circular(4)))),
            const SizedBox(height: 14),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Account & Persona', style: serif(24)),
              IconButton(icon: const Icon(Icons.close, color: muted), onPressed: () => Navigator.pop(ctx)),
            ]),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ink,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: gold.withValues(alpha: .3)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  ClipOval(
                    child: Image.asset(
                      r == Role.operator
                          ? 'assets/img/raushan-1.jpg'
                          : (r == Role.founder ? 'assets/img/avatar-4.webp' : 'assets/img/avatar-1.webp'),
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => CircleAvatar(
                        radius: 24,
                        backgroundColor: gold.withValues(alpha: 0.18),
                        child: Text(app.name.isNotEmpty ? app.name[0] : 'U', style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 20)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(app.name.isEmpty ? r.label : app.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 2),
                      Text(r.label, style: const TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                  const Tag('Active'),
                ]),
                const Divider(color: line, height: 22),
                Row(children: [
                  const Icon(Icons.workspace_premium_outlined, color: gold, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('MEMBERSHIP PLAN', style: TextStyle(color: muted, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(
                        app.activePlan.isNotEmpty ? app.activePlan : 'Free Member (No Paid Plan)',
                        style: TextStyle(
                          color: app.activePlan.isNotEmpty ? goldHi : Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                      ),
                      if (app.membershipId.isNotEmpty)
                        Text('ID: ${app.membershipId}', style: const TextStyle(color: muted, fontSize: 11)),
                    ]),
                  ),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      showMembershipCheckoutSheet(
                        context,
                        app.activePlan.isNotEmpty ? app.activePlan : 'Gold Investor',
                        app.activePlan.contains('Platinum')
                            ? '₹49,999'
                            : (app.activePlan.contains('Elite') ? '₹99,999' : '₹24,999'),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: gold),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    ),
                    child: Text(app.activePlan.isNotEmpty ? 'Manage' : 'Upgrade', style: const TextStyle(color: gold, fontSize: 11.5, fontWeight: FontWeight.bold)),
                  ),
                ]),
              ]),
            ),
            if (!FirebaseService.isReady) ...[
              const SizedBox(height: 20),
              const Text('INSTANT PERSONA SWITCHER', style: TextStyle(color: gold, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              _personaOption(
                title: 'Investor',
                name: 'Rajesh Mittal',
                tagline: 'Ex-Infosys CXO · Active in 22+ deals · Cheque ₹25L+',
                icon: Icons.trending_up,
                selected: r == Role.investor,
                onTap: () {
                  app.signIn(Role.investor, 'Rajesh Mittal');
                  Navigator.pop(ctx);
                  danToast(context, 'Switched to Investor (Rajesh Mittal)');
                },
              ),
              const SizedBox(height: 8),
              _personaOption(
                title: 'Founder',
                name: 'Aarav Mehta',
                tagline: 'Founder & CEO, AeroTech AI Labs · Raising ₹1.5 Cr',
                icon: Icons.rocket_launch_outlined,
                selected: r == Role.founder,
                onTap: () {
                  app.signIn(Role.founder, 'Aarav Mehta');
                  Navigator.pop(ctx);
                  danToast(context, 'Switched to Founder (Aarav Mehta)');
                },
              ),
              const SizedBox(height: 8),
              _personaOption(
                title: 'DAN Operator',
                name: 'Raushan Kumar',
                tagline: 'Managing Partner & Deal Desk Syndicate Lead',
                icon: Icons.shield_outlined,
                selected: r == Role.operator,
                onTap: () {
                  app.signIn(Role.operator, 'Raushan Kumar');
                  Navigator.pop(ctx);
                  danToast(context, 'Switched to DAN Operator (Raushan Kumar)');
                },
              ),
            ],
            const SizedBox(height: 18),
            const Divider(color: line),
            const SizedBox(height: 10),
            Row(children: [
              if (!FirebaseService.isReady) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.refresh, color: muted, size: 16),
                    label: const Text('Reset Seed Data', style: TextStyle(color: muted, fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: line),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      app.resetData();
                      Navigator.pop(ctx);
                      danToast(context, 'State reset to initial verified seeds.');
                    },
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.logout, color: gold, size: 16),
                  label: const Text('Sign Out', style: TextStyle(color: gold, fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: line),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    app.signOut();
                    Navigator.pop(ctx);
                  },
                ),
              ),
            ]),
            const SizedBox(height: 10),
            if (app.bookings.isNotEmpty) ...[
              const Text('MY BOOKED SESSIONS', style: TextStyle(color: gold, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              for (final b in app.bookings)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(10), border: Border.all(color: line)),
                  child: Row(children: [
                    const Icon(Icons.event_available_outlined, color: gold, size: 15),
                    const SizedBox(width: 8),
                    Expanded(child: Text(b, style: const TextStyle(color: Colors.white, fontSize: 12))),
                    TextButton(
                      onPressed: () {
                        app.cancelBooking(b);
                        Navigator.pop(ctx);
                        danToast(context, 'Session cancelled.');
                      },
                      style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8), minimumSize: const Size(0, 28)),
                      child: const Text('Cancel', style: TextStyle(color: Colors.redAccent, fontSize: 11.5)),
                    ),
                  ]),
                ),
              const SizedBox(height: 8),
            ],
            if (app.blockedAuthors.isNotEmpty) ...[
              const Text('BLOCKED USERS (TAP TO UNBLOCK)', style: TextStyle(color: muted, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final b in app.blockedAuthors)
                  InputChip(
                    label: Text(b, style: const TextStyle(color: Colors.white, fontSize: 11.5)),
                    backgroundColor: ink,
                    side: const BorderSide(color: line),
                    deleteIcon: const Icon(Icons.close, size: 14, color: gold),
                    onDeleted: () {
                      app.unblockAuthor(b);
                      Navigator.pop(ctx);
                      danToast(context, 'Unblocked $b.');
                    },
                  ),
              ]),
              const SizedBox(height: 10),
            ],
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.policy_outlined, color: muted, size: 16),
                  label: const Text('Privacy & Terms', style: TextStyle(color: muted, fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: line),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    showLegalComplianceSheet(context);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 16),
                  label: const Text('Delete Account', style: TextStyle(color: Colors.redAccent, fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.redAccent.withValues(alpha: .5)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: ctx,
                      builder: (dCtx) => AlertDialog(
                        backgroundColor: card,
                        title: Text('Delete Account?', style: serif(20)),
                        content: const Text(
                          'This permanently deletes your profile, investor registration, and access from Delhi Angel Network. This action cannot be undone.',
                          style: TextStyle(color: muted, fontSize: 13, height: 1.45),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(dCtx, false), child: const Text('Cancel', style: TextStyle(color: muted))),
                          TextButton(onPressed: () => Navigator.pop(dCtx, true), child: const Text('Delete Permanently', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold))),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      final res = await app.deleteAccount();
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                      if (res['success'] == true) {
                        danToast(context, 'Your account has been permanently deleted.');
                      } else {
                        danToast(context, res['error']?.toString() ?? 'Could not delete account.', isSuccess: false);
                      }
                    }
                  },
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  static Widget _personaOption({
    required String title,
    required String name,
    required String tagline,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? gold.withValues(alpha: 0.12) : ink,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? gold : line, width: selected ? 1.5 : 1),
          ),
          child: Row(children: [
            Icon(icon, color: selected ? gold : muted, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(title, style: TextStyle(color: selected ? gold : Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5)),
                  const SizedBox(width: 6),
                  Text('($name)', style: const TextStyle(color: muted, fontSize: 12)),
                ]),
                const SizedBox(height: 2),
                Text(tagline, style: const TextStyle(color: muted, fontSize: 11)),
              ]),
            ),
            if (selected) const Icon(Icons.check_circle, color: gold, size: 18),
          ]),
        ),
      );
}

// ── Hero: engraved guilloche rose, 3D tilt stage, gradient headline ──────────
class _Hero extends StatefulWidget {
  final Role role;
  const _Hero({required this.role});
  @override
  State<_Hero> createState() => _HeroState();
}

class _HeroState extends State<_Hero> {
  final ValueNotifier<Offset> _tilt = ValueNotifier<Offset>(Offset.zero);

  @override
  void dispose() {
    _tilt.dispose();
    super.dispose();
  }

  static String _blurb(Role r) => switch (r) {
        Role.investor => 'Browse vetted founder spotlights and tell the desk who you want to meet.',
        Role.founder => 'Pitch to the network, book mentorship and follow your fundraise.',
        Role.operator => 'Run the deal desk: post updates, target a role and track investor interest.',
      };

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: gold.withValues(alpha: .16)),
            gradient: const RadialGradient(center: Alignment(.95, -.95), radius: 1.35, colors: [Color(0x10E5BE73), Color(0xFF222731)], stops: [0, .80]),
            boxShadow: [...softShadow(.4), BoxShadow(color: gold.withValues(alpha: .04), blurRadius: 30, spreadRadius: -6)],
          ),
          child: Stack(children: [
          Positioned(
            right: -120,
            top: 20,
            width: 420,
            height: 420,
            child: GuillocheRose(tilt: _tilt, opacity: .07),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(mainAxisSize: MainAxisSize.min, children: [
                PulseDot(),
                SizedBox(width: 6),
                Flexible(child: Tag('Open for seed & growth rounds · ₹10L to ₹10Cr+')),
              ]),
              const SizedBox(height: 16),
              Text("India's Operator-Led Syndicate", style: serif(14, c: goldHi, st: FontStyle.italic)),
              const SizedBox(height: 10),
              Text('Backing High-Velocity Founders.', style: serif(30)),
              GoldText('Mobilizing Smart Capital.', style: serif(30)),
              const SizedBox(height: 12),
              Text('Welcome, ${app.name}. ${_blurb(widget.role)}', style: sans(14, h: 1.55)),
              const SizedBox(height: 20),
              HeroStage(tilt: _tilt),
              const SizedBox(height: 12),
              for (final t in const ['Top 2% curated from 500+ monthly decks', 'Single-line cap table via SPV'])
                Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: Row(children: [
                    const Icon(Icons.check_circle_outline, color: gold, size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(t, style: sans(12.5, c: muted))),
                  ]),
                ),
            ]),
          ),
        ]),
      ));
}

// ── Ledger: dotted-leader stats that count up (website `.ledger`) ────────────
class _Ledger extends StatelessWidget {
  const _Ledger();

  Widget _row(String label, Widget value, {bool last = false}) => Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: line.withValues(alpha: .9)))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Text(label, style: sans(13.5, c: muted)),
          const SizedBox(width: 10),
          Expanded(child: Container(height: 1, margin: const EdgeInsets.only(bottom: 4), decoration: BoxDecoration(border: Border(bottom: BorderSide(color: dim.withValues(alpha: .5)))))),
          const SizedBox(width: 10),
          value,
        ]),
      );

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: line),
          color: Colors.white.withValues(alpha: .03),
          boxShadow: softShadow(.3),
        ),
        child: Column(children: [
          _row('Active investors', CountUp(10000, suffix: '+', group: true, style: serif(22, c: gold))),
          _row('Micro-cheques from', CountUp(25, prefix: '₹', suffix: 'L', style: serif(22, c: gold))),
          _row('Syndicated rounds', CountUp(10, prefix: '₹', suffix: 'Cr+', style: serif(22, c: gold)), last: true),
        ]),
      );
}

// ── Partner marquee — smooth horizontal ecosystem ribbon ──────────────────
class _Marquee extends StatelessWidget {
  final List<String> items;
  final VoidCallback onTap;
  const _Marquee({required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(),
          child: Row(children: [
            for (final p in items)
              Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: line),
                  color: Colors.white.withValues(alpha: .03),
                ),
                child: Row(children: [
                  const Icon(Icons.diamond_outlined, size: 12, color: gold),
                  const SizedBox(width: 8),
                  Text(p, style: sans(12.5, c: muted, w: FontWeight.w500)),
                ]),
              ),
          ]),
        ),
      );
}

// ── Lifecycle timeline: clean single-pass layout with connected gold line ──
class _Timeline extends StatelessWidget {
  final List<(String, String)> steps;
  const _Timeline({required this.steps});

  @override
  Widget build(BuildContext context) => Column(children: [
        for (var n = 0; n < steps.length; n++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Column(children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: goldGrad,
                    boxShadow: [BoxShadow(color: gold.withValues(alpha: .35), blurRadius: 14)],
                  ),
                  child: Text('${n + 1}', style: sans(14, c: slate, w: FontWeight.w800)),
                ),
                if (n < steps.length - 1)
                  Container(
                    width: 2,
                    height: 58,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [gold, gold.withValues(alpha: .15)],
                      ),
                    ),
                  ),
              ]),
              const SizedBox(width: 12),
              Expanded(
                child: Panel(
                  pad: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(steps[n].$1, style: serif(18)),
                    const SizedBox(height: 4),
                    Text(steps[n].$2, style: sans(13, h: 1.5)),
                  ]),
                ),
              ),
            ]),
          ),
      ]);
}

// ── Service tile with touch glow ─────────────────────────────────────────────
class _ServiceTile extends StatefulWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  const _ServiceTile({required this.title, required this.icon, required this.onTap});
  @override
  State<_ServiceTile> createState() => _ServiceTileState();
}

class _ServiceTileState extends State<_ServiceTile> {
  bool _down = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: easeLux,
          transform: Matrix4.translationValues(0, _down ? -4 : 0, 0),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _down ? gold.withValues(alpha: .6) : line),
            gradient: RadialGradient(
              center: const Alignment(0, -1),
              radius: 1.1,
              colors: [gold.withValues(alpha: _down ? .22 : .08), const Color(0xFF272C36)],
            ),
            boxShadow: softShadow(_down ? .5 : .3),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              GoldIcon(widget.icon, size: 38),
              AnimatedSlide(
                duration: const Duration(milliseconds: 300),
                offset: Offset(_down ? .4 : 0, 0),
                child: const Icon(Icons.arrow_forward, color: gold, size: 16),
              ),
            ]),
            Text(widget.title, style: serif(16)),
          ]),
        ),
      );
}

// ── Directory row ────────────────────────────────────────────────────────────
class _DirRow extends StatelessWidget {
  final String title, sub;
  final IconData icon;
  final VoidCallback onTap;
  const _DirRow({required this.title, required this.sub, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        scale: .98,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(children: [
            GoldIcon(icon, size: 36),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: sans(14.5, c: Colors.white, w: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(sub, style: sans(12, c: dim)),
              ]),
            ),
            const Icon(Icons.chevron_right, color: gold, size: 20),
          ]),
        ),
      );
}

class _PortfolioCard extends StatelessWidget {
  final String name;
  const _PortfolioCard(this.name);

  String? get _assetPath {
    final slug = name.toLowerCase().replaceAll(' ', '');
    const map = {
      'cred': 'assets/img/portfolio/cred.webp',
      'lenskart': 'assets/img/portfolio/lenskart.webp',
      'meesho': 'assets/img/portfolio/meesho.webp',
      'spinny': 'assets/img/portfolio/spinny.webp',
      'unacademy': 'assets/img/portfolio/unacademy.webp',
      'urbancompany': 'assets/img/portfolio/urbancompany.webp',
      'physicswallah': 'assets/img/portfolio/physicswallah.webp',
      'bharatpe': 'assets/img/portfolio/bharatpe.webp',
      'zypp': 'assets/img/portfolio/zypp.webp',
    };
    return map[slug];
  }

  @override
  Widget build(BuildContext context) {
    final asset = _assetPath;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: line),
        gradient: RadialGradient(center: Alignment.topRight, radius: 1.2, colors: [gold.withValues(alpha: .14), const Color(0xFF272C36)]),
        boxShadow: softShadow(.4),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        if (asset != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              asset,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(gradient: goldGrad, borderRadius: BorderRadius.circular(12)),
                child: Text(name.substring(0, 1), style: serif(22, c: slate)),
              ),
            ),
          )
        else
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(gradient: goldGrad, borderRadius: BorderRadius.circular(12)),
            child: Text(name.substring(0, 1), style: serif(22, c: slate)),
          ),
        Text(name, style: serif(16), maxLines: 1, overflow: TextOverflow.ellipsis),
      ]),
    );
  }
}
