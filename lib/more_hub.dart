import 'package:flutter/material.dart';
import 'more.dart';
import 'ui.dart';
import 'website_pages.dart';

class MoreHubPage extends StatelessWidget {
  const MoreHubPage({super.key});

  static void _push(BuildContext context, Widget pageWidget) => Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 450),
          reverseTransitionDuration: const Duration(milliseconds: 350),
          pageBuilder: (_, __, ___) => pageWidget,
          transitionsBuilder: (_, a, __, child) {
            final c = CurvedAnimation(parent: a, curve: easeLux);
            return FadeTransition(
              opacity: c,
              child: SlideTransition(
                position: Tween<Offset>(begin: const Offset(0, .03), end: Offset.zero).animate(c),
                child: child,
              ),
            );
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    return page([
      Text('Explore DAN', style: serif(32)),
      const SizedBox(height: 4),
      const Text('Programs, mentorship, portfolio & syndicate portals.', style: TextStyle(color: muted, fontSize: 13)),
      const SizedBox(height: 18),

      // ── Featured Photo Showcase Carousel ──────────────────────────────────
      SizedBox(
        height: 172,
        child: ListView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          children: [
            _featureCard(
              context,
              title: '1-on-1 Strategy Meeting',
              sub: 'Online ₹999 · In-Person ₹4,999',
              badge: 'Calendly',
              image: 'assets/img/raushan-1.jpg',
              onTap: () => bookMeeting(context),
            ),
            const SizedBox(width: 12),
            _featureCard(
              context,
              title: 'Syndicate Portfolio',
              sub: '₹42.5 Cr+ Deployed · 38+ Startups',
              badge: '3.8x MOIC',
              image: 'assets/img/home/award.webp',
              onTap: () => _push(context, const PortfolioPage()),
            ),
            const SizedBox(width: 12),
            _featureCard(
              context,
              title: 'Flagship Demo Days',
              sub: 'IITD, DTU & Aerocity Pitch Days',
              badge: 'Events',
              image: 'assets/img/event/summit.webp',
              onTap: () => _push(context, const EventsPage()),
            ),
          ],
        ),
      ),

      // ── Bento Grid 1: Programs & Capital ──────────────────────────────────
      const Head('Programs & Capital', 'Invest, raise & accelerate'),
      _bentoRow(context, [
        (
          'Membership Plans',
          'Gold · Platinum · Elite',
          Icons.stars_outlined,
          'Razorpay',
          () => _push(context, Scaffold(appBar: danAppBar('Membership Plans'), body: const PlansPage())),
        ),
        (
          '1-on-1 Mentorship',
          'Webinar · 1:1 · Cohort',
          Icons.school_outlined,
          'From ₹999',
          () => _push(context, const MentorshipPage()),
        ),
      ]),
      const SizedBox(height: 12),
      _bentoRow(context, [
        (
          'Venture Services',
          '6 Founder Tracks',
          Icons.business_center_outlined,
          'Advisory',
          () => _push(context, const ServicesPage()),
        ),
        (
          'Syndicate Portfolio',
          '38+ Backed Ventures',
          Icons.pie_chart_outline,
          'Track Record',
          () => _push(context, const PortfolioPage()),
        ),
      ]),

      // ── Bento Grid 2: Community & Insights ────────────────────────────────
      const Head('Network & Insights', 'People, playbooks & events'),
      _bentoRow(context, [
        (
          'Network Members',
          'Investors & Founders',
          Icons.groups_outlined,
          'Directory',
          () => _push(context, Scaffold(appBar: danAppBar('Network Members'), body: const MembersPage())),
        ),
        (
          'Ecosystem Events',
          'Pitch Days & Mixers',
          Icons.event_available_outlined,
          'RSVP',
          () => _push(context, const EventsPage()),
        ),
      ]),
      const SizedBox(height: 12),
      _bentoRow(context, [
        (
          'Knowledge Hub',
          '5 Playbooks & Guides',
          Icons.menu_book_outlined,
          'Read',
          () => _push(context, const BlogsPage()),
        ),
        (
          'Channel Partners',
          'Referral & Attribution',
          Icons.handshake_outlined,
          'Partner',
          () => _push(context, const PartnerPage()),
        ),
      ]),

      // ── Bento Grid 3: Governance & Desk ───────────────────────────────────
      const Head('Desk & Governance', 'Institutional stewardship'),
      _bentoRow(context, [
        (
          'About DAN',
          'Mission & Leadership',
          Icons.info_outline,
          'Story',
          () => _push(context, const AboutPage()),
        ),
        (
          'Investor Relations',
          'MIS, SEBI & Tax',
          Icons.support_agent,
          'IR Desk',
          () => _push(context, const InvestorRelationsPage()),
        ),
      ]),
      const SizedBox(height: 12),
      _bentoRow(context, [
        (
          'Careers at DAN',
          'Join the Team',
          Icons.work_outline,
          'Hiring',
          () => _push(context, const CareersPage()),
        ),
        (
          'Contact & Legal',
          'Offices & SEBI Terms',
          Icons.gavel_outlined,
          'Support',
          () => _push(context, const ContactPage()),
        ),
      ]),
      const SizedBox(height: 12),
      Panel(
        onTap: () => _push(context, const LegalPage()),
        child: const Row(children: [
          GoldIcon(Icons.verified_user_outlined, size: 36),
          SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Legal, Privacy & SEBI SPV Disclosures', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              SizedBox(height: 2),
              Text('Accredited investor norms, risk disclosures & refund policy', style: TextStyle(color: muted, fontSize: 12)),
            ]),
          ),
          Icon(Icons.chevron_right, color: gold),
        ]),
      ),
    ]);
  }

  static Widget _featureCard(
    BuildContext context, {
    required String title,
    required String sub,
    required String badge,
    required String image,
    required VoidCallback onTap,
  }) =>
      Pressable(
        onTap: onTap,
        child: Container(
          width: 248,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: gold.withValues(alpha: .35)),
            boxShadow: softShadow(.4),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(fit: StackFit.expand, children: [
            Image.asset(image, fit: BoxFit.cover),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x3314171D), Color(0xEE14171D)],
                  stops: [.15, 1],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Tag(badge),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: serif(18)),
                  const SizedBox(height: 2),
                  Text(sub, style: const TextStyle(color: goldHi, fontSize: 11.5, fontWeight: FontWeight.w600)),
                ]),
              ]),
            ),
          ]),
        ),
      );

  static Widget _bentoRow(
    BuildContext context,
    List<(String title, String sub, IconData icon, String badge, VoidCallback onTap)> items,
  ) =>
      Row(children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            child: Pressable(
              onTap: items[i].$5,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: line),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2B303A), Color(0xFF232832)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: softShadow(.3),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    GoldIcon(items[i].$3, size: 34),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: gold.withValues(alpha: .14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          items[i].$4,
                          style: const TextStyle(color: gold, fontSize: 9.5, fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  Text(items[i].$1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Text(items[i].$2, style: const TextStyle(color: muted, fontSize: 11.5), maxLines: 1, overflow: TextOverflow.ellipsis),
                ]),
              ),
            ),
          ),
        ],
      ]);
}
