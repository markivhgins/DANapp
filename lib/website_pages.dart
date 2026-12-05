import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'ui.dart';
import 'more.dart';
import 'services/backend_service.dart';
import 'services/calendly_service.dart';
import 'services/razorpay_service.dart';
import 'main.dart';

// ── 1. ABOUT US PAGE (from about.html) ─────────────────────────────────────
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: danAppBar('About Us'),
      body: page([
        const PageHero('OPERATOR-LED SYNDICATE', 'Backing India\'s Most Resilient Startups.', sub: 'Delhi Angel Network unites 10,000+ investors, family offices, and seasoned operators to deploy high-conviction capital into pre-seed to Series A rounds.'),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.asset('assets/img/home/award.webp', height: 180, width: double.infinity, fit: BoxFit.cover),
        ),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: _statBox('10,000+', 'Active Investors')),
          const SizedBox(width: 10),
          Expanded(child: _statBox('₹45.2 Cr', 'Total Deployed')),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _statBox('42 Deals', 'Startups Funded')),
          const SizedBox(width: 10),
          Expanded(child: _statBox('3.4x', 'Average MOIC')),
        ]),
        const Head('The DAN advantage', 'Why founders & investors choose us'),
        _advantageTile(
          Icons.percent,
          '0% Platform Carry',
          'Unlike legacy platforms charging 15-20% carry on capital gains, DAN passes 100% of the upside directly to syndicate investors.',
        ),
        _advantageTile(
          Icons.account_balance,
          'SEBI Cat-I Regulated SPVs',
          'All funding rounds are administered through institutional Special Purpose Vehicles (SPVs) under SEBI Alternative Investment Fund rules.',
        ),
        _advantageTile(
          Icons.table_chart,
          'Single-Line Cap Table',
          'Founders receive a clean cap table with 1 institutional entry, protecting future equity rounds while accessing hundreds of strategic investors.',
        ),
        _advantageTile(
          Icons.flash_on,
          '14-Day Capital Wire Closures',
          'Automated escrow banking and digital SEBI compliance contracts allow us to complete syndication and wire funds in 14 days.',
        ),
        const Head('Leadership & Governance', 'Operator & investment desk'),
        _teamTile(
          'Raushan Kumar',
          'Managing Partner & Syndicate Lead',
          'Operator, investor, and founder advocate with 10+ years backing high-growth tech ventures across North India.',
          photoPath: 'assets/img/raushan-1.jpg',
        ),
        _teamTile(
          'Investment Committee Desk',
          'Due Diligence & Valuation Audit',
          'Senior technology architects, chartered accountants, and venture partners reviewing every company before community syndicate launch.',
          photoPath: 'assets/img/home/team.webp',
        ),
        const SizedBox(height: 16),
        Panel(
          glow: true,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Ready to partner with us?', style: serif(22)),
            const SizedBox(height: 6),
            const Text('Connect directly with our deal desk or schedule an advisory briefing.', style: TextStyle(color: muted)),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: GoldButton('Book Meeting', icon: Icons.calendar_month, onTap: () => bookMeeting(context)),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }

  static Widget _statBox(String val, String lbl) {
    // Split e.g. "₹45.2 Cr" / "10,000+" / "42 Deals" / "3.4x" into prefix · number · suffix
    final m = RegExp(r'^([^0-9]*)([0-9][0-9,]*(?:\.[0-9]+)?)(.*)$').firstMatch(val);
    final Widget value = m == null
        ? Text(val, style: serif(26, c: gold))
        : CountUp(
            double.parse(m.group(2)!.replaceAll(',', '')),
            prefix: m.group(1)!,
            suffix: m.group(3)!,
            decimals: m.group(2)!.contains('.') ? m.group(2)!.split('.')[1].length : 0,
            group: m.group(2)!.contains(','),
            style: serif(26, c: gold),
          );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: line),
        gradient: RadialGradient(center: Alignment.topRight, radius: 1.3, colors: [gold.withValues(alpha: .12), const Color(0xFF272C36)]),
        boxShadow: softShadow(.3),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        value,
        const SizedBox(height: 4),
        Text(lbl, style: sans(12)),
      ]),
    );
  }

  static Widget _advantageTile(IconData ic, String t, String d) => Panel(
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          GoldIcon(ic, size: 36),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 4),
              Text(d, style: const TextStyle(color: muted, fontSize: 12.5, height: 1.45)),
            ]),
          ),
        ]),
      );

  static Widget _teamTile(String name, String role, String bio, {String? photoPath}) => Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            if (photoPath != null)
              ClipOval(
                child: Image.asset(
                  photoPath,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => CircleAvatar(
                    radius: 24,
                    backgroundColor: gold.withValues(alpha: 0.18),
                    child: Text(name[0], style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 20)),
                  ),
                ),
              )
            else
              CircleAvatar(
                radius: 24,
                backgroundColor: gold.withValues(alpha: 0.18),
                child: Text(name[0], style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 20)),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(role, style: const TextStyle(color: gold, fontSize: 12)),
              ]),
            ),
          ]),
          const SizedBox(height: 10),
          Text(bio, style: const TextStyle(color: muted, fontSize: 13, height: 1.45)),
        ]),
      );
}

// ── 2. VENTURE SERVICES PAGE (from service.html) ───────────────────────────
class ServicesPage extends StatelessWidget {
  final String? initialTrack;
  const ServicesPage({super.key, this.initialTrack});

  static const services = [
    (
      'Syndicate Capital Raising',
      'End-to-end fundraising orchestration. We mobilize our 10,000+ angel network through high-conviction SPVs with 0% platform carry.',
      Icons.hub_outlined,
      ['14-Day Round Closures', 'Single-Line Cap Table', 'SEBI Cat-I SPVs', 'Curated Lead Memos']
    ),
    (
      'Due Diligence & Valuation Advisory',
      'Institutional IC diligence covering tech audits, unit economics, cap table health, and defensible venture valuation benchmarks.',
      Icons.verified_outlined,
      ['Tech Stack Audits', 'CAC & Payback Models', '409A / MCA Valuation', 'Cap Table Cleanup']
    ),
    (
      'Go-To-Market & Enterprise Intros',
      'Direct warm introductions to enterprise procurement heads, government bodies, and hospital networks across Delhi NCR.',
      Icons.rocket_launch_outlined,
      ['Enterprise Pilot Closures', 'Govt Grant Navigation', 'Channel Distribution', 'Cross-Border Expansion']
    ),
    (
      'Legal & MCA Compliance Desk',
      'Bulletproof SHA, term sheets, escrow accounts with Tier-1 banks, and full regulatory ROC filings handled seamlessly.',
      Icons.gavel_outlined,
      ['SHA & Term Sheets', 'Banking Escrow (HDFC/ICICI)', 'ROC / MCA Filings', 'IP & Trademark Strategy']
    ),
    (
      'Founder Pitch Deck Sprint',
      'Intensive 1-on-1 narrative crafting with seasoned venture partners to produce pitch materials that convert angel commitments.',
      Icons.slideshow_outlined,
      ['10-Slide Investor Deck', 'Data Room Assembly', '2-Min Video Pitch Script', 'Traction Benchmarking']
    ),
    (
      'Institutional Follow-On Access',
      'Assistance securing Series A and Series B institutional co-investors, micro-VCs, and cross-border strategic venture partners.',
      Icons.trending_up_outlined,
      ['Series A/B Warm Intros', 'Lead Investor Matching', 'Secondary Liquidity Ops', 'Pro-Rata Rights Management']
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: danAppBar('Venture Services'),
      body: page([
        const PageHero('VENTURE SERVICES DESK', 'Built for High-Growth Startups.', sub: 'Everything you need from pre-seed validation to Series A institutional expansion, powered by the DAN operator ecosystem.'),
        if (initialTrack != null) ...[
          Panel(
            glow: true,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.stars, color: gold, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pre-selected Advisory Track: $initialTrack',
                    style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ]),
              const SizedBox(height: 6),
              Text(
                'Personalized 1-on-1 consultation with the DAN operator desk configured for $initialTrack.',
                style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 12),
              GoldButton(
                'Book $initialTrack Advisory',
                icon: Icons.calendar_month,
                onTap: () => bookMeeting(context, initialType: initialTrack),
              ),
            ]),
          ),
          const SizedBox(height: 12),
        ],
        const Head('Core competencies', 'What we deliver'),
        for (final s in services)
          Panel(
            pad: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                GoldIcon(s.$3, size: 40),
                const SizedBox(width: 12),
                Expanded(child: Text(s.$1, style: serif(20))),
              ]),
              const SizedBox(height: 10),
              Text(s.$2, style: const TextStyle(color: muted, fontSize: 13, height: 1.45)),
              const SizedBox(height: 14),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final tag in s.$4)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(8), border: Border.all(color: line)),
                    child: Text(tag, style: const TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.w600)),
                  ),
              ]),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () => bookMeeting(context, initialType: s.$1),
                icon: const Icon(Icons.calendar_month, color: gold, size: 16),
                label: Text('Book ${s.$1} Advisory', style: const TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: gold),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  minimumSize: const Size.fromHeight(40),
                ),
              ),
            ]),
          ),
        const SizedBox(height: 16),
        Panel(
          glow: true,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Need tailored venture support?', style: serif(22)),
            const SizedBox(height: 6),
            const Text('Book a 30-minute diligence consultation with our operator desk.', style: TextStyle(color: muted)),
            const SizedBox(height: 14),
            GoldButton('Consult with Desk', onTap: () => bookMeeting(context)),
          ]),
        ),
      ]),
    );
  }
}

// ── 3. ECOSYSTEM EVENTS PAGE (from event.html & webinar.html) ──────────────
class EventsPage extends StatelessWidget {
  const EventsPage({super.key});

  static const events = [
    (
      'Delhi Technological University',
      'Past Campus Showcase · DTU E-Cell',
      'Our mentorship event at DTU aimed to empower students with the tools and knowledge necessary to turn innovative ideas into successful startups, featuring workshops on market research and customer acquisition.',
      'Completed Event',
      'DTU Campus, New Delhi',
      'assets/img/event/dtu-main.webp',
    ),
    (
      'Amity University Noida',
      'Past Incubation Showcase · Amity Innovation Incubator',
      'Brought together aspiring entrepreneurs and industry experts to explore idea validation, business strategy, and financial planning from concept to execution.',
      'Completed Event',
      'Amity University, Noida',
      'assets/img/event/amity-main.webp',
    ),
    (
      'IIT Delhi',
      'Past Pitch Day Alliance · IIT Delhi E-Cell',
      'Kicked off with a keynote by successful entrepreneurs on identifying market needs, product development, and leveraging technology to scale rapidly.',
      'Completed Event',
      'IIT Delhi Research Park',
      'assets/img/event/iitdelhi-main.webp',
    ),
    (
      'NASSCOM - 10,000 Startups',
      'Past Tech Ecosystem Cohort · NASSCOM CoE',
      'Brought together tech ecosystem leaders to discuss market entry strategies, B2B enterprise sales cycles, and fundraising with live founder traction reviews.',
      'Completed Event',
      'NASSCOM CoE, Gurugram',
      'assets/img/event/nasscom-main.webp',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: danAppBar('Ecosystem Events'),
      body: page([
        const PageHero('ECOSYSTEM HIGHLIGHTS', 'Campus Alliances & Past Showcases.', sub: 'Highlights from Delhi Angel Network\'s completed university cohorts, pitch clinics, and startup ecosystem gatherings across Delhi NCR.'),
        const Head('Past events', 'Completed showcases & cohorts'),
        for (final e in events)
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(e.$6, height: 150, width: double.infinity, fit: BoxFit.cover),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: Text(e.$1, style: serif(20))),
                Tag(e.$4),
              ]),
              const SizedBox(height: 4),
              Text(e.$2, style: const TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(e.$3, style: const TextStyle(color: muted, fontSize: 13, height: 1.45)),
              const SizedBox(height: 10),
              Row(children: [
                const Icon(Icons.location_on_outlined, color: muted, size: 16),
                const SizedBox(width: 6),
                Text(e.$5, style: const TextStyle(color: muted, fontSize: 12)),
              ]),
            ]),
          ),
      ]),
    );
  }
}

// ── 4. 1-ON-1 MENTORSHIP PAGE (from mentorship.html & mentorship-form.html) ──
class MentorshipPage extends StatelessWidget {
  const MentorshipPage({super.key});

  static const tracks = [
    ('Pitch Deck & Narrative', 'Transform complex tech into an urgent, high-conviction investment thesis.', Icons.slideshow),
    ('Unit Economics & GTM', 'Calibrate CAC, LTV payback, enterprise pricing, and B2B sales cycles.', Icons.trending_up),
    ('Fundraising & Syndicate Assembly', 'Targeting the right lead angels, structuring terms, and closing in 14 days.', Icons.account_balance),
    ('Tech Architecture & AI Moat', 'Validating scalable cloud architecture, IP patentability, and AI defensibility.', Icons.memory),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: danAppBar('1-on-1 Mentorship'),
      body: page([
        const PageHero('FOUNDER ADVISORY DESK', 'Guided by Operators Who Have Scaled.', sub: 'Get high-impact, private 45-minute sprint sessions with former unicorn founders, seed VCs, and technical architects.'),
        const Head('Advisory tracks', 'Where do you need support?'),
        for (final t in tracks)
          Panel(
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              GoldIcon(t.$3, size: 36),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.$1, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(t.$2, style: const TextStyle(color: muted, fontSize: 12.5, height: 1.45)),
                ]),
              ),
            ]),
          ),
        const Head('Mentorship & Webinar Plans', 'Select a program to enroll with Razorpay'),
        for (final plan in const [
          (
            'Startup Webinar (1-to-Many Webinar)',
            '₹999',
            'Live Group Masterclass',
            'Interactive startup fundamentals, validation Q&A, and investor readiness session.',
            false,
          ),
          (
            'Build Your Startup (1-to-1 Session on Upcoming Saturday)',
            '₹1,999',
            '1-to-1 Private Session · Upcoming Saturday',
            'Dedicated 1-hour consultation with Mr. Raushan Kumar on legal, setup & pitch strategy (upgradeable to full cohort).',
            true,
          ),
          (
            'Build Your Startup (4-Session Program on Next 4 Saturdays)',
            '₹19,999',
            '4-Week Intensive Cohort',
            'Complete 4-Saturday founder execution roadmap: validation, unit economics, GTM, and syndicate fundraising.',
            false,
          ),
        ])
          Panel(
            glow: plan.$5,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(plan.$1, style: serif(18))),
                if (plan.$5) const Tag('Popular'),
              ]),
              const SizedBox(height: 4),
              Text('${plan.$3} · ${plan.$2}', style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              Text(plan.$4, style: const TextStyle(color: muted, fontSize: 12.5, height: 1.4)),
              const SizedBox(height: 12),
              GoldButton('Enroll (${plan.$2})', icon: Icons.school_outlined, onTap: () => _showMentorshipModal(context, initialTrack: plan.$1)),
            ]),
          ),
      ]),
    );
  }

  static void _showMentorshipModal(BuildContext context, {String? initialTrack}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => _MentorshipModalSheet(initialTrack: initialTrack),
    );
  }
}

class _MentorshipModalSheet extends StatefulWidget {
  final String? initialTrack;
  const _MentorshipModalSheet({this.initialTrack});

  @override
  State<_MentorshipModalSheet> createState() => _MentorshipModalSheetState();
}

class _MentorshipModalSheetState extends State<_MentorshipModalSheet> {
  late String selectedTrack;
  late final TextEditingController nameCtrl;
  late final TextEditingController phoneCtrl;
  late final TextEditingController emailCtrl;
  late final TextEditingController companyCtrl;
  late final TextEditingController sectorCtrl;
  late final TextEditingController modelCtrl;
  late final TextEditingController revCtrl;
  late final TextEditingController webCtrl;
  late final TextEditingController whyCtrl;
  late final TextEditingController expCtrl;

  @override
  void initState() {
    super.initState();
    selectedTrack = widget.initialTrack ?? 'Build Your Startup (1-to-1 Session on Upcoming Saturday)';
    nameCtrl = TextEditingController(text: app.name);
    emailCtrl = TextEditingController(text: app.userEmail);
    phoneCtrl = TextEditingController(text: app.userPhone);
    companyCtrl = TextEditingController();
    sectorCtrl = TextEditingController();
    modelCtrl = TextEditingController(text: 'B2B SaaS');
    revCtrl = TextEditingController(text: 'Subscription');
    webCtrl = TextEditingController();
    whyCtrl = TextEditingController();
    expCtrl = TextEditingController();
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    emailCtrl.dispose();
    companyCtrl.dispose();
    sectorCtrl.dispose();
    modelCtrl.dispose();
    revCtrl.dispose();
    webCtrl.dispose();
    whyCtrl.dispose();
    expCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: gold),
              tooltip: 'Back',
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(width: 4),
            Expanded(child: Text('Mentorship Application', style: serif(22))),
            IconButton(icon: const Icon(Icons.close, color: muted), onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 4),
          const Text('Official Delhi Angel Network founder advisory onboarding.', style: TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 18),
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Founder Full Name')),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email Address'))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Mobile Number'))),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextField(controller: companyCtrl, decoration: const InputDecoration(labelText: 'Startup Name'))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: sectorCtrl, decoration: const InputDecoration(labelText: 'Sector (e.g. AI, FinTech)'))),
          ]),
          const SizedBox(height: 12),
          TextField(controller: webCtrl, decoration: const InputDecoration(labelText: 'Company Website (optional)')),
          const SizedBox(height: 12),
          TextField(controller: whyCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Problem & Motivation', hintText: 'What problem are you solving?')),
          const SizedBox(height: 12),
          TextField(controller: expCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Expectations from Mentors', hintText: 'Key questions or bottlenecks...')),
          const SizedBox(height: 14),
          const Text('SELECT ADVISORY PROGRAM', style: TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final p in const [
                ('1-to-1 Saturday (₹1,999)', 'Build Your Startup (1-to-1 Session on Upcoming Saturday)'),
                ('Webinar (₹999)', 'Startup Webinar (1-to-Many Webinar)'),
                ('4-Week Cohort (₹19,999)', 'Build Your Startup (4-Session Program on Next 4 Saturdays)'),
              ]) ...[
                ChoiceChip(
                  label: Text(p.$1),
                  selected: selectedTrack == p.$2,
                  selectedColor: gold,
                  backgroundColor: card,
                  side: const BorderSide(color: line),
                  labelStyle: TextStyle(color: selectedTrack == p.$2 ? ink : Colors.white, fontWeight: FontWeight.bold, fontSize: 11.5),
                  onSelected: (_) => setState(() => selectedTrack = p.$2),
                ),
                const SizedBox(width: 8),
              ],
            ]),
          ),
          const SizedBox(height: 20),
          GoldButton('Submit Application', icon: Icons.send, onTap: () async {
            if (nameCtrl.text.trim().isEmpty || emailCtrl.text.trim().isEmpty || phoneCtrl.text.trim().isEmpty) {
              danToast(context, 'Please fill in your name, email, and mobile number.', isSuccess: false);
              return;
            }
            final res = await BackendService.submitMentorshipApplication(
              fullName: nameCtrl.text.trim(),
              email: emailCtrl.text.trim(),
              phone: phoneCtrl.text.trim(),
              mentorshipProgram: selectedTrack,
              companyName: companyCtrl.text.trim().isEmpty ? 'N/A' : companyCtrl.text.trim(),
              businessSector: sectorCtrl.text.trim().isEmpty ? 'Tech' : sectorCtrl.text.trim(),
              businessModel: modelCtrl.text.trim(),
              revenueModel: revCtrl.text.trim(),
              companyWebsite: webCtrl.text.trim(),
              whyStart: whyCtrl.text.trim(),
              expectations: expCtrl.text.trim(),
            );
            if (!context.mounted) return;
            if (res['success'] == false) {
              danToast(context, res['error']?.toString() ?? 'Could not submit mentorship application.', isSuccess: false);
              return;
            }
            if (res['orderId'] != null) {
              final orderId = res['orderId'].toString();
              final keyId = (res['keyId']?.toString().isNotEmpty ?? false)
                  ? res['keyId'].toString()
                  : BackendService.razorpayKeyId;
              final amountPaise = (res['amount'] is int)
                  ? res['amount'] as int
                  : (selectedTrack.contains('Webinar')
                      ? 99900
                      : (selectedTrack.contains('4-Session') ? 1999900 : 199900));
              final rzp = await openRazorpayCheckout(
                keyId: keyId,
                amountPaise: amountPaise,
                currency: res['currency']?.toString() ?? 'INR',
                orderId: orderId,
                name: 'Delhi Angel Network',
                description: selectedTrack,
                prefillName: nameCtrl.text.trim(),
                prefillEmail: emailCtrl.text.trim(),
                prefillContact: phoneCtrl.text.trim(),
              );
              if (!context.mounted) return;
              if (rzp['success'] == true) {
                await BackendService.verifyMentorshipPayment(
                  paymentId: rzp['razorpay_payment_id']?.toString() ?? '',
                  orderId: rzp['razorpay_order_id']?.toString() ?? orderId,
                  signature: rzp['razorpay_signature']?.toString() ?? '',
                );
                if (!context.mounted) return;
                Navigator.pop(context);
                danToast(context, 'Mentorship payment verified! Opening Calendly scheduler...');
                await openCalendlyPopup(prefillName: nameCtrl.text.trim(), prefillEmail: emailCtrl.text.trim());
                return;
              } else {
                danToast(context, rzp['error']?.toString() ?? 'Payment cancelled.', isSuccess: false);
                return;
              }
            }
            Navigator.pop(context);
            if (res['bookingId'] != null) {
              danToast(context, 'Mentorship booking confirmed! ID: ${res['bookingId']}');
            } else {
              danToast(context, 'Mentorship application submitted! Our team will review within 24 hours.');
            }
          }),
        ]),
      ),
    );
  }
}

// ── 5. INVESTOR RELATIONS DESK (from investor-relations.html) ─────────────
class InvestorRelationsPage extends StatelessWidget {
  const InvestorRelationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: danAppBar('Investor Relations Desk'),
      body: page([
        const PageHero('INSTITUTIONAL & FAMILY OFFICE DESK', 'White-Glove Syndicate Governance.', sub: 'DAN Investor Relations oversees compliance, quarterly portfolio MIS, annual tax packets, and SEBI SPV reporting for all syndicate participants.'),
        const Head('Desk responsibilities', 'Institutional stewardship'),
        _irItem(Icons.pie_chart_outline, 'Quarterly Portfolio MIS', 'Audited revenue updates, burn rate tracking, and milestone achievements delivered every quarter.'),
        _irItem(Icons.verified_user_outlined, 'SEBI AIF & SPV Compliance', 'Full regulatory filing with ROC and SEBI, audited nominee structures, and transparent allotment records.'),
        _irItem(Icons.receipt_long_outlined, 'Form 64B / Section 115UB Statement of Income from Venture Capital SPV', 'Clean, consolidated tax schedules delivered annually for every portfolio investment.'),
        _irItem(Icons.swap_horiz_outlined, 'Secondary & Follow-On Rounds', 'Priority rights of first refusal (ROFR) and pro-rata participation management in downstream Series A/B rounds.'),
        const SizedBox(height: 20),
        Panel(
          glow: true,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Contact the IR Manager', style: serif(22)),
            const SizedBox(height: 6),
            const Text('syndicates@delhiangelnetwork.in\nDirect Helpline: +91 9220820207', style: TextStyle(color: muted, height: 1.5)),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: GoldButton('Request Portfolio Report', icon: Icons.mail_outline, onTap: () {
                  final invName = app.name.isNotEmpty ? app.name : 'Accredited Investor';
                  final invEmail = app.userEmail.isNotEmpty ? app.userEmail : 'investor@delhiangelnetwork.in';
                  final invPhone = app.userPhone.isNotEmpty ? app.userPhone : '+91 98100 00000';
                  BackendService.submitContactInquiry(
                    name: invName,
                    email: invEmail,
                    phone: invPhone,
                    subject: 'Portfolio Diligence Report Request',
                    message: 'Requested quarterly audited MIS portfolio diligence report for $invName ($invEmail, $invPhone).',
                  );
                  danToast(context, 'Portfolio diligence pack requested. Confirmation sent to $invEmail.');
                }),
              ),
              const SizedBox(width: 8),
              IconButton(
                style: IconButton.styleFrom(backgroundColor: ink, side: const BorderSide(color: line)),
                icon: const Icon(Icons.phone, color: gold),
                onPressed: () => BackendService.launchPhone(BackendService.officialPhone),
              ),
              const SizedBox(width: 8),
              IconButton(
                style: IconButton.styleFrom(backgroundColor: ink, side: const BorderSide(color: line)),
                icon: const Icon(Icons.email, color: gold),
                onPressed: () => BackendService.launchEmail('syndicates@delhiangelnetwork.in', subject: 'IR Inquiry'),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }

  static Widget _irItem(IconData ic, String t, String d) => Panel(
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          GoldIcon(ic, size: 36),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 4),
              Text(d, style: const TextStyle(color: muted, fontSize: 12.5, height: 1.45)),
            ]),
          ),
        ]),
      );
}

// ── 6. CHANNEL PARTNER NETWORK (from partner.html) ─────────────────────────
class PartnerPage extends StatelessWidget {
  const PartnerPage({super.key});

  static const partners = [
    ('IIT Delhi', 'Research & Innovation Park', 'Technical prototyping & deep-tech alumni pipeline.'),
    ('Delhi Technological University', 'DTU IIF Incubator', 'Hardware robotics, EV, and autonomous vehicle cohort.'),
    ('NASSCOM 10K Startups', 'Gurugram Hub', 'North India enterprise B2B SaaS acceleration pipeline.'),
    ('Amity University', 'Incubation & Entrepreneurship Cell', 'HealthTech, bio-sciences, and consumer brands network.'),
    ('TiE Delhi-NCR', 'Charter Member Syndicate', 'Joint angel co-investment syndicates and mentorship clinics.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: danAppBar('Campus & Ecosystem Partners'),
      body: page([
        const PageHero('ECOSYSTEM PIPELINE', 'Sourced at the Premier Hubs.', sub: 'Delhi Angel Network partners directly with academic incubation centers, enterprise accelerators, and government seed funds across North India.'),
        const SizedBox(height: 16),
        Panel(
          glow: true,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Become an Official Channel Partner', style: serif(22)),
            const SizedBox(height: 6),
            const Text(
              'Refer founders pitching for funding or high-net-worth angels. Receive your dedicated partner tracking code and direct allocation participation.',
              style: TextStyle(color: muted, fontSize: 13, height: 1.45),
            ),
            const SizedBox(height: 14),
            GoldButton('Apply for Partner ID', icon: Icons.handshake_outlined, onTap: () => _showPartnerModal(context)),
          ]),
        ),
        const Head('Affiliated institutions', 'Where our deal flow originates'),
        for (final p in partners)
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.school_outlined, color: gold, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(p.$1, style: serif(19))),
              ]),
              const SizedBox(height: 4),
              Text(p.$2, style: const TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(p.$3, style: const TextStyle(color: muted, fontSize: 12.5)),
            ]),
          ),
      ]),
    );
  }

  static void _showPartnerModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => const _PartnerModalSheet(),
    );
  }
}

class _PartnerModalSheet extends StatefulWidget {
  const _PartnerModalSheet();

  @override
  State<_PartnerModalSheet> createState() => _PartnerModalSheetState();
}

class _PartnerModalSheetState extends State<_PartnerModalSheet> {
  late final TextEditingController nameCtrl;
  late final TextEditingController phoneCtrl;
  late final TextEditingController emailCtrl;
  late final TextEditingController panCtrl;
  late final TextEditingController cityCtrl;
  late final TextEditingController profCtrl;
  late final TextEditingController codeCtrl;
  late final TextEditingController msgCtrl;
  String focus = 'Both Founders & Investors';

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: app.name);
    emailCtrl = TextEditingController(text: app.userEmail);
    phoneCtrl = TextEditingController(text: app.userPhone);
    panCtrl = TextEditingController();
    cityCtrl = TextEditingController(text: 'Delhi NCR');
    profCtrl = TextEditingController(text: 'Investment Consultant');
    codeCtrl = TextEditingController();
    msgCtrl = TextEditingController();
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    emailCtrl.dispose();
    panCtrl.dispose();
    cityCtrl.dispose();
    profCtrl.dispose();
    codeCtrl.dispose();
    msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: gold),
              tooltip: 'Back',
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(width: 4),
            Expanded(child: Text('Channel Partner Application', style: serif(20))),
            IconButton(icon: const Icon(Icons.close, color: muted), onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 4),
          const Text('Join the official DAN referral and attribution network.', style: TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 16),
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Legal Name')),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email Address'))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Mobile Number'))),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextField(controller: panCtrl, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: 'PAN Number (e.g. ABCDE1234F)'))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: cityCtrl, decoration: const InputDecoration(labelText: 'City'))),
          ]),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(12), border: Border.all(color: line)),
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.shield_outlined, color: gold, size: 16),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'DPDP Act 2023 Compliance Notice: Permanent Account Number (PAN) is collected solely for mandatory SEBI KYC verification and TDS compliance under the Income Tax Act, 1961. Data is encrypted and processed in accordance with the Digital Personal Data Protection Act, 2023.',
                  style: TextStyle(color: muted, fontSize: 11, height: 1.4),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: focus,
            dropdownColor: card,
            decoration: const InputDecoration(labelText: 'Referral Focus'),
            items: ['Founders Pitching for Funding', 'Accredited Angel Investors', 'Both Founders & Investors']
                .map((f) => DropdownMenuItem(value: f, child: Text(f, style: const TextStyle(fontSize: 13))))
                .toList(),
            onChanged: (v) => setState(() => focus = v ?? focus),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: codeCtrl,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(labelText: 'Desired Custom Partner Code (Optional)', hintText: 'e.g. VIKRAM-DAN'),
          ),
          const SizedBox(height: 12),
          TextField(controller: msgCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Network & Reach Summary')),
          const SizedBox(height: 20),
          GoldButton('Submit Partner Application', icon: Icons.check_circle_outline, onTap: () async {
            if (nameCtrl.text.trim().isEmpty || emailCtrl.text.trim().isEmpty || phoneCtrl.text.trim().isEmpty) {
              danToast(context, 'Please enter your full name, email, and phone number.', isSuccess: false);
              return;
            }
            final pan = panCtrl.text.trim().toUpperCase();
            final panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');
            if (!panRegex.hasMatch(pan)) {
              danToast(context, 'Please enter a valid 10-character PAN (e.g. ABCDE1234F).', isSuccess: false);
              return;
            }
            final res = await BackendService.submitPartnerApplication(
              fullName: nameCtrl.text.trim(),
              email: emailCtrl.text.trim(),
              phone: phoneCtrl.text.trim(),
              panNumber: pan,
              city: cityCtrl.text.trim(),
              profession: profCtrl.text.trim(),
              referralFocus: focus,
              customCode: codeCtrl.text.trim().toUpperCase(),
              message: msgCtrl.text.trim(),
            );
            if (!context.mounted) return;
            final assignedCode = (res['partnerCode'] != null && res['partnerCode'].toString().isNotEmpty)
                ? res['partnerCode'].toString()
                : (codeCtrl.text.trim().isNotEmpty ? codeCtrl.text.trim().toUpperCase() : 'DAN-PTR-1088');
            final applicantName = nameCtrl.text.trim();
            Navigator.pop(context);
            _showPartnerSuccess(context, applicantName, assignedCode);
          }),
        ]),
      ),
    );
  }

  static void _showPartnerSuccess(BuildContext context, String name, String code) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: line)),
        title: Text('Partner Account Activated', style: serif(22, c: gold)),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Welcome to the network, $name!', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const Text('Your Official Partner Reference ID:', style: TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(10), border: Border.all(color: gold)),
            child: Text(code, style: const TextStyle(color: gold, fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 16)),
          ),
          const SizedBox(height: 12),
          const Text('Tracking Link for Founders:', style: TextStyle(color: muted, fontSize: 12)),
          Text('https://delhiangelnetwork.in/apply?ref=$code', style: const TextStyle(color: Colors.white, fontSize: 12)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Done', style: TextStyle(color: gold))),
        ],
      ),
    );
  }
}

// ── 7. KNOWLEDGE HUB / BLOGS (from blogs.html) ──────────────────────────────
class BlogsPage extends StatefulWidget {
  const BlogsPage({super.key});

  @override
  State<BlogsPage> createState() => _BlogsPageState();
}

class _BlogsPageState extends State<BlogsPage> {
  String selectedCat = 'All';

  static const categories = ['All', 'Syndicates', 'Pitching', 'Valuation', 'Grants'];

  static const articles = [
    (
      'Angel Syndicates vs VC: Why Angels Keep 100% Upside',
      'Syndicate Mechanics · 6 min read',
      'Traditional venture capital funds charge 20% performance carry on every exit. In this deep dive, we explore how operator-led syndicates like DAN operate under SEBI Cat-I SPVs with 0% platform carry, allowing angel investors to retain 100% of capital gains while founders benefit from a clean, single-line cap table.\n\nKey Takeaways:\n1. Single-Line Cap Table eliminates messy shareholder resolutions.\n2. 0% Carry gives syndicate angels institutional-grade returns.\n3. Cheque sizes from ₹10L - ₹50L empower angel operators to diversify across 10-15 startups annually.',
      'Syndicates',
    ),
    (
      'Pitch Deck Masterclass: 10 Slides That Convert Fast',
      'Founder Playbook · 8 min read',
      'Over 90% of pitch decks fail not because the tech isn\'t innovative, but because founders fail to answer the three core questions investors ask: Why now? What is your distribution moat? How does ₹1 invested generate ₹10 in enterprise valuation?\n\nThe 10 Core Slides:\n1. Elevator Hook & Problem\n2. The Unfair Advantage (Moat)\n3. Solution & Demo\n4. TAM & Addressable ICP\n5. Traction & CAC/LTV Payback\n6. Business Model\n7. Competition Landscape\n8. Team & Relevant Track Record\n9. The Ask & Milestone Timeline\n10. Vision & Exit Horizons',
      'Pitching',
    ),
    (
      'Top 7 Pitching Mistakes Founders Make (And How to Fix Them)',
      'Pitch Playbook · 6 min read',
      'After reviewing over 5,000+ pitch submissions at Delhi Angel Network, we analyzed the top seven reasons high-potential founders get rejected by angel syndicates:\n\n1. Inflated Unrealistic Pre-Revenue Valuations: Asking for ₹40Cr valuation with ₹0 revenue immediately alienates institutional angels.\n2. Lack of Clear ICP (Ideal Customer Profile): Trying to sell to everyone means selling to no one.\n3. Zero Moat or Distribution Advantage: Having cool software isn\'t a business; customer acquisition economics are.\n4. Ignoring Unit Economics: Subsidizing growth with venture capital without a visible path to positive gross margins.\n5. Over-complicating the Deck: Keep pitch decks to 10-12 focused slides.\n6. Defensiveness in Diligence Q&A: Treat investor skepticism as collaborative problem solving.\n7. Unclear Capital Allocation: Saying "marketing and hiring" without specific milestone timelines.',
      'Pitching',
    ),
    (
      'Startup Valuation in India: Multiples & Metrics for Seed Rounds',
      'Valuation Advisory · 7 min read',
      'Valuing pre-revenue or early-revenue tech companies requires balancing market sentiment with realistic DCF and scorecard methodologies. We look at typical North India valuation benchmarks across FinTech, B2B SaaS, and AI startups in 2026.\n\nSummary:\n- Pre-seed rounds typically close between ₹8Cr - ₹15Cr post-money.\n- Seed rounds with early enterprise traction benchmark at ₹25Cr - ₹45Cr.\n- Convertible notes and CCPS remain the preferred instrument for Indian angel syndicates.',
      'Valuation',
    ),
    (
      'Government Grants & SIDBI Seed Capital for Delhi NCR Founders',
      'Non-Dilutive Capital · 5 min read',
      'From Startup India Seed Fund Scheme (SISFS) to DPIIT tax exemptions and BIRAC biotechnology grants, Indian founders have access to over ₹1,000 Cr in non-dilutive capital. Here is your step-by-step roadmap to apply without broker fees.',
      'Grants',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = selectedCat == 'All'
        ? articles
        : articles.where((a) => a.$4 == selectedCat).toList();

    return Scaffold(
      appBar: danAppBar('Knowledge Hub & Playbooks'),
      body: page([
        const PageHero('VENTURE PLAYBOOKS & EDITORIALS', 'Insider Intelligence for Angels & Founders.', sub: 'Deep research, regulatory walkthroughs, and practical operator frameworks published by the Delhi Angel Network desk.'),
        const Head('Featured articles', 'Filter by category'),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final cat in categories) ...[
              ChoiceChip(
                label: Text(cat),
                selected: selectedCat == cat,
                selectedColor: gold,
                backgroundColor: card,
                side: const BorderSide(color: line),
                labelStyle: TextStyle(
                  color: selectedCat == cat ? ink : Colors.white,
                  fontWeight: selectedCat == cat ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
                onSelected: (_) => setState(() => selectedCat = cat),
              ),
              const SizedBox(width: 8),
            ],
          ]),
        ),
        const SizedBox(height: 12),
        for (final a in filtered)
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a.$1, style: serif(20)),
              const SizedBox(height: 4),
              Text(a.$2, style: const TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Text(
                a.$3.split('\n\n').first,
                style: const TextStyle(color: muted, fontSize: 13, height: 1.45),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () => _openArticleModal(context, a.$1, a.$3),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('Read Full Article', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 13)),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward, color: gold, size: 14),
                ]),
              ),
            ]),
          ),
      ]),
    );
  }

  static void _openArticleModal(BuildContext context, String title, String body) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.85,
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Tag('EDITORIAL PLAYBOOK'),
            IconButton(icon: const Icon(Icons.close, color: muted), onPressed: () => Navigator.pop(ctx)),
          ]),
          const SizedBox(height: 12),
          Text(title, style: serif(24)),
          const Divider(color: line, height: 28),
          Expanded(
            child: SingleChildScrollView(
              child: Text(body, style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.65)),
            ),
          ),
          const SizedBox(height: 10),
          GoldButton('Share Article', icon: Icons.share_outlined, onTap: () async {
            final slug = title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');
            await Clipboard.setData(ClipboardData(text: 'https://delhiangelnetwork.in/blogs/$slug'));
            if (context.mounted) {
              Navigator.pop(ctx);
              danToast(context, 'Article link copied to clipboard!');
            }
          }),
        ]),
      ),
    );
  }
}

// ── 8. CONTACT US & SECRETARIAT (from contact.html) ────────────────────────
class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  late final TextEditingController nameCtrl;
  late final TextEditingController emailCtrl;
  late final TextEditingController phoneCtrl;
  late final TextEditingController msgCtrl;
  String subject = 'General Inquiry';
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: app.name);
    emailCtrl = TextEditingController(text: app.userEmail);
    phoneCtrl = TextEditingController(text: app.userPhone);
    msgCtrl = TextEditingController();
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: danAppBar('Contact Us'),
      body: page([
        const PageHero('DAN SECRETARIAT', 'Get in Touch with the Deal Desk.', sub: 'Whether you are looking to syndicate a round, join as an accredited angel, or explore institutional partnerships, our team is ready.'),
        const Head('Secretariat locations', 'Delhi NCR Offices'),
        _officeTile(
          'Headquarters',
          'Metroplex East Tower, Office No. 147, Laxmi Nagar, New Delhi 110092',
          'Mon - Fri · 10:00 AM - 06:30 PM',
        ),
        _officeTile(
          'Executive Desk',
          'Aerocity Worldmark & Vasant Kunj, New Delhi 110037',
          'By Prior Appointment',
        ),
        const Head('Direct communication', 'One-tap communication'),
        Panel(
          child: Column(children: [
            InkWell(
              onTap: () => BackendService.launchPhone(BackendService.officialPhone),
              child: _contactRow(Icons.phone_outlined, 'Helpline (Tap to Call)', '+91 9220820207'),
            ),
            const Divider(color: line, height: 20),
            InkWell(
              onTap: () => BackendService.launchEmail('contact@delhiangelnetwork.in', subject: 'General Desk Inquiry'),
              child: _contactRow(Icons.mail_outline, 'General Desk (Tap to Mail)', 'contact@delhiangelnetwork.in'),
            ),
            const Divider(color: line, height: 20),
            InkWell(
              onTap: () => BackendService.launchEmail('syndicates@delhiangelnetwork.in', subject: 'Syndicate Inquiry'),
              child: _contactRow(Icons.account_balance_outlined, 'Syndicates & SPVs', 'syndicates@delhiangelnetwork.in'),
            ),
          ]),
        ),
        const Head('Send a message', 'Direct desk inquiry'),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Your Name')),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email Address'))),
              const SizedBox(width: 10),
              Expanded(child: TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Contact Phone'))),
            ]),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: subject,
              dropdownColor: card,
              decoration: const InputDecoration(labelText: 'Subject'),
              items: ['General Inquiry', 'Founder Pitching for Round', 'Angel Syndicate Onboarding', 'Institutional Partnership']
                  .map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13))))
                  .toList(),
              onChanged: (v) => setState(() => subject = v ?? subject),
            ),
            const SizedBox(height: 12),
            TextField(controller: msgCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'How can we help?')),
            const SizedBox(height: 18),
            GoldButton(
              isSubmitting ? 'Sending...' : 'Send Message to Desk',
              icon: isSubmitting ? Icons.hourglass_top : Icons.send,
              onTap: isSubmitting
                  ? () {}
                  : () async {
                      if (nameCtrl.text.trim().isEmpty || emailCtrl.text.trim().isEmpty || phoneCtrl.text.trim().isEmpty) {
                        danToast(context, 'Please provide your name, email, and phone number.', isSuccess: false);
                        return;
                      }
                      setState(() => isSubmitting = true);
                      await BackendService.submitContactInquiry(
                        name: nameCtrl.text.trim(),
                        email: emailCtrl.text.trim(),
                        phone: phoneCtrl.text.trim(),
                        subject: subject,
                        message: msgCtrl.text.trim(),
                      );
                      if (!context.mounted) return;
                      setState(() => isSubmitting = false);
                      danToast(context, 'Message sent to DAN Secretariat. We will respond within 24 hours.');
                      msgCtrl.clear();
                    },
            ),
          ]),
        ),
      ]),
    );
  }

  static Widget _officeTile(String title, String addr, String hours) => Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.business, color: gold, size: 18),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ]),
          const SizedBox(height: 6),
          Text(addr, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4)),
          const SizedBox(height: 4),
          Text('Hours: $hours', style: const TextStyle(color: muted, fontSize: 12)),
        ]),
      );

  static Widget _contactRow(IconData ic, String label, String val) => Row(children: [
        Icon(ic, color: gold, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: muted, fontSize: 11)),
            Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
          ]),
        ),
        const Icon(Icons.arrow_forward_ios, color: muted, size: 12),
      ]);
}

// ── 9. LEGAL, TERMS & SEBI COMPLIANCE (from terms.html & privacy-policy.html)
class LegalPage extends StatelessWidget {
  const LegalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: danAppBar('Legal & Compliance'),
      body: page([
        const PageHero('REGULATORY FRAMEWORK', 'SEBI Guidelines & Risk Disclosures.', sub: 'Delhi Angel Network operates in strict compliance with SEBI Alternative Investment Fund regulations governing angel syndicate SPVs in India.'),
        const Head('Regulatory policies', 'Compliance & disclosures'),
        _policyCard(
          'SEBI Accredited Investor Definition',
          'Investors must meet SEBI regulatory eligibility: net worth of at least ₹2 Crores (excluding primary residence) or gross annual income of at least ₹25 Lakhs.',
        ),
        _policyCard(
          'Investment Risk Warning',
          'Early-stage startup investing involves high financial risk, including potential illiquidity and total loss of capital. Members should invest only risk-capital.',
        ),
        _policyCard(
          'Terms of Service & Confidentiality',
          'All pitch decks, financial models, and diligence discussions accessed through the DAN platform are subject to strict non-disclosure obligations.',
        ),
        _policyCard(
          'Refund & Cancellation Policy',
          'Executive membership fees cover syndicate administration and vetting. SPV capital commitments are non-refundable once the escrow round closes.',
        ),
      ]),
    );
  }

  static Widget _policyCard(String title, String body) => Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(color: muted, fontSize: 13, height: 1.45)),
        ]),
      );
}

// ── 10. CAREERS AT DAN (from career.html) ──────────────────────────────────
class CareersPage extends StatelessWidget {
  const CareersPage({super.key});

  static const jobs = [
    ('Investment Associate', 'Deal Sourcing & Diligence', 'Full-Time · New Delhi (Aerocity)', 'Evaluate startup applications, lead technical and financial diligence audits, and build syndicate investment memos.'),
    ('Syndicate Operations Manager', 'SPV & Banking Desk', 'Full-Time · New Delhi', 'Manage SEBI Cat-I SPV formation, coordinate with escrow banking partners (HDFC/ICICI), and oversee 14-day wire closures.'),
    ('Community & Ecosystem Lead', 'Campus & Founder Relations', 'Full-Time · Gurugram / Delhi', 'Manage partnerships with IIT Delhi, DTU, NASSCOM, and organize demo days and founder pitch clinics.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: danAppBar('Careers at DAN'),
      body: page([
        const PageHero('JOIN THE TEAM', 'Build India\'s Leading Syndicate.', sub: 'Join an operator-first team mobilizing smart capital into the next generation of Indian unicorns.'),
        const Head('Open roles', 'Available positions'),
        for (final j in jobs)
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(j.$1, style: serif(20)),
              const SizedBox(height: 2),
              Text('${j.$2} · ${j.$3}', style: const TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(j.$4, style: const TextStyle(color: muted, fontSize: 13, height: 1.45)),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: GoldButton('Apply for Position', onTap: () => _showCareerModal(context, j.$1)),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  icon: const Icon(Icons.email_outlined, color: gold, size: 16),
                  label: const Text('Email CV', style: TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: gold),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => BackendService.launchEmail('careers@delhiangelnetwork.in', subject: 'Application for ${j.$1}'),
                ),
              ]),
            ]),
          ),
      ]),
    );
  }

  static void _showCareerModal(BuildContext context, String position) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => _CareerModalSheet(position: position),
    );
  }
}

class _CareerModalSheet extends StatefulWidget {
  final String position;
  const _CareerModalSheet({required this.position});

  @override
  State<_CareerModalSheet> createState() => _CareerModalSheetState();
}

class _CareerModalSheetState extends State<_CareerModalSheet> {
  late final TextEditingController nameCtrl;
  late final TextEditingController emailCtrl;
  late final TextEditingController phoneCtrl;
  late final TextEditingController expCtrl;
  late final TextEditingController portCtrl;
  late final TextEditingController noteCtrl;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: app.name);
    emailCtrl = TextEditingController(text: app.userEmail);
    phoneCtrl = TextEditingController(text: app.userPhone);
    expCtrl = TextEditingController(text: '3 years');
    portCtrl = TextEditingController();
    noteCtrl = TextEditingController();
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    expCtrl.dispose();
    portCtrl.dispose();
    noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: gold),
              tooltip: 'Back',
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(width: 4),
            Expanded(child: Text('Apply: ${widget.position}', style: serif(20))),
            IconButton(icon: const Icon(Icons.close, color: muted), onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 4),
          const Text('Submit your credentials directly to the DAN Investment Committee.', style: TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 16),
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email Address'))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Mobile Number'))),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextField(controller: expCtrl, decoration: const InputDecoration(labelText: 'Experience (Years)'))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: portCtrl, decoration: const InputDecoration(labelText: 'LinkedIn / Portfolio URL'))),
          ]),
          const SizedBox(height: 12),
          TextField(controller: noteCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Why do you want to join DAN?')),
          const SizedBox(height: 20),
          GoldButton('Submit Application', icon: Icons.send, onTap: () async {
            if (nameCtrl.text.trim().isEmpty || emailCtrl.text.trim().isEmpty || phoneCtrl.text.trim().isEmpty) {
              danToast(context, 'Please fill in your name, email, and contact number.', isSuccess: false);
              return;
            }
            final res = await BackendService.submitCareerApplication(
              fullName: nameCtrl.text.trim(),
              email: emailCtrl.text.trim(),
              phone: phoneCtrl.text.trim(),
              position: widget.position,
              experience: expCtrl.text.trim(),
              portfolioUrl: portCtrl.text.trim(),
              coverLetter: noteCtrl.text.trim(),
            );
            if (!context.mounted) return;
            Navigator.pop(context);
            if (res['success'] == false) {
              danToast(context, res['error']?.toString() ?? 'Submission failed.', isSuccess: false);
            } else {
              danToast(context, 'Application for ${widget.position} submitted! The recruitment team will reach out.');
            }
          }),
        ]),
      ),
    );
  }
}

// ── 11. PORTFOLIO PAGE (Full syndicate portfolio directory) ─────────────────
class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key});

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  String selectedSector = 'All';

  static const sectors = ['All', 'FinTech', 'Consumer Tech', 'HealthTech', 'AI & DeepTech', 'CleanTech', 'EdTech'];

  static const portfolioStartups = [
    (
      'CRED',
      'FinTech & Rewards',
      'High-trust community of creditworthy individuals unlocking financial products.',
      'Valuation: \$6.4B · Backed with Peak XV, Tiger Global',
      'Unicorn',
      'FinTech',
    ),
    (
      'Lenskart',
      'Omnichannel Retail',
      'India\'s revolutionary eyewear ecosystem redefining optical retail & manufacturing.',
      'Valuation: \$5B+ · Backed with SoftBank, Temasek',
      'Unicorn',
      'Consumer Tech',
    ),
    (
      'Meesho',
      'Social Commerce',
      'Democratizing internet commerce for small businesses & resellers across Tier 2-4 India.',
      'Valuation: \$4.9B · Backed with Prosus, Elevation',
      'Unicorn',
      'Consumer Tech',
    ),
    (
      'Spinny',
      'Used Auto Tech',
      'End-to-end full-stack used car buying platform reguaranteeing quality and trust.',
      'Valuation: \$1.8B · Backed with General Catalyst',
      'Unicorn',
      'Consumer Tech',
    ),
    (
      'PhysicsWallah',
      'EdTech & Test Prep',
      'Affordable, high-impact education platform empowering millions of Bharat learners.',
      'Valuation: \$2.8B · Backed with WestBridge, GSV',
      'Unicorn',
      'EdTech',
    ),
    (
      'Urban Company',
      'Home Services',
      'Asia\'s largest at-home services marketplace delivering beauty, cleaning, and repairs.',
      'Valuation: \$2.8B · Backed with Accel, Vy Capital',
      'Unicorn',
      'Consumer Tech',
    ),
    (
      'BharatPe',
      'FinTech & Merchant UPI',
      'QR code payments and lending ecosystem powering over 10 million offline merchants.',
      'Valuation: \$2.9B · Backed with Insight Partners, Peak XV',
      'Unicorn',
      'FinTech',
    ),
    (
      'Zypp Electric',
      'CleanTech & EV Logistics',
      'Last-mile EV-as-a-Service fleet transforming quick-commerce and delivery emissions.',
      'Series C · Backed with Gogoro, 9Unicorns',
      'Growth',
      'CleanTech',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = selectedSector == 'All'
        ? portfolioStartups
        : portfolioStartups.where((s) => s.$6 == selectedSector).toList();

    return Scaffold(
      appBar: danAppBar('Syndicate Portfolio'),
      body: page([
        const PageHero(
          'PROVEN TRACK RECORD',
          'Backing High-Velocity Founders.',
          sub: 'Delhi Angel Network has deployed over ₹42.5 Crores into 38+ transformative startups across India with top-tier institutional co-investors.',
        ),
        const Head('Capital deployed metrics', 'Audited network track record'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: line),
            color: Colors.white.withValues(alpha: .03),
            boxShadow: softShadow(.3),
          ),
          child: Column(children: [
            _metricRow('Total Capital Deployed', '₹42.5 Cr+'),
            const Divider(color: line, height: 20),
            _metricRow('Startups Backed', '38+ Ventures'),
            const Divider(color: line, height: 20),
            _metricRow('Average Unrealized MOIC', '3.8x'),
            const Divider(color: line, height: 20),
            _metricRow('Founder Carry Fee', '0% Carry'),
          ]),
        ),
        const SizedBox(height: 18),
        const Head('Portfolio companies', 'Filter by sector'),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final sec in sectors) ...[
              ChoiceChip(
                label: Text(sec),
                selected: selectedSector == sec,
                selectedColor: gold,
                backgroundColor: card,
                side: const BorderSide(color: line),
                labelStyle: TextStyle(
                  color: selectedSector == sec ? ink : Colors.white,
                  fontWeight: selectedSector == sec ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
                onSelected: (_) => setState(() => selectedSector = sec),
              ),
              const SizedBox(width: 8),
            ],
          ]),
        ),
        const SizedBox(height: 14),
        for (final s in filtered)
          Panel(
            glow: s.$5 == 'Active SPV',
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Builder(builder: (_) {
                  final slug = s.$1.toLowerCase().replaceAll(' ', '');
                  final known = {'cred', 'lenskart', 'meesho', 'spinny', 'unacademy', 'urbancompany', 'physicswallah', 'bharatpe'};
                  final assetSlug = s.$1.startsWith('Zypp') ? 'zypp' : slug;
                  if (known.contains(assetSlug) || assetSlug == 'zypp') {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/img/portfolio/$assetSlug.webp',
                        width: 42,
                        height: 42,
                        fit: BoxFit.cover,
                      ),
                    );
                  }
                  return Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(gradient: goldGrad, borderRadius: BorderRadius.circular(10)),
                    child: Text(s.$1.substring(0, 1), style: serif(18, c: slate)),
                  );
                }),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.$1, style: serif(20)),
                    Text(s.$2, style: const TextStyle(color: gold, fontSize: 11.5, fontWeight: FontWeight.w600)),
                  ]),
                ),
                Tag(s.$5),
              ]),
              const SizedBox(height: 10),
              Text(s.$3, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.45)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(8), border: Border.all(color: line)),
                child: Text(s.$4, style: const TextStyle(color: muted, fontSize: 11)),
              ),
            ]),
          ),
      ]),
    );
  }

  static Widget _metricRow(String title, String val) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: muted, fontSize: 13)),
          Text(val, style: serif(18, c: gold)),
        ],
      );
}

void showLegalComplianceSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(ctx).padding.bottom + 24),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: line, borderRadius: BorderRadius.circular(4)))),
          const SizedBox(height: 14),
          Row(children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: gold, size: 22),
              tooltip: 'Back',
              onPressed: () => Navigator.pop(ctx),
            ),
            Expanded(child: Text('Privacy, Terms & Compliance', style: serif(22))),
          ]),
          const SizedBox(height: 12),
          const Text('1. Privacy Policy & DPDP Act 2023', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 4),
          const Text(
            'Delhi Angel Network (DAN) collects your name, email, phone number, and optional KYC/pitch documents strictly for syndicate onboarding, deal-desk diligence, and session scheduling. Data is stored in Firebase (Google Cloud) and DAN Google Workspace under DPDP Act 2023 safeguards. We never sell user data to third parties.',
            style: TextStyle(color: muted, fontSize: 12.5, height: 1.45),
          ),
          const SizedBox(height: 12),
          const Text('2. SEBI AIF & Investment Risk Disclaimer', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 4),
          const Text(
            'Early-stage startup investing carries high risk and illiquidity. Content on DAN is intended for accredited/qualified investors and does not constitute public solicitation or guaranteed financial returns.',
            style: TextStyle(color: muted, fontSize: 12.5, height: 1.45),
          ),
          const SizedBox(height: 12),
          const Text('3. Account Deletion & Moderation', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 4),
          const Text(
            'You can permanently delete your account and associated profile data anytime from Profile → Delete Account, or by emailing contact@delhiangelnetwork.in. Community posts can be reported or authors blocked directly from any post menu.',
            style: TextStyle(color: muted, fontSize: 12.5, height: 1.45),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => BackendService.openUrl('https://delhiangelnetwork.in/privacy-policy.html'),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: gold),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Open Privacy Policy', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 12.5)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                onPressed: () => BackendService.launchEmail('contact@delhiangelnetwork.in', subject: 'DAN Privacy / Support Inquiry'),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: line),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Contact Desk', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12.5)),
              ),
            ),
          ]),
        ]),
      ),
    ),
  );
}
