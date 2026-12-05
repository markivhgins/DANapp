import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'community.dart';
import 'main.dart';
import 'state.dart';
import 'ui.dart';
import 'website_pages.dart';
import 'services/backend_service.dart';
import 'services/calendly_service.dart';
import 'services/file_picker_service.dart';
import 'services/firebase_service.dart';
import 'services/razorpay_service.dart';

// ── Invest / Raise / Pipeline ──────────────────────────────────────────────
class DealsPage extends StatefulWidget {
  final Role r;
  const DealsPage(this.r, {super.key});

  @override
  State<DealsPage> createState() => _DealsPageState();
}

class _DealsPageState extends State<DealsPage> {
  String selectedSector = 'All';
  String query = '';
  late final TextEditingController searchCtrl;

  @override
  void initState() {
    super.initState();
    searchCtrl = TextEditingController();
  }

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (ctx, _) {
          final effectiveRole = app.role ?? widget.r;
          final spots = app.posts.where((p) => p.cat == 'Founder Spotlight').toList();

          if (effectiveRole == Role.investor) {
            if (!app.isVerifiedInvestor) {
              return page([
                Text('Invest', style: serif(32)),
                const SizedBox(height: 4),
                const Text('Complete your Investor Accreditation profile to unlock live syndicates.', style: TextStyle(color: muted)),
                const SizedBox(height: 20),
                Panel(
                  glow: true,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Row(children: [
                      GoldIcon(Icons.verified_user_outlined, size: 42),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Investor Onboarding Required', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                          SizedBox(height: 2),
                          Text('SEBI AIF & Syndicate Compliance', style: TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.w600)),
                        ]),
                      ),
                    ]),
                    const SizedBox(height: 14),
                    const Text(
                      'Before accessing vetted startup pitch rooms and requesting SPV allocations, please submit your Investor Profile (experience, cheque range, sector thesis & accreditation status).',
                      style: TextStyle(color: muted, fontSize: 13, height: 1.5),
                    ),
                    const SizedBox(height: 18),
                    GoldButton(
                      'Complete Investor Form',
                      icon: Icons.assignment_outlined,
                      onTap: () => showInvestorRegistrationSheet(ctx),
                    ),
                  ]),
                ),
              ]);
            }

            final liveDeals = app.live.where((s) {
              final matchSector = selectedSector == 'All'
                  ? true
                  : (selectedSector == 'Watchlisted'
                      ? app.isWatchlisted(s.id)
                      : s.sector.toLowerCase().contains(selectedSector.toLowerCase()));
              final matchQuery = query.isEmpty ||
                  s.name.toLowerCase().contains(query.toLowerCase()) ||
                  s.sector.toLowerCase().contains(query.toLowerCase()) ||
                  s.founder.toLowerCase().contains(query.toLowerCase());
              return matchSector && matchQuery;
            }).toList();

            return page([
              Text('Invest', style: serif(32)),
              const SizedBox(height: 4),
              const Text('Vetted deals from the DAN desk. Syndicate SPVs from ₹25L.', style: TextStyle(color: muted)),
              const SizedBox(height: 14),
              TextField(
                controller: searchCtrl,
                onChanged: (v) => setState(() => query = v.trim()),
                decoration: InputDecoration(
                  hintText: 'Search ventures, sectors, founders...',
                  hintStyle: const TextStyle(color: muted, fontSize: 13),
                  prefixIcon: const Icon(Icons.search, color: gold, size: 20),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: muted, size: 18),
                          onPressed: () {
                            searchCtrl.clear();
                            setState(() => query = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: card,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: line)),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  for (final sec in const ['All', 'Watchlisted', 'AI & DeepTech', 'HealthTech', 'FinTech', 'CleanTech', 'AgriTech']) ...[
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
              const Head('Live syndicates', 'Curated deal flow'),
              if (liveDeals.isEmpty)
                const Panel(child: Text('No syndicate rounds match your search filter.', style: TextStyle(color: muted)))
              else
                for (final s in liveDeals) _StartupDealCard(s),
              const Head('Founder spotlights', 'From the community'),
              for (final p in spots) PostCard(p),
            ]);
          }

          if (effectiveRole == Role.founder) {
            final myDeals = app.startups
                .where((s) => s.owner == app.name || s.owner == app.userId || (app.name == 'Aarav Mehta' && s.id == 's1') || s.founder == app.name)
                .toList();
            return page([
              Text('Raise', style: serif(32)),
              const SizedBox(height: 4),
              const Text('Fast, transparent capital with zero upfront red tape.', style: TextStyle(color: muted)),
              const SizedBox(height: 18),
              Panel(
                glow: true,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Apply for funding', style: serif(22)),
                  const SizedBox(height: 6),
                  const Text('Share your deck and traction. The DAN desk reviews within 48 hours.', style: TextStyle(color: muted)),
                  const SizedBox(height: 14),
                  GoldButton('Start application', icon: Icons.upload_file, onTap: () => showApplicationSheet(ctx)),
                ]),
              ),
              const Head('Your journey', 'Application & round status'),
              if (myDeals.isNotEmpty)
                for (final d in myDeals)
                  Panel(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(d.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                        Tag(d.status == 'live' ? 'Live Syndicate' : 'In IC Diligence'),
                      ]),
                      const SizedBox(height: 6),
                      Text('Target Ask: ${fmt(d.target)} · Sector: ${d.sector}', style: const TextStyle(color: muted, fontSize: 13)),
                      if (d.status == 'live') ...[
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(value: d.pct, color: gold, backgroundColor: line, minHeight: 6),
                        ),
                        const SizedBox(height: 6),
                        Text('${fmt(d.committed)} committed of ${fmt(d.target)} (${(d.pct * 100).toInt()}%)', style: const TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ]),
                  )
              else
                for (final s in const [('Application', true), ('Desk screening', false), ('Pitch to syndicate', false), ('SPV & funding', false)])
                  Panel(child: Row(children: [Icon(s.$2 ? Icons.check_circle : Icons.radio_button_unchecked, color: s.$2 ? gold : muted), const SizedBox(width: 12), Text(s.$1)])),
              const Head('Venture services', 'Strengthen your round'),
              for (final s in const ['Pitch Deck Engineering', 'Financial Modeling', 'Valuation Reports', 'Due Diligence Audit'])
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => ServicesPage(initialTrack: s))),
                  child: Panel(
                    child: Row(children: [
                      Expanded(child: Text(s, style: const TextStyle(fontWeight: FontWeight.w600))),
                      const Icon(Icons.chevron_right, color: gold),
                    ]),
                  ),
                ),
            ]);
          }

          // Role.operator
          return page([
            Text('Operator Desk', style: serif(32)),
            const SizedBox(height: 4),
            const Text('Live syndicate rounds, vetting queue & deal interest.', style: TextStyle(color: muted)),
            const SizedBox(height: 14),
            GoldButton(
              'List New Syndicate Deal',
              icon: Icons.add_business_outlined,
              onTap: () => _showCreateDealSheet(ctx),
            ),
            const Head('Active SPV escrows', 'Live syndicate rounds'),
            if (app.live.isEmpty)
              const Panel(child: Text('No active escrow rounds running.', style: TextStyle(color: muted)))
            else
              for (final s in app.live)
                Panel(
                  glow: true,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(s.spv.isEmpty ? 'DAN-SPV-${s.name.toUpperCase()}' : s.spv, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14))),
                      Tag('${s.daysLeft}d left'),
                    ]),
                    const SizedBox(height: 4),
                    Text('${s.name} · ${s.bank}', style: const TextStyle(color: muted, fontSize: 12)),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(value: s.pct, color: gold, backgroundColor: line, minHeight: 6),
                    ),
                    const SizedBox(height: 8),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('Collected: ${fmt(s.committed)} of ${fmt(s.target)}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                      Text('${(s.pct * 100).toInt()}% committed', style: const TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.bold)),
                    ]),
                    if (s.committers.isNotEmpty) ...[
                      const Divider(color: line, height: 20),
                      Text('Investors: ${s.committers.join(", ")}', style: const TextStyle(color: muted, fontSize: 11)),
                    ],
                  ]),
                ),
            const Head('Deal vetting queue', 'Pending founder submissions'),
            if (app.pending.isEmpty)
              const Panel(child: Text('No pending applications awaiting vetting.', style: TextStyle(color: muted)))
            else
              for (final p in app.pending)
                Panel(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(p.name, style: serif(20))),
                      Tag('Ask: ${fmt(p.target)}'),
                    ]),
                    const SizedBox(height: 4),
                    Text('${p.sector} · ${p.stage}', style: const TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Text(p.overview.isEmpty ? 'No overview provided.' : p.overview, style: const TextStyle(color: muted, height: 1.4, fontSize: 13)),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(
                        child: GoldButton(
                          'Approve Round',
                          icon: Icons.check,
                          onTap: () {
                            app.setStatus(p, 'live');
                            _toast(ctx, '${p.name} approved & published as live syndicate!');
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.close, color: Colors.redAccent, size: 16),
                          label: const Text('Decline', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 13)),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.redAccent.withValues(alpha: 0.6)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () {
                            app.setStatus(p, 'declined');
                            _toast(ctx, '${p.name} application declined by Investment Committee.');
                          },
                        ),
                      ),
                    ]),
                  ]),
                ),
            const Head('Investor interest', 'Community spotlights (tap to view CRM)'),
            for (final p in spots)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _showInvestorInterestSheet(ctx, p),
                child: Panel(
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p.startup ?? p.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(p.ask ?? p.cat, style: const TextStyle(color: muted, fontSize: 12)),
                      ]),
                    ),
                    Text('${p.interested.length}', style: serif(30, c: gold)),
                    const SizedBox(width: 6),
                    const Text('interested', style: TextStyle(color: muted, fontSize: 11)),
                    const SizedBox(width: 8),
                    const Icon(Icons.chevron_right, color: gold, size: 18),
                  ]),
                ),
              ),
            if (FirebaseService.isReady) ...[
              const Head('Moderation reports', 'User-flagged posts & comments'),
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: FirebaseService.watchCollection('reports', orderByField: 'createdAt'),
                builder: (_, snap) {
                  final reports = snap.data ?? [];
                  if (reports.isEmpty) {
                    return const Panel(child: Text('No pending moderation reports.', style: TextStyle(color: muted, fontSize: 12.5)));
                  }
                  return Column(children: [
                    for (final rep in reports)
                      Panel(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Expanded(
                              child: Text(
                                '${(rep['targetType'] ?? 'content').toString().toUpperCase()} · ${rep['reason'] ?? 'Flagged'}',
                                style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                            Text('ID: ${rep['targetId'] ?? ''}', style: const TextStyle(color: muted, fontSize: 10.5)),
                          ]),
                          const SizedBox(height: 10),
                          Row(children: [
                            if ((rep['targetType'] ?? '') == 'post') ...[
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () async {
                                    final targetId = (rep['targetId'] ?? '').toString();
                                    final reportId = (rep['id'] ?? '').toString();
                                    if (targetId.isNotEmpty) app.deletePost(targetId);
                                    if (reportId.isNotEmpty) await FirebaseService.deleteDoc('reports', reportId);
                                    if (ctx.mounted) _toast(ctx, 'Reported post removed.');
                                  },
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Colors.redAccent),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  child: const Text('Remove Post', style: TextStyle(color: Colors.redAccent, fontSize: 12)),
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  final reportId = (rep['id'] ?? '').toString();
                                  if (reportId.isNotEmpty) await FirebaseService.deleteDoc('reports', reportId);
                                  if (ctx.mounted) _toast(ctx, 'Report dismissed.');
                                },
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: line),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                child: const Text('Dismiss', style: TextStyle(color: Colors.white, fontSize: 12)),
                              ),
                            ),
                          ]),
                        ]),
                      ),
                  ]);
                },
              ),
            ],
          ]);
        },
      );
}

void _showInvestorInterestSheet(BuildContext context, Post p) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => Container(
        height: MediaQuery.of(ctx).size.height * 0.70,
        padding: const EdgeInsets.all(22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.startup ?? p.title, style: serif(22)),
                const SizedBox(height: 2),
                Text('Interested Investors CRM (${p.interested.length})', style: const TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.bold)),
              ]),
            ),
            IconButton(icon: const Icon(Icons.close, color: muted), onPressed: () => Navigator.pop(ctx)),
          ]),
          const Divider(color: line, height: 20),
          Expanded(
            child: p.interested.isEmpty
                ? const Center(child: Text('No investors have signaled interest yet.', style: TextStyle(color: muted)))
                : ListView(
                    children: [
                      for (final angel in p.interested)
                        Builder(
                          builder: (context) {
                            final angelDisplayName = app.resolveDisplayName(angel);
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
                              child: Row(children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: gold.withValues(alpha: 0.2),
                                  child: Text(angelDisplayName.isNotEmpty ? angelDisplayName[0] : 'I', style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(angelDisplayName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                                    const SizedBox(height: 2),
                                    const Text('Accredited Investor · Due Diligence Ready', style: TextStyle(color: muted, fontSize: 11)),
                                  ]),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    final sName = p.startup ?? "Founder";
                                    app.dispatchIntro(angelDisplayName, sName);
                                    BackendService.submitContactInquiry(
                                      name: app.name.isNotEmpty ? app.name : 'DAN Deal Desk',
                                      email: app.userEmail.isNotEmpty ? app.userEmail : 'syndicate@delhiangelnetwork.in',
                                      phone: app.userPhone.isNotEmpty ? app.userPhone : BackendService.officialPhone,
                                      subject: '3-Way Intro Dispatched: $angelDisplayName <-> $sName',
                                      message: 'Operator triggered 3-way syndicate intro for $sName with accredited angel $angelDisplayName.',
                                    );
                                    danToast(context, '3-way introduction dispatched for $angelDisplayName!');
                                    set(() {});
                                  },
                                  icon: const Icon(Icons.send_rounded, color: gold, size: 14),
                                  label: const Text('Dispatch Intro', style: TextStyle(color: gold, fontSize: 11)),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: gold),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  ),
                                ),
                              ]),
                            );
                          },
                        ),
                    ],
                  ),
          ),
        ]),
      ),
    ),
  );
}

void _showCreateDealSheet(BuildContext context) {
  final nameCtrl = TextEditingController();
  final ownerCtrl = TextEditingController();
  final sectorCtrl = TextEditingController(text: 'AI & DeepTech');
  final stageCtrl = TextEditingController(text: 'Seed');
  final targetCtrl = TextEditingController(text: '100');
  final minTicketCtrl = TextEditingController(text: '10');
  final overviewCtrl = TextEditingController();
  final problemCtrl = TextEditingController();
  final solutionCtrl = TextEditingController();
  final spvCtrl = TextEditingController();

  InputDecoration dealDeco(String label) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: muted, fontSize: 13),
        filled: true,
        fillColor: ink,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: line)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: line)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: gold)),
      );

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: line, borderRadius: BorderRadius.circular(4)))),
          const SizedBox(height: 16),
          Row(children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: gold, size: 22),
              tooltip: 'Back',
              onPressed: () => Navigator.pop(ctx),
            ),
            Expanded(child: Text('List New Syndicate Deal', style: serif(22))),
          ]),
          const SizedBox(height: 4),
          const Text('Publishes directly to Firestore & notifies verified investors.', style: TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 14),
          TextField(controller: nameCtrl, decoration: dealDeco('Startup Brand Name *')),
          const SizedBox(height: 10),
          TextField(controller: ownerCtrl, decoration: dealDeco('Founder Name *')),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: TextField(controller: sectorCtrl, decoration: dealDeco('Sector'))),
            const SizedBox(width: 8),
            Expanded(child: TextField(controller: stageCtrl, decoration: dealDeco('Stage (e.g. Seed)'))),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: TextField(controller: targetCtrl, keyboardType: TextInputType.number, decoration: dealDeco('Target Ask (₹ Lakhs)'))),
            const SizedBox(width: 8),
            Expanded(child: TextField(controller: minTicketCtrl, keyboardType: TextInputType.number, decoration: dealDeco('Min Ticket (₹ Lakhs)'))),
          ]),
          const SizedBox(height: 10),
          TextField(controller: spvCtrl, decoration: dealDeco('SPV Code (optional)')),
          const SizedBox(height: 10),
          TextField(controller: overviewCtrl, maxLines: 2, decoration: dealDeco('Executive Overview *')),
          const SizedBox(height: 10),
          TextField(controller: problemCtrl, maxLines: 2, decoration: dealDeco('Problem Statement (optional)')),
          const SizedBox(height: 10),
          TextField(controller: solutionCtrl, maxLines: 2, decoration: dealDeco('Proposed Solution (optional)')),
          const SizedBox(height: 16),
          GoldButton(
            'Publish Live Deal',
            icon: Icons.rocket_launch_outlined,
            onTap: () {
              final sName = nameCtrl.text.trim();
              final fName = ownerCtrl.text.trim();
              final ov = overviewCtrl.text.trim();
              if (sName.isEmpty || fName.isEmpty || ov.isEmpty) {
                danToast(ctx, 'Please enter Startup Name, Founder Name, and Overview.', isSuccess: false);
                return;
              }
              final target = num.tryParse(targetCtrl.text.trim()) ?? 100;
              final minT = num.tryParse(minTicketCtrl.text.trim()) ?? 10;
              final slug = sName.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]+'), '-');
              final newDeal = Startup(
                id: 's_${DateTime.now().millisecondsSinceEpoch}',
                name: sName,
                sector: sectorCtrl.text.trim().isEmpty ? 'Technology' : sectorCtrl.text.trim(),
                stage: stageCtrl.text.trim().isEmpty ? 'Seed' : stageCtrl.text.trim(),
                target: target > 0 ? target : 100,
                minTicket: minT > 0 ? minT : 10,
                owner: fName,
                overview: ov,
                problem: problemCtrl.text.trim(),
                solution: solutionCtrl.text.trim(),
                spv: spvCtrl.text.trim().isNotEmpty ? spvCtrl.text.trim() : 'DAN-SPV-$slug',
              );
              app.apply(newDeal);
              app.setStatus(newDeal, 'live');
              Navigator.pop(ctx);
              _toast(context, '$sName published to Live Syndicates!');
            },
          ),
        ]),
      ),
    ),
  );
}

// ── Startup Deal Card ──────────────────────────────────────────────────────
class _StartupDealCard extends StatelessWidget {
  final Startup s;
  const _StartupDealCard(this.s);

  @override
  Widget build(BuildContext context) {
    return Panel(
      glow: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Tag(s.sector),
          const SizedBox(width: 6),
          Tag(s.stage),
          const Spacer(),
          Tag('⏳ ${s.daysLeft}d left'),
        ]),
        const SizedBox(height: 12),
        Text(s.name, style: serif(22)),
        const SizedBox(height: 6),
        Text(s.overview, style: const TextStyle(color: muted, height: 1.45, fontSize: 13.5)),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: s.pct, color: gold, backgroundColor: line, minHeight: 7),
        ),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('${fmt(s.committed)} committed', style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 13)),
          Text('Goal: ${fmt(s.target)} (${(s.pct * 100).toInt()}%)', style: const TextStyle(color: muted, fontSize: 12)),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Text('Min ticket: ${fmt(s.minTicket)}', style: const TextStyle(color: muted, fontSize: 11.5)),
          const Spacer(),
          Text(s.spv.isNotEmpty ? s.spv : 'SEBI Cat-I SPV', style: const TextStyle(color: muted, fontSize: 11.5)),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => openPitchRoom(context, s),
              icon: const Icon(Icons.slideshow_outlined, color: gold, size: 18),
              label: const Text('Pitch Room & Q&A', style: TextStyle(color: gold, fontSize: 13, fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: gold),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: switch (app.role ?? Role.investor) {
              Role.operator => GoldButton(
                  'Manage Desk',
                  icon: Icons.admin_panel_settings_outlined,
                  onTap: () => showOperatorDealControlsSheet(context, s),
                ),
              Role.founder => GoldButton(
                  'Benchmark',
                  icon: Icons.insights_outlined,
                  onTap: () => openPitchRoom(context, s),
                ),
              Role.investor => GoldButton(
                  'Request Allocation',
                  icon: Icons.handshake_outlined,
                  onTap: () => commitSheet(context, s),
                ),
            },
          ),
        ]),
      ]),
    );
  }
}

List<(String, String)> getStartupSlides(Startup s) {
  return [
    ('1. Executive Summary', s.overview.isNotEmpty ? s.overview : '${s.name} is building breakthrough solutions in ${s.sector}.'),
    ('2. Problem Statement', s.problem.isNotEmpty ? s.problem : 'High operational inefficiencies and market friction in ${s.sector}.'),
    ('3. Proposed Solution', s.solution.isNotEmpty ? s.solution : 'Turnkey technology platform delivering superior unit economics and customer retention.'),
    ('4. Market Size (TAM / SAM)', 'Large addressable market across India with expanding enterprise demand in ${s.sector}.'),
    ('5. Technology & Moat', 'Proprietary software architecture with defensible network effects and data moats.'),
    ('6. Traction & Milestones', 'Rapid early user adoption and enterprise pilot interest validating product-market fit.'),
    ('7. Business Model', 'High gross-margin subscription and recurring transaction fee model.'),
    ('8. Go-To-Market Strategy', 'Targeted enterprise direct sales and strategic channel partner distribution.'),
    ('9. Syndicate Ask & Escrow', 'Target Round: ${fmt(s.target)} via ${s.spv.isNotEmpty ? s.spv : "DAN-SPV-${s.name.toUpperCase()}"} (${s.bank}).'),
    ('10. Founding Team', s.team.isNotEmpty ? s.team.join(' · ') : 'Experienced domain founders with strong execution capability in ${s.sector}.'),
  ];
}

// ── Interactive Pitch Room Modal (Slide-Deck + Video + Q&A) ────────────────
void openPitchRoom(BuildContext context, Startup s) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => _PitchRoomSheet(startup: s),
  );
}

class _QAAnswerTile extends StatefulWidget {
  final QA q;
  final VoidCallback onAnswered;
  const _QAAnswerTile({required this.q, required this.onAnswered});

  @override
  State<_QAAnswerTile> createState() => _QAAnswerTileState();
}

class _QAAnswerTileState extends State<_QAAnswerTile> {
  final _aCtrl = TextEditingController();

  @override
  void dispose() {
    _aCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
        child: TextField(
          controller: _aCtrl,
          decoration: const InputDecoration(hintText: 'Reply as founder...', isDense: true, hintStyle: TextStyle(fontSize: 12)),
        ),
      ),
      IconButton(
        icon: const Icon(Icons.send, color: gold, size: 18),
        onPressed: () {
          if (_aCtrl.text.trim().isNotEmpty) {
            app.answer(widget.q, _aCtrl.text.trim());
            _aCtrl.clear();
            widget.onAnswered();
          }
        },
      ),
    ]);
  }
}

class _PitchRoomSheet extends StatefulWidget {
  final Startup startup;
  const _PitchRoomSheet({required this.startup});

  @override
  State<_PitchRoomSheet> createState() => _PitchRoomSheetState();
}

class _PitchRoomSheetState extends State<_PitchRoomSheet> {
  int currentSlide = 0;
  bool isPlayingVideo = false;
  late final TextEditingController qCtrl;
  late final List<(String, String)> slides;

  @override
  void initState() {
    super.initState();
    qCtrl = TextEditingController();
    slides = getStartupSlides(widget.startup);
  }

  @override
  void dispose() {
    qCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.startup;
    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.name, style: serif(24)),
              const SizedBox(height: 4),
              Text('${s.sector} · ${s.stage} · ${s.spv}', style: const TextStyle(color: muted, fontSize: 12)),
            ]),
          ),
          IconButton(icon: const Icon(Icons.close, color: muted), onPressed: () => Navigator.pop(context)),
        ]),
        const Divider(color: line, height: 20),
        Expanded(
          child: ListView(children: [
            // ── PLAYABLE VIDEO PITCH ─────────────────────────────────────
            const Text('2-MINUTE FOUNDER VIDEO PITCH', style: TextStyle(color: gold, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              height: 180,
              decoration: BoxDecoration(
                color: ink,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isPlayingVideo ? gold : line),
              ),
              child: Stack(alignment: Alignment.center, children: [
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [ink, card.withValues(alpha: 0.8)],
                      ),
                    ),
                  ),
                ),
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  IconButton(
                    iconSize: 52,
                    icon: Icon(isPlayingVideo ? Icons.pause_circle_filled : Icons.play_circle_fill, color: gold),
                    onPressed: () => setState(() => isPlayingVideo = !isPlayingVideo),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isPlayingVideo ? 'Playing Pitch Video (0:45 / 2:00)' : 'Watch Pitch Video (2:00 mins)',
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  const Text('Narrated by Founder & CEO · Recorded for DAN Investors', style: TextStyle(color: muted, fontSize: 11)),
                ]),
                Positioned(
                  bottom: 10,
                  left: 14,
                  right: 14,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: isPlayingVideo ? 0.38 : 0.0,
                      color: gold,
                      backgroundColor: line,
                      minHeight: 4,
                    ),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.picture_as_pdf, color: gold, size: 16),
                  label: const Text('Pitch Deck PDF ↗', style: TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: gold),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onPressed: () {
                    final url = s.deckUrl.isNotEmpty ? s.deckUrl : 'https://delhiangelnetwork.in/deck/${s.id}';
                    BackendService.openUrl(url);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.videocam_outlined, color: gold, size: 16),
                  label: const Text('Pitch Video ↗', style: TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: gold),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onPressed: () {
                    final url = s.videoUrl.isNotEmpty ? s.videoUrl : 'https://delhiangelnetwork.in/video/${s.id}';
                    BackendService.openUrl(url);
                  },
                ),
              ),
            ]),
            const SizedBox(height: 22),

            // ── 10-SLIDE DECK VIEWER ─────────────────────────────────────
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(
                child: Text('PITCH DECK · SLIDE ${currentSlide + 1} OF ${slides.length}', style: const TextStyle(color: gold, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
              ),
              Row(children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left, color: gold),
                  onPressed: currentSlide > 0 ? () => setState(() => currentSlide--) : null,
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right, color: gold),
                  onPressed: currentSlide < slides.length - 1 ? () => setState(() => currentSlide++) : null,
                ),
              ]),
            ]),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Tag('Slide ${currentSlide + 1}'),
                  const Icon(Icons.picture_as_pdf_outlined, color: muted, size: 16),
                ]),
                const SizedBox(height: 12),
                Text(slides[currentSlide].$1, style: serif(18)),
                const SizedBox(height: 8),
                Text(slides[currentSlide].$2, style: const TextStyle(color: Colors.white, height: 1.5, fontSize: 13.5)),
                const SizedBox(height: 14),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (int i = 0; i < slides.length; i++)
                    Container(
                      width: i == currentSlide ? 16 : 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: i == currentSlide ? gold : line,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ]),
              ]),
            ),
            const SizedBox(height: 22),

            // ── TEAM & SPV DETAILS ───────────────────────────────────────
            const Text('LEADERSHIP TEAM', style: TextStyle(color: gold, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            for (final tm in s.team)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(children: [
                  const Icon(Icons.person_pin_outlined, color: gold, size: 16),
                  const SizedBox(width: 8),
                  Text(tm, style: const TextStyle(color: Colors.white, fontSize: 13)),
                ]),
              ),
            const SizedBox(height: 16),
            const Text('SYNDICATE SPV DETAILS', style: TextStyle(color: gold, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(14), border: Border.all(color: line)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Bank: ${s.bank}', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('Target Ask: ${fmt(s.target)}  ·  Min Cheque: ${fmt(s.minTicket)}', style: const TextStyle(color: muted, fontSize: 12)),
                const SizedBox(height: 4),
                Text('Committed: ${fmt(s.committed)} (${(s.pct * 100).toInt()}%)', style: const TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.bold)),
              ]),
            ),
            const SizedBox(height: 20),

            // ── DUE DILIGENCE Q&A ────────────────────────────────────────
            const Text('DUE DILIGENCE Q&A', style: TextStyle(color: gold, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (s.qa.isEmpty)
              const Text('No questions posted yet. Ask the founder below.', style: TextStyle(color: muted, fontSize: 12.5))
            else
              for (final q in s.qa)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(14), border: Border.all(color: line)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const Icon(Icons.help_outline, color: gold, size: 16),
                      const SizedBox(width: 6),
                      Expanded(child: Text(q.q, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
                    ]),
                    const SizedBox(height: 2),
                    Text('Asked by ${q.by}', style: const TextStyle(color: muted, fontSize: 10.5)),
                    if (q.a != null) ...[
                      const SizedBox(height: 8),
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Icon(Icons.subdirectory_arrow_right, color: gold, size: 16),
                        const SizedBox(width: 6),
                        Expanded(child: Text(q.a!, style: const TextStyle(color: Colors.white, fontSize: 12.5))),
                      ]),
                    ] else if (app.role == Role.founder || app.role == Role.operator) ...[
                      const SizedBox(height: 8),
                      _QAAnswerTile(q: q, onAnswered: () => setState(() {})),
                    ],
                  ]),
                ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: qCtrl,
                  decoration: InputDecoration(
                    hintText: 'Ask a due diligence question...',
                    hintStyle: const TextStyle(color: muted, fontSize: 12.5),
                    filled: true,
                    fillColor: ink,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: line)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.send, color: gold),
                onPressed: () {
                  if (qCtrl.text.trim().isNotEmpty) {
                    app.ask(s, qCtrl.text.trim());
                    qCtrl.clear();
                    setState(() {});
                  }
                },
              ),
            ]),
            const SizedBox(height: 24),
          ]),
        ),
        Row(children: [
          Container(
            decoration: BoxDecoration(
              color: ink,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: app.isWatchlisted(s.id) ? gold : line),
            ),
            child: IconButton(
              icon: Icon(app.isWatchlisted(s.id) ? Icons.bookmark : Icons.bookmark_border, color: gold),
              tooltip: 'Watchlist',
              onPressed: () {
                app.toggleWatchlist(s.id);
                setState(() {});
                danToast(context, app.isWatchlisted(s.id) ? 'Added to Watchlist' : 'Removed from Watchlist');
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GoldButton(
              app.role == Role.operator
                  ? 'Manage Desk Allocations'
                  : (app.role == Role.founder ? 'Close Diligence Room' : 'Request Allocation'),
              icon: app.role == Role.operator ? Icons.admin_panel_settings_outlined : Icons.handshake_outlined,
              onTap: () {
                Navigator.pop(context);
                if (app.role == Role.operator) {
                  showOperatorDealControlsSheet(context, s);
                } else if (app.role == Role.investor) {
                  commitSheet(context, s);
                }
              },
            ),
          ),
        ]),
      ]),
    );
  }
}

// ── Allocation Request Sheet (Replaces Direct Immediate Commitment) ────────
void commitSheet(BuildContext context, Startup s) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => _CommitSheet(startup: s),
  );
}

class _CommitSheet extends StatefulWidget {
  final Startup startup;
  const _CommitSheet({required this.startup});

  @override
  State<_CommitSheet> createState() => _CommitSheetState();
}

class _CommitSheetState extends State<_CommitSheet> {
  late num lakh;
  bool accredited = false;
  late final TextEditingController noteCtrl;
  late final TextEditingController emailCtrl;
  late final TextEditingController phoneCtrl;

  @override
  void initState() {
    super.initState();
    lakh = widget.startup.minTicket;
    noteCtrl = TextEditingController();
    emailCtrl = TextEditingController(text: app.userEmail);
    phoneCtrl = TextEditingController(text: app.userPhone);
  }

  @override
  void dispose() {
    noteCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.startup;
    return Padding(
      padding: EdgeInsets.fromLTRB(22, 22, 22, MediaQuery.of(context).viewInsets.bottom + 22),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Request Allocation · ${s.name}', style: serif(24)),
          const SizedBox(height: 4),
          Text('Syndicate SPV: ${s.spv.isNotEmpty ? s.spv : "DAN-SPV"} · ${s.bank}', style: const TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 20),
          const Text('SELECT REQUESTED CHEQUE SIZE', style: TextStyle(color: gold, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, children: [
            for (final amt in [25, 50, 100, 200])
              ChoiceChip(
                label: Text(fmt(amt)),
                selected: lakh == amt,
                selectedColor: gold,
                labelStyle: TextStyle(color: lakh == amt ? ink : Colors.white, fontWeight: FontWeight.bold),
                onSelected: (_) => setState(() => lakh = amt),
              ),
          ]),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(14), border: Border.all(color: line)),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.info_outline, color: gold, size: 16),
                SizedBox(width: 8),
                Text('SYNDICATE ALLOCATION PROCESS', style: TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
              ]),
              SizedBox(height: 8),
              Text(
                'Your request is submitted directly to the DAN Deal Desk & Investment Committee. Our team will review syndicate capacity, reserve your cheque, and contact you with SEBI SPV escrow wire instructions within 24 hours.',
                style: TextStyle(color: muted, fontSize: 12, height: 1.45),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Investor Email', hintText: 'you@example.com'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Mobile Number', hintText: '+91...'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: noteCtrl,
            decoration: InputDecoration(
              hintText: 'Note or questions for DAN Deal Desk (Optional)...',
              hintStyle: const TextStyle(color: muted, fontSize: 12),
              filled: true,
              fillColor: ink,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: line)),
            ),
          ),
          const SizedBox(height: 12),
          CheckboxListTile(
            value: accredited,
            activeColor: gold,
            checkColor: ink,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('I confirm I am an accredited investor under SEBI AIF norms.', style: TextStyle(fontSize: 12.5)),
            onChanged: (v) => setState(() => accredited = v ?? false),
          ),
          const SizedBox(height: 20),
          GoldButton(
            'Submit Allocation Request (${fmt(lakh)})',
            icon: Icons.check_circle_outline,
            onTap: () {
              if (!accredited) {
                _toast(context, 'Please confirm accredited investor status to proceed.');
                return;
              }
              final email = emailCtrl.text.trim().isNotEmpty ? emailCtrl.text.trim() : (app.userEmail.isNotEmpty ? app.userEmail : 'investors@delhiangelnetwork.in');
              final phone = phoneCtrl.text.trim().isNotEmpty ? phoneCtrl.text.trim() : (app.userPhone.isNotEmpty ? app.userPhone : BackendService.officialPhone);
              app.requestAllocation(s, lakh, note: noteCtrl.text.trim());
              BackendService.submitContactInquiry(
                name: app.name,
                email: email,
                phone: phone,
                subject: 'Syndicate Allocation Request: ${s.name} (${fmt(lakh)})',
                message: 'Investor: ${app.name}\nEmail: $email\nPhone: $phone\nRequested Ticket: ${fmt(lakh)}\nStartup: ${s.name}\nNotes: ${noteCtrl.text.trim()}',
              );
              Navigator.pop(context);
              _toast(context, 'Allocation request for ${fmt(lakh)} submitted! The DAN Deal Desk will review and contact you within 24 hours.');
            },
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }
}

// ── Operator Deal Controls & Escrow Monitor Sheet ──────────────────────────
void showOperatorDealControlsSheet(BuildContext context, Startup s) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => Padding(
        padding: const EdgeInsets.all(22),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text('Desk Controls · ${s.name}', style: serif(22))),
              IconButton(icon: const Icon(Icons.close, color: muted), onPressed: () => Navigator.pop(ctx)),
            ]),
            const SizedBox(height: 4),
            Text('SPV: ${s.spv} · Bank: ${s.bank}', style: const TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.w600)),
            const Divider(color: line, height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Collected: ${fmt(s.committed)} of ${fmt(s.target)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
              Text('${(s.pct * 100).toInt()}% Funded', style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: s.pct, color: gold, backgroundColor: line, minHeight: 8),
            ),
            const SizedBox(height: 20),
            const Text('ALLOCATION REQUESTS & INVESTORS', style: TextStyle(color: gold, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            if (s.committers.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(14), border: Border.all(color: line)),
                child: const Center(child: Text('No allocations recorded yet for this round.', style: TextStyle(color: muted, fontSize: 12.5))),
              )
            else
              for (var i = 0; i < s.committers.length; i++)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(14), border: Border.all(color: line)),
                  child: Row(children: [
                    const Icon(Icons.account_balance_wallet_outlined, color: gold, size: 18),
                    const SizedBox(width: 10),
                    Expanded(child: Text(s.committers[i], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                    if (s.committers[i].contains('Requested'))
                      TextButton(
                        onPressed: () {
                          app.confirmAllocation(s, i);
                          set(() {});
                        },
                        child: const Text('Confirm Cheque', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 12)),
                      )
                    else
                      const Tag('Confirmed'),
                  ]),
                ),
            const SizedBox(height: 20),
            GoldButton('Broadcast Diligence Update to Investors', icon: Icons.campaign_outlined, onTap: () {
              Navigator.pop(ctx);
              composePost(context);
            }),
            const SizedBox(height: 8),
          ]),
        ),
      ),
    ),
  );
}

// ── Investor Registration Sheet (mirrors join-investor.html) ─────────────────
void showInvestorRegistrationSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => const _InvestorRegistrationSheet(),
  );
}

class _InvestorRegistrationSheet extends StatefulWidget {
  const _InvestorRegistrationSheet();

  @override
  State<_InvestorRegistrationSheet> createState() => _InvestorRegistrationSheetState();
}

class _InvestorRegistrationSheetState extends State<_InvestorRegistrationSheet> {
  late final TextEditingController fullNameCtrl;
  late final TextEditingController emailCtrl;
  late final TextEditingController phoneCtrl;
  final linkedinCtrl = TextEditingController();
  final countryCtrl = TextEditingController(text: 'India');
  final stateCtrl = TextEditingController(text: 'Delhi');
  final priorCtrl = TextEditingController();
  final otherSectorCtrl = TextEditingController();
  final partnerCodeCtrl = TextEditingController();

  String accredited = 'Yes';
  String experience = '3-5 years';
  String range = '₹25–50 Lakhs';
  final selectedSectors = <String>{'Fintech', 'Deep Tech'};
  PickedFileData? investorProfileFile;
  PickedFileData? companyProfileFile;
  PickedFileData? additionalDocFile;
  bool confirmed = false;
  bool submitting = false;

  static const sectorOptions = [
    'Fintech',
    'HealthTech',
    'EdTech',
    'SaaS',
    'Consumer Goods',
    'Deep Tech',
    'Climate Tech',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    fullNameCtrl = TextEditingController(text: app.name);
    emailCtrl = TextEditingController(text: app.userEmail);
    phoneCtrl = TextEditingController(text: app.userPhone);
  }

  @override
  void dispose() {
    fullNameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    linkedinCtrl.dispose();
    countryCtrl.dispose();
    stateCtrl.dispose();
    priorCtrl.dispose();
    otherSectorCtrl.dispose();
    partnerCodeCtrl.dispose();
    super.dispose();
  }

  Widget _sectionLabel(String title) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(title, style: const TextStyle(color: gold, fontSize: 11, letterSpacing: 1.4, fontWeight: FontWeight.bold)),
      );

  Widget _fileBox({
    required String label,
    required String hint,
    required PickedFileData? file,
    required VoidCallback onPick,
    required VoidCallback onClear,
  }) =>
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: ink,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: file != null ? gold : line),
        ),
        child: Row(children: [
          const Icon(Icons.upload_file_outlined, color: gold, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
              Text(
                file != null ? '${file.filename} (${(file.sizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB)' : hint,
                style: TextStyle(color: file != null ? goldHi : muted, fontSize: 11),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ]),
          ),
          if (file != null)
            IconButton(icon: const Icon(Icons.close, color: muted, size: 16), onPressed: onClear),
          OutlinedButton(
            onPressed: onPick,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: gold),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            ),
            child: Text(file != null ? 'Change' : 'Choose', style: const TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      padding: EdgeInsets.only(left: 20, right: 20, top: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          IconButton(icon: const Icon(Icons.arrow_back, color: gold), tooltip: 'Back', onPressed: () => Navigator.pop(context)),
          const SizedBox(width: 4),
          Expanded(child: Text('Join as Investor', style: serif(22))),
          IconButton(icon: const Icon(Icons.close, color: muted), onPressed: () => Navigator.pop(context)),
        ]),
        const Padding(
          padding: EdgeInsets.only(left: 12),
          child: Text('Submit your investor profile to unlock vetted startup syndicates.', style: TextStyle(color: muted, fontSize: 12)),
        ),
        const Divider(color: line, height: 18),
        Expanded(
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _sectionLabel('PERSONAL & CONTACT DETAILS'),
              TextField(controller: fullNameCtrl, decoration: const InputDecoration(labelText: 'Full Name *', hintText: 'e.g. John Doe')),
              const SizedBox(height: 10),
              TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email ID *', hintText: 'e.g. john.doe@example.com')),
              const SizedBox(height: 10),
              TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Contact No. *', hintText: 'e.g. +91 98765 43210')),
              const SizedBox(height: 10),
              TextField(controller: linkedinCtrl, decoration: const InputDecoration(labelText: 'LinkedIn Profile URL *', hintText: 'https://linkedin.com/in/username')),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextField(controller: countryCtrl, decoration: const InputDecoration(labelText: 'Country of Residence *', hintText: 'India'))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: stateCtrl, decoration: const InputDecoration(labelText: 'State *', hintText: 'Delhi'))),
              ]),

              _sectionLabel('ACCREDITATION & INVESTMENT THESIS'),
              DropdownButtonFormField<String>(
                initialValue: accredited,
                dropdownColor: card,
                decoration: const InputDecoration(labelText: 'Are you an accredited investor? *'),
                items: const ['Yes', 'No', 'Not sure'].map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
                onChanged: (v) => setState(() => accredited = v ?? 'Yes'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: experience,
                dropdownColor: card,
                decoration: const InputDecoration(labelText: 'Years of experience in startup investing? *'),
                items: const ['Less than 1 year', '1-3 years', '3-5 years', '10+ years', 'New to investing']
                    .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                    .toList(),
                onChanged: (v) => setState(() => experience = v ?? '3-5 years'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: range,
                dropdownColor: card,
                decoration: const InputDecoration(labelText: 'Typical Investment Range per Deal *'),
                items: const ['₹25–50 Lakhs', '₹50–100 Lakhs', '₹1 - 5 Crore', '₹5 - 50 Crore', '₹50 -100 Crore']
                    .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                    .toList(),
                onChanged: (v) => setState(() => range = v ?? '₹25–50 Lakhs'),
              ),
              const SizedBox(height: 12),
              const Text('Preferred Sectors for Investment *', style: TextStyle(color: muted, fontSize: 12)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 6, children: [
                for (final sec in sectorOptions)
                  FilterChip(
                    label: Text(sec, style: TextStyle(color: selectedSectors.contains(sec) ? ink : Colors.white, fontSize: 12)),
                    selected: selectedSectors.contains(sec),
                    selectedColor: gold,
                    backgroundColor: ink,
                    checkmarkColor: ink,
                    side: const BorderSide(color: line),
                    onSelected: (v) => setState(() => v ? selectedSectors.add(sec) : selectedSectors.remove(sec)),
                  ),
              ]),
              if (selectedSectors.contains('Other')) ...[
                const SizedBox(height: 10),
                TextField(controller: otherSectorCtrl, decoration: const InputDecoration(labelText: 'Specify Other Sector')),
              ],
              const SizedBox(height: 10),
              TextField(
                controller: priorCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Have you invested in startups before? *',
                  hintText: 'Mention a few startups or write "New to startup investing"...',
                ),
              ),

              _sectionLabel('SUPPORTING DOCUMENTS (OPTIONAL)'),
              _fileBox(
                label: 'Investor Profile / Resume',
                hint: 'PDF, DOC, DOCX · Max 5 MB',
                file: investorProfileFile,
                onPick: () async {
                  final f = await pickDocumentFile(allowedExtensions: ['.pdf', '.doc', '.docx'], maxBytes: 5 * 1024 * 1024);
                  if (!context.mounted) return;
                  if (f != null) setState(() => investorProfileFile = f);
                },
                onClear: () => setState(() => investorProfileFile = null),
              ),
              const SizedBox(height: 8),
              _fileBox(
                label: 'Investment Portfolio / Company Profile',
                hint: 'PDF, PPT, PPTX · Max 10 MB',
                file: companyProfileFile,
                onPick: () async {
                  final f = await pickDocumentFile(allowedExtensions: ['.pdf', '.ppt', '.pptx']);
                  if (!context.mounted) return;
                  if (f != null) setState(() => companyProfileFile = f);
                },
                onClear: () => setState(() => companyProfileFile = null),
              ),
              const SizedBox(height: 8),
              _fileBox(
                label: 'Additional Supporting Document',
                hint: 'PDF, DOC, PPTX, XLSX, ZIP · Max 10 MB',
                file: additionalDocFile,
                onPick: () async {
                  final f = await pickDocumentFile(allowedExtensions: ['.pdf', '.doc', '.docx', '.ppt', '.pptx', '.xlsx', '.zip']);
                  if (!context.mounted) return;
                  if (f != null) setState(() => additionalDocFile = f);
                },
                onClear: () => setState(() => additionalDocFile = null),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: partnerCodeCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Channel Partner / Referral Code (Optional)',
                  hintText: 'e.g. DAN-PTR-XXXX (or leave blank / N/A)',
                ),
              ),
              const SizedBox(height: 10),
              CheckboxListTile(
                value: confirmed,
                activeColor: gold,
                checkColor: ink,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text('I confirm that the above information is accurate to the best of my knowledge. *', style: TextStyle(fontSize: 12.5)),
                onChanged: (v) => setState(() => confirmed = v ?? false),
              ),
              const SizedBox(height: 14),
              GoldButton(
                submitting ? 'Submitting Profile...' : 'Submit Profile & Unlock Deals',
                icon: Icons.verified_user_outlined,
                onTap: submitting
                    ? null
                    : () async {
                        if (fullNameCtrl.text.trim().isEmpty ||
                            emailCtrl.text.trim().isEmpty ||
                            !emailCtrl.text.contains('@') ||
                            phoneCtrl.text.trim().length < 10 ||
                            linkedinCtrl.text.trim().isEmpty ||
                            countryCtrl.text.trim().isEmpty ||
                            stateCtrl.text.trim().isEmpty ||
                            priorCtrl.text.trim().isEmpty ||
                            selectedSectors.isEmpty) {
                          _toast(context, 'Please fill in all required (*) fields.');
                          return;
                        }
                        if (!confirmed) {
                          _toast(context, 'Please confirm that the information is accurate.');
                          return;
                        }
                        setState(() => submitting = true);
                        final sectorsList = selectedSectors
                            .map((s) => s == 'Other' && otherSectorCtrl.text.trim().isNotEmpty ? otherSectorCtrl.text.trim() : s)
                            .toList();
                        final res = await BackendService.submitInvestorRegistration(
                          fullName: fullNameCtrl.text.trim(),
                          email: emailCtrl.text.trim(),
                          phone: phoneCtrl.text.trim(),
                          linkedin: linkedinCtrl.text.trim(),
                          country: countryCtrl.text.trim(),
                          state: stateCtrl.text.trim(),
                          accredited: accredited,
                          experience: experience,
                          investmentRange: range,
                          sectors: sectorsList,
                          priorInvestments: priorCtrl.text.trim(),
                          partnerCode: partnerCodeCtrl.text.trim(),
                          investorProfileFile: investorProfileFile?.toUploadJson(),
                          companyProfileFile: companyProfileFile?.toUploadJson(),
                          additionalDocFile: additionalDocFile?.toUploadJson(),
                        );
                        if (!context.mounted) return;
                        if (FirebaseService.isReady) {
                          await FirebaseService.saveInvestorProfile(app.userId, {
                            'fullName': fullNameCtrl.text.trim(),
                            'email': emailCtrl.text.trim(),
                            'phone': phoneCtrl.text.trim(),
                            'linkedin': linkedinCtrl.text.trim(),
                            'country': countryCtrl.text.trim(),
                            'state': stateCtrl.text.trim(),
                            'accredited': accredited,
                            'experience': experience,
                            'investmentRange': range,
                            'sectors': sectorsList,
                            'priorInvestments': priorCtrl.text.trim(),
                            'partnerCode': partnerCodeCtrl.text.trim(),
                          });
                        }
                        if (!context.mounted) return;
                        app.completeInvestorRegistration();
                        setState(() => submitting = false);
                        Navigator.pop(context);
                        if (res['success'] == false) {
                          _toast(context, 'Profile saved locally (${res['error']}). Live syndicates unlocked!');
                        } else {
                          _toast(context, 'Investor profile verified! Live syndicates unlocked.');
                        }
                      },
              ),
              const SizedBox(height: 12),
            ]),
          ),
        ),
      ]),
    );
  }
}

// ── Founder Application Sheet ──────────────────────────────────────────────
void showApplicationSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => const _ApplicationSheetContent(),
  );
}

class _ApplicationSheetContent extends StatefulWidget {
  const _ApplicationSheetContent();

  @override
  State<_ApplicationSheetContent> createState() => _ApplicationSheetContentState();
}

class _ApplicationSheetContentState extends State<_ApplicationSheetContent> {
  late final TextEditingController fullNameCtrl;
  late final TextEditingController emailCtrl;
  late final TextEditingController phoneCtrl;
  final linkedinCtrl = TextEditingController();
  final brandNameCtrl = TextEditingController();
  final registeredNameCtrl = TextEditingController();
  final estYearCtrl = TextEditingController(text: '2024');
  final websiteCtrl = TextEditingController();
  final countryCtrl = TextEditingController(text: 'India');
  final stateCtrl = TextEditingController(text: 'Delhi');
  final cityCtrl = TextEditingController(text: 'New Delhi');
  final askCtrl = TextEditingController();
  final revenueCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final socialCtrl = TextEditingController();
  final commentsCtrl = TextEditingController();
  final partnerCodeCtrl = TextEditingController();
  String sector = 'AI';
  String stage = 'Seed';
  PickedFileData? pitchDeckFile;
  PickedFileData? financialModelFile;
  bool confirmed = false;
  bool submitting = false;

  @override
  void initState() {
    super.initState();
    fullNameCtrl = TextEditingController(text: app.name);
    emailCtrl = TextEditingController(text: app.userEmail);
    phoneCtrl = TextEditingController(text: app.userPhone);
  }

  @override
  void dispose() {
    fullNameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    linkedinCtrl.dispose();
    brandNameCtrl.dispose();
    registeredNameCtrl.dispose();
    estYearCtrl.dispose();
    websiteCtrl.dispose();
    countryCtrl.dispose();
    stateCtrl.dispose();
    cityCtrl.dispose();
    askCtrl.dispose();
    revenueCtrl.dispose();
    descCtrl.dispose();
    socialCtrl.dispose();
    commentsCtrl.dispose();
    partnerCodeCtrl.dispose();
    super.dispose();
  }

  String _formatUrl(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return '';
    return t.startsWith(RegExp(r'https?://', caseSensitive: false)) ? t : 'https://$t';
  }

  Widget _sectionLabel(String title) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(title, style: const TextStyle(color: gold, fontSize: 11, letterSpacing: 1.4, fontWeight: FontWeight.bold)),
      );

  Widget _fileUploadBox({
    required String label,
    required String hint,
    required IconData icon,
    required PickedFileData? file,
    required VoidCallback onPick,
    required VoidCallback onClear,
  }) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: ink,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: file != null ? gold : line),
        ),
        child: Row(children: [
          Icon(icon, color: gold, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 2),
              Text(
                file != null
                    ? '${file.filename} (${(file.sizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB)'
                    : hint,
                style: TextStyle(color: file != null ? goldHi : muted, fontSize: 11.5),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ]),
          ),
          if (file != null)
            IconButton(
              icon: const Icon(Icons.close, color: muted, size: 18),
              onPressed: onClear,
            ),
          OutlinedButton(
            onPressed: onPick,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: gold),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            child: Text(file != null ? 'Change' : 'Choose File', style: const TextStyle(color: gold, fontSize: 11.5, fontWeight: FontWeight.bold)),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      padding: EdgeInsets.only(left: 20, right: 20, top: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: gold),
            tooltip: 'Back',
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 4),
          Expanded(child: Text('Apply for Funding', style: serif(22))),
          IconButton(icon: const Icon(Icons.close, color: muted), onPressed: () => Navigator.pop(context)),
        ]),
        const Padding(
          padding: EdgeInsets.only(left: 12),
          child: Text('Please share details about your startup, traction, and funding requirements.', style: TextStyle(color: muted, fontSize: 12)),
        ),
        const Divider(color: line, height: 18),
        Expanded(
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _sectionLabel('FOUNDER DETAILS'),
              TextField(controller: fullNameCtrl, decoration: const InputDecoration(labelText: 'Full Name *', hintText: 'e.g. John Doe')),
              const SizedBox(height: 10),
              TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email ID *', hintText: 'e.g. john.doe@example.com')),
              const SizedBox(height: 10),
              TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Contact No. *', hintText: 'e.g. +91 98765 43210')),
              const SizedBox(height: 10),
              TextField(controller: linkedinCtrl, decoration: const InputDecoration(labelText: 'Founder LinkedIn Profile Link *', hintText: 'https://linkedin.com/in/username')),

              _sectionLabel('COMPANY PROFILE'),
              TextField(controller: brandNameCtrl, decoration: const InputDecoration(labelText: 'Company Brand Name *', hintText: 'e.g. Acme Corporation')),
              const SizedBox(height: 10),
              TextField(controller: registeredNameCtrl, decoration: const InputDecoration(labelText: 'Company Registered Name *', hintText: 'e.g. Acme Private Limited')),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextField(controller: estYearCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Establishment Year *', hintText: 'e.g. 2023'))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: websiteCtrl, decoration: const InputDecoration(labelText: 'Website Name *', hintText: 'e.g. www.acme.com'))),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextField(controller: countryCtrl, decoration: const InputDecoration(labelText: 'Country *', hintText: 'India'))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: stateCtrl, decoration: const InputDecoration(labelText: 'State *', hintText: 'Delhi'))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: cityCtrl, decoration: const InputDecoration(labelText: 'City *', hintText: 'New Delhi'))),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: sector,
                    dropdownColor: card,
                    decoration: const InputDecoration(labelText: 'Sector'),
                    items: ['AI', 'FinTech', 'HealthTech', 'B2B SaaS', 'CleanTech', 'D2C']
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => setState(() => sector = v ?? 'AI'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: stage,
                    dropdownColor: card,
                    decoration: const InputDecoration(labelText: 'Stage'),
                    items: ['Pre-seed', 'Seed', 'Pre-Series A', 'Series A']
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => setState(() => stage = v ?? 'Seed'),
                  ),
                ),
              ]),

              _sectionLabel('FINANCIALS & FUNDING DETAILS'),
              TextField(controller: askCtrl, decoration: const InputDecoration(labelText: 'Funding Requirement (in INR) *', hintText: 'e.g. ₹50,000,000 or 50 Lakhs')),
              const SizedBox(height: 10),
              TextField(controller: revenueCtrl, decoration: const InputDecoration(labelText: 'Company Revenue (in INR) *', hintText: 'e.g. ₹10 Lakhs Annualized / Pre-revenue')),
              const SizedBox(height: 12),
              _fileUploadBox(
                label: 'Pitch Deck *',
                hint: 'Accepts: PDF, PPT, PPTX - Max 10 MB',
                icon: Icons.folder_open_outlined,
                file: pitchDeckFile,
                onPick: () async {
                  final picked = await pickDocumentFile(allowedExtensions: ['.pdf', '.ppt', '.pptx']);
                  if (!context.mounted) return;
                  if (picked != null) {
                    setState(() => pitchDeckFile = picked);
                  } else {
                    _toast(context, 'Select a PDF, PPT, or PPTX file under 10 MB.');
                  }
                },
                onClear: () => setState(() => pitchDeckFile = null),
              ),
              const SizedBox(height: 10),
              _fileUploadBox(
                label: "Company's Financial Model",
                hint: 'Accepts: PDF, XLSX - Max 10 MB',
                icon: Icons.bar_chart_outlined,
                file: financialModelFile,
                onPick: () async {
                  final picked = await pickDocumentFile(allowedExtensions: ['.pdf', '.xlsx']);
                  if (!context.mounted) return;
                  if (picked != null) {
                    setState(() => financialModelFile = picked);
                  } else {
                    _toast(context, 'Select a PDF or XLSX file under 10 MB.');
                  }
                },
                onClear: () => setState(() => financialModelFile = null),
              ),

              _sectionLabel('BUSINESS PITCH & SOCIAL PRESENCE'),
              TextField(
                controller: descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description About Company and Revenue Model *',
                  hintText: 'Brief summary of what your business does and how it generates revenue...',
                ),
              ),
              const SizedBox(height: 10),
              TextField(controller: socialCtrl, decoration: const InputDecoration(labelText: 'Social Media Links (If available)', hintText: 'e.g. Twitter/X, Instagram URLs')),
              const SizedBox(height: 10),
              TextField(controller: commentsCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Any Comments / Suggestions (Optional)', hintText: 'Write any specific message, requirements, or queries...')),
              const SizedBox(height: 10),
              TextField(
                controller: partnerCodeCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Channel Partner / Referral Code (Optional)',
                  hintText: 'e.g. DAN-PTR-XXXX (leave blank or N/A if none)',
                ),
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                value: confirmed,
                activeColor: gold,
                checkColor: ink,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text('I confirm that all details provided are correct and accurate. *', style: TextStyle(fontSize: 12.5)),
                onChanged: (v) => setState(() => confirmed = v ?? false),
              ),
              const SizedBox(height: 16),
              GoldButton(
                submitting ? 'Submitting to DAN Committee...' : 'Submit Funding Application',
                icon: Icons.upload_file,
                onTap: submitting
                    ? null
                    : () async {
                        if (fullNameCtrl.text.trim().isEmpty ||
                            emailCtrl.text.trim().isEmpty ||
                            !emailCtrl.text.contains('@') ||
                            phoneCtrl.text.trim().length < 10 ||
                            linkedinCtrl.text.trim().isEmpty ||
                            brandNameCtrl.text.trim().isEmpty ||
                            registeredNameCtrl.text.trim().isEmpty ||
                            estYearCtrl.text.trim().isEmpty ||
                            websiteCtrl.text.trim().isEmpty ||
                            askCtrl.text.trim().isEmpty ||
                            revenueCtrl.text.trim().isEmpty ||
                            descCtrl.text.trim().isEmpty) {
                          _toast(context, 'Please fill in all required (*) fields.');
                          return;
                        }
                        if (!confirmed) {
                          _toast(context, 'Please confirm that all details provided are accurate.');
                          return;
                        }
                        setState(() => submitting = true);
                        final digits = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(askCtrl.text.trim());
                        final num targetAmt = digits != null ? (num.tryParse(digits.group(1)!) ?? 100) : 100;
                        final formattedWebsite = _formatUrl(websiteCtrl.text);
                        final formattedLinkedin = _formatUrl(linkedinCtrl.text);

                        final newStartup = Startup(
                          id: 's_${DateTime.now().millisecondsSinceEpoch}',
                          name: brandNameCtrl.text.trim(),
                          sector: sector,
                          stage: stage,
                          target: targetAmt,
                          status: 'pending',
                          owner: fullNameCtrl.text.trim(),
                          overview: descCtrl.text.trim(),
                          problem: 'Funding Requirement: ${askCtrl.text.trim()} | Revenue: ${revenueCtrl.text.trim()}',
                          solution: 'Registered: ${registeredNameCtrl.text.trim()} (Est. ${estYearCtrl.text.trim()})',
                          team: ['${fullNameCtrl.text.trim()} — Founder'],
                        );
                        app.apply(newStartup);

                        final res = await BackendService.submitFounderApplication(
                          fullName: fullNameCtrl.text.trim(),
                          email: emailCtrl.text.trim(),
                          phone: phoneCtrl.text.trim(),
                          founderLinkedin: formattedLinkedin,
                          companyName: brandNameCtrl.text.trim(),
                          companyRegisteredName: registeredNameCtrl.text.trim(),
                          establishmentYear: estYearCtrl.text.trim(),
                          businessSector: sector,
                          companyStage: stage,
                          askAmount: askCtrl.text.trim(),
                          companyRevenue: revenueCtrl.text.trim(),
                          companyWebsite: formattedWebsite,
                          country: countryCtrl.text.trim(),
                          state: stateCtrl.text.trim(),
                          city: cityCtrl.text.trim(),
                          companyDescription: descCtrl.text.trim(),
                          socialLinks: socialCtrl.text.trim(),
                          comments: commentsCtrl.text.trim(),
                          partnerCode: partnerCodeCtrl.text.trim(),
                          pitchDeckFile: pitchDeckFile?.toUploadJson(),
                          financialModelFile: financialModelFile?.toUploadJson(),
                        );
                        if (!context.mounted) return;
                        setState(() => submitting = false);
                        Navigator.pop(context);
                        if (res['success'] == false) {
                          _toast(context, 'Saved locally, backend sync warning: ${res['error']}');
                        } else {
                          _toast(context, 'Application for ${newStartup.name} submitted & synced to DAN Committee!');
                        }
                      },
              ),
              const SizedBox(height: 12),
            ]),
          ),
        ),
      ]),
    );
  }
}

// ── Members Page (Role-Based Directory & Networking) ───────────────────────
class MembersPage extends StatefulWidget {
  const MembersPage({super.key});

  @override
  State<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends State<MembersPage> {
  String filterRole = 'All';
  final searchCtrl = TextEditingController();
  String searchQuery = '';

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (_, __) {
          final r = app.role ?? Role.investor;
          final q = searchQuery.toLowerCase().trim();

          final filteredMembers = app.members.where((m) {
            final matchRole = switch (filterRole) {
              'All' => true,
              'Investors' => m.roleType == 'Investor' || m.roleType == 'Angel Investor',
              'Founders' => m.roleType == 'Founder',
              'Mentors' => m.roleType == 'Venture Mentor',
              _ => true,
            };
            final matchSearch = q.isEmpty ||
                m.name.toLowerCase().contains(q) ||
                m.roleType.toLowerCase().contains(q) ||
                m.tagline.toLowerCase().contains(q) ||
                m.sectors.any((sec) => sec.toLowerCase().contains(q));
            return matchRole && matchSearch;
          }).toList();

          final postInterests = [for (final p in app.posts) for (final n in p.interested) (n, p.startup ?? p.title)];
          final dealCommitments = [for (final s in app.startups) for (final c in s.committers) (c, s.name)];

          return page([
            Text('Network Members', style: serif(32)),
            const SizedBox(height: 4),
            Text(
              r == Role.operator
                  ? 'Manage accredited investors, portfolio founders & trigger syndicate intros.'
                  : (r == Role.founder ? 'Connect with active investors & book sessions with domain mentors.' : 'Browse syndicate peers, lead investors & portfolio founders.'),
              style: const TextStyle(color: muted, fontSize: 13),
            ),
            const SizedBox(height: 16),

            // Live Search Bar
            TextField(
              controller: searchCtrl,
              onChanged: (v) => setState(() => searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search members by name, sector, or role...',
                hintStyle: const TextStyle(color: muted, fontSize: 13),
                prefixIcon: const Icon(Icons.search, color: gold, size: 20),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: muted, size: 18),
                        onPressed: () {
                          searchCtrl.clear();
                          setState(() => searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: card,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: line)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: line)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: gold)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
            const SizedBox(height: 14),

            // Role Filters
            Wrap(spacing: 8, children: [
              for (final cat in ['All', 'Investors', 'Founders', 'Mentors'])
                ChoiceChip(
                  label: Text(cat),
                  selected: filterRole == cat,
                  selectedColor: gold,
                  labelStyle: TextStyle(color: filterRole == cat ? ink : Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                  onSelected: (_) => setState(() => filterRole = cat),
                ),
            ]),
            const SizedBox(height: 16),

            // Member Cards
            if (filteredMembers.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 36),
                child: Center(
                  child: Column(children: [
                    const Icon(Icons.person_search_outlined, color: muted, size: 40),
                    const SizedBox(height: 10),
                    Text('No members match "$searchQuery".', style: const TextStyle(color: muted, fontSize: 13.5)),
                  ]),
                ),
              )
            else
              for (final m in filteredMembers)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => MemberProfilePage(m)),
                  ),
                  child: Panel(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        ClipOval(
                          child: Image.asset(
                            _memberAvatarPath(m),
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => CircleAvatar(
                              radius: 22,
                              backgroundColor: gold.withValues(alpha: 0.15),
                              child: Text(m.name[0], style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 18)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Expanded(child: Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                              Tag(m.kycStatus),
                            ]),
                            const SizedBox(height: 2),
                            Text(m.roleType, style: const TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.w600)),
                          ]),
                        ),
                      ]),
                      const SizedBox(height: 10),
                      Text(m.tagline, style: const TextStyle(color: muted, fontSize: 12.5, height: 1.4)),
                      const SizedBox(height: 10),
                      Wrap(spacing: 6, runSpacing: 6, children: [
                        for (final sec in m.sectors)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(12), border: Border.all(color: line)),
                            child: Text(sec, style: const TextStyle(color: Colors.white, fontSize: 11)),
                          ),
                      ]),
                      const Divider(color: line, height: 20),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text('Cheque: ${m.ticketSize}', style: const TextStyle(color: muted, fontSize: 11.5)),
                        if (r == Role.operator)
                          OutlinedButton(
                            onPressed: () => _triggerIntroModal(context, m),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: gold),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                            ),
                            child: const Text('Trigger 3-Way Intro', style: TextStyle(color: gold, fontSize: 12)),
                          )
                        else if (r == Role.founder)
                          OutlinedButton(
                            onPressed: () => _triggerIntroModal(context, m),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: gold),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                            ),
                            child: Text(m.roleType == 'Venture Mentor' ? 'Book Advisory' : 'Request Intro', style: const TextStyle(color: gold, fontSize: 12)),
                          )
                        else
                          OutlinedButton(
                            onPressed: () => _triggerIntroModal(context, m),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: gold),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                            ),
                            child: const Text('Request Co-Invest', style: TextStyle(color: gold, fontSize: 12)),
                          ),
                      ]),
                    ]),
                  ),
                ),

            const Head('Syndicate commitments', 'Live capital allocation'),
            if (dealCommitments.isEmpty)
              const Panel(child: Text('No capital commitments recorded yet.', style: TextStyle(color: muted)))
            else
              for (final (c, s) in dealCommitments)
                Panel(
                  child: Row(children: [
                    Icon(c.contains('Requested') ? Icons.pending_outlined : Icons.check_circle, color: gold),
                    const SizedBox(width: 12),
                    Expanded(child: Text('$c  →  $s', style: const TextStyle(fontWeight: FontWeight.w600))),
                    Tag(c.contains('Requested') ? 'Requested' : 'Committed'),
                  ]),
                ),

            const Head('Spotlight interest', 'Who wants a founder intro'),
            if (postInterests.isEmpty)
              const Panel(child: Text('No interest expressed yet.', style: TextStyle(color: muted)))
            else
              for (final (n, s) in postInterests)
                Panel(
                  child: Row(children: [
                    const Icon(Icons.person_outline, color: gold),
                    const SizedBox(width: 12),
                    Expanded(child: Text('${app.resolveDisplayName(n)}  →  $s')),
                    const Tag('Intro'),
                  ]),
                ),
          ]);
        },
      );

  static void _triggerIntroModal(BuildContext context, Member m) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => _IntroModalSheet(member: m),
    );
  }
}

class _IntroModalSheet extends StatefulWidget {
  final Member member;
  const _IntroModalSheet({required this.member});

  @override
  State<_IntroModalSheet> createState() => _IntroModalSheetState();
}

class _IntroModalSheetState extends State<_IntroModalSheet> {
  final noteCtrl = TextEditingController();

  @override
  void dispose() {
    noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.member;
    return Padding(
      padding: EdgeInsets.fromLTRB(22, 22, 22, MediaQuery.of(context).viewInsets.bottom + 22),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Connect with ${m.name}', style: serif(24)),
        const SizedBox(height: 4),
        Text('${m.roleType} · ${m.tagline}', style: const TextStyle(color: muted, fontSize: 12)),
        const SizedBox(height: 18),
        TextField(
          controller: noteCtrl,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Add an intro note (e.g. Co-investment discussion in CleanTech or GTM guidance)...',
            hintStyle: const TextStyle(color: muted, fontSize: 12.5),
            filled: true,
            fillColor: ink,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: line)),
          ),
        ),
        const SizedBox(height: 18),
        GoldButton('Send Connection Request', icon: Icons.send, onTap: () {
          app.requestIntro(m, noteCtrl.text.trim().isEmpty ? 'Direct Network Inquiry' : noteCtrl.text.trim());
          Navigator.pop(context);
          danToast(context, 'Connection note sent to ${m.name}! The DAN desk will facilitate.');
        }),
      ]),
    );
  }
}

String _memberAvatarPath(Member m) {
  switch (m.id) {
    case 'm1':
      return 'assets/img/avatar-1.webp';
    case 'm2':
      return 'assets/img/avatar-2.webp';
    case 'm3':
      return 'assets/img/avatar-3.webp';
    case 'm4':
      return 'assets/img/avatar-4.webp';
    case 'm5':
      return 'assets/img/avatar-5.webp';
    default:
      return 'assets/img/raushan-1.jpg';
  }
}

class MemberProfilePage extends StatelessWidget {
  final Member member;
  const MemberProfilePage(this.member, {super.key});

  @override
  Widget build(BuildContext context) {
    final m = member;
    final r = app.role ?? Role.investor;

    return Scaffold(
      appBar: AppBar(
        title: Text(m.name, style: serif(20)),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: gold),
            tooltip: 'Share Profile',
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: 'https://delhiangelnetwork.in/members/${m.id}'));
              if (context.mounted) {
                danToast(context, 'Member profile link copied to clipboard!');
              }
            },
          ),
        ],
      ),
      body: page([
        Panel(
          glow: m.isLead,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              ClipOval(
                child: Image.asset(
                  _memberAvatarPath(m),
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => CircleAvatar(
                    radius: 30,
                    backgroundColor: gold.withValues(alpha: 0.18),
                    child: Text(m.name[0], style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 26)),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(m.name, style: serif(22))),
                    Tag(m.kycStatus),
                  ]),
                  const SizedBox(height: 4),
                  Row(children: [
                    Text(m.roleType, style: const TextStyle(color: gold, fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(10), border: Border.all(color: line)),
                      child: Text('${m.planTier} Tier', style: const TextStyle(color: muted, fontSize: 11)),
                    ),
                  ]),
                ]),
              ),
            ]),
            const SizedBox(height: 16),
            Text(m.tagline, style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.5)),
            const SizedBox(height: 14),
            Row(children: [
              const Icon(Icons.payments_outlined, color: gold, size: 18),
              const SizedBox(width: 8),
              Text(
                m.roleType == 'Founder' ? 'Target Round: ${m.ticketSize}' : 'Average Cheque: ${m.ticketSize}',
                style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ]),
          ]),
        ),

        const Head('Sector focus', 'Key domain investment thesis'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final s in m.sectors)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(14), border: Border.all(color: line)),
              child: Text(s, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)),
            ),
        ]),

        const Head('Deal history & portfolio', 'Syndicate participation'),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Total Deals Backed', style: TextStyle(color: muted, fontSize: 13)),
              Text('${m.dealsCount} Ventures', style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 15)),
            ]),
            const Divider(color: line, height: 20),
            const Text('Notable Syndicate Allocations:', style: TextStyle(color: muted, fontSize: 12)),
            const SizedBox(height: 10),
            Builder(builder: (_) {
              final dynamicDeals = app.startups
                  .where((s) => s.committers.any((c) => c.contains(m.name)) || s.founder == m.name || s.owner == m.name)
                  .map((s) => s.name)
                  .toList();
              if (dynamicDeals.isEmpty) {
                return const Text('No syndicate allocations recorded yet.', style: TextStyle(color: muted, fontSize: 12));
              }
              return Wrap(spacing: 8, runSpacing: 8, children: [
                for (final comp in dynamicDeals)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(12), border: Border.all(color: line)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.verified, color: gold, size: 14),
                      const SizedBox(width: 6),
                      Text(comp, style: const TextStyle(color: Colors.white, fontSize: 12)),
                    ]),
                  ),
              ]);
            }),
          ]),
        ),

        const SizedBox(height: 12),
        if (r == Role.operator)
          GoldButton(
            'Dispatch 3-Way Introduction',
            icon: Icons.send_rounded,
            onTap: () => _MembersPageState._triggerIntroModal(context, m),
          )
        else if (r == Role.founder)
          GoldButton(
            m.roleType == 'Venture Mentor' ? 'Book Advisory Session' : 'Request Investor Intro',
            icon: m.roleType == 'Venture Mentor' ? Icons.calendar_month : Icons.send_rounded,
            onTap: () => _MembersPageState._triggerIntroModal(context, m),
          )
        else
          GoldButton(
            'Request Co-Investment Discussion',
            icon: Icons.handshake_outlined,
            onTap: () => _MembersPageState._triggerIntroModal(context, m),
          ),
      ]),
    );
  }
}

// ── Plans Page ─────────────────────────────────────────────────────────────
class PlansPage extends StatefulWidget {
  const PlansPage({super.key});

  @override
  State<PlansPage> createState() => _PlansPageState();
}

class _PlansPageState extends State<PlansPage> {
  static const plans = [
    ('Silver Investor', '₹9,999', ['Access to pitch sessions', 'Community feed & deal alerts', 'Quarterly investor invites']),
    ('Gold Investor', '₹24,999', ['Everything in Silver', '30 Curated startup opportunities/mo', 'Guaranteed round allocation rights']),
    ('Platinum Investor', '₹49,999', ['Everything in Gold', 'Pre-emptive first-look allocation', '100 Curated deals/mo & LP desk']),
    ('Elite Investor Club', '₹99,999', ['Unlimited curated startup dealflow', 'Zero carry SPV allocations', 'Private investor dinners with founders', 'VIP Dedicated Concierge Desk']),
  ];

  static const faqs = [
    ('Who can apply for membership?', 'Membership is open to verified accredited investors, family offices, tech CXOs, successful founders, and corporate executives.'),
    ('Do I need prior startup investment experience?', 'No prior startup investing experience is required. DAN provides lead due diligence audits, valuation reports, and SEBI Cat-I SPVs to streamline your investment journey.'),
    ('How long does syndicate approval take?', 'From pitch room review to soft commitments and escrow closing, our automated SPV banking flow delivers capital in under 14 days.'),
    ('Can I upgrade my plan later?', 'Yes, you can upgrade your membership tier at any time from your account desk.'),
  ];

  final expandedFaqs = <int>{};

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (_, __) => page([
          Text('Plans', style: serif(32)),
          const SizedBox(height: 4),
          const Text("Join India's leading investor network.", style: TextStyle(color: muted)),
          const SizedBox(height: 18),
          for (final p in plans)
            Panel(
              glow: p.$1.startsWith('Platinum') || app.activePlan == p.$1,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(p.$1, style: serif(21))),
                  if (app.activePlan == p.$1)
                    const Tag('Active Plan ✓')
                  else if (p.$1.startsWith('Platinum'))
                    const Tag('Most Active'),
                ]),
                const SizedBox(height: 6),
                Text(p.$2, style: serif(30, c: gold)),
                const SizedBox(height: 10),
                for (final b in p.$3)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(children: [const Icon(Icons.check, color: gold, size: 16), const SizedBox(width: 8), Expanded(child: Text(b, style: const TextStyle(color: muted)))]),
                  ),
                const SizedBox(height: 10),
                GoldButton(
                  app.activePlan == p.$1 ? 'Current Plan (${p.$1.split(' ').first})' : 'Choose ${p.$1.split(' ').first}',
                  onTap: () => showMembershipCheckoutSheet(context, p.$1, p.$2),
                ),
              ]),
            ),
          const Head('FAQ', 'Common questions'),
          for (var i = 0; i < faqs.length; i++)
            GestureDetector(
              onTap: () => setState(() => expandedFaqs.contains(i) ? expandedFaqs.remove(i) : expandedFaqs.add(i)),
              child: Panel(
                pad: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(faqs[i].$1, style: const TextStyle(fontWeight: FontWeight.w600))),
                    Icon(expandedFaqs.contains(i) ? Icons.remove : Icons.add, color: gold),
                  ]),
                  if (expandedFaqs.contains(i)) ...[
                    const SizedBox(height: 10),
                    Text(faqs[i].$2, style: const TextStyle(color: muted, fontSize: 13, height: 1.45)),
                  ],
                ]),
              ),
            ),
        ]),
      );
}

void showMembershipCheckoutSheet(BuildContext context, String tier, String price) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => _MembershipCheckoutSheet(tier: tier, price: price),
  );
}

class _MembershipCheckoutSheet extends StatefulWidget {
  final String tier;
  final String price;
  const _MembershipCheckoutSheet({required this.tier, required this.price});

  @override
  State<_MembershipCheckoutSheet> createState() => _MembershipCheckoutSheetState();
}

class _MembershipCheckoutSheetState extends State<_MembershipCheckoutSheet> {
  late final TextEditingController nameCtrl;
  late final TextEditingController emailCtrl;
  late final TextEditingController phoneCtrl;
  late final TextEditingController refCtrl;
  bool submitting = false;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: app.name);
    emailCtrl = TextEditingController(text: app.userEmail);
    phoneCtrl = TextEditingController(text: app.userPhone);
    refCtrl = TextEditingController();
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    refCtrl.dispose();
    super.dispose();
  }

  int _priceInPaise(String priceText, String ref) {
    final digits = priceText.replaceAll(RegExp(r'[^0-9]'), '');
    var inr = int.tryParse(digits) ?? 24999;
    if (ref == 'INVEST50') inr = (inr * 0.5).round();
    if (ref == 'INVEST100') inr = 0;
    return inr * 100;
  }

  Future<void> _handlePurchase() async {
    if (submitting) return;
    if (nameCtrl.text.trim().isEmpty || emailCtrl.text.trim().isEmpty) {
      _toast(context, 'Please enter name and email');
      return;
    }
    if (phoneCtrl.text.trim().length < 10) {
      _toast(context, 'Please enter a valid 10-digit phone number');
      return;
    }

    setState(() => submitting = true);
    final ref = refCtrl.text.trim().toUpperCase();
    final fullName = nameCtrl.text.trim();
    final email = emailCtrl.text.trim();
    final phone = phoneCtrl.text.trim();

    final res = await BackendService.submitMembershipApplication(
      tier: widget.tier,
      fullName: fullName,
      email: email,
      phone: phone,
      referralCode: ref,
      notes: 'Requested tier ${widget.tier} at ${widget.price} / year. Promo: $ref',
    );

    if (!mounted) return;

    if (res['success'] == false) {
      setState(() => submitting = false);
      _toast(context, res['error']?.toString() ?? 'Could not initiate membership checkout.');
      return;
    }

    // 100% waiver path (e.g. INVEST100)
    if (res['paymentSkipped'] == true || res['membershipId'] != null) {
      final memId = res['membershipId']?.toString() ?? 'DAN-MEM-${DateTime.now().millisecondsSinceEpoch % 100000}';
      final recNo = res['receiptNo']?.toString() ?? 'DAN-REC-WAIVED';
      app.activateMembershipPlan(
        plan: widget.tier,
        membershipId: memId,
        receiptNo: recNo,
        paymentId: 'Waived ($ref)',
      );
      setState(() => submitting = false);
      Navigator.pop(context);
      _toast(context, '${widget.tier} activated! ID: $memId');
      return;
    }

    // Razorpay payment flow
    final orderId = res['orderId']?.toString() ?? '';
    final keyId = (res['keyId']?.toString().isNotEmpty ?? false)
        ? res['keyId'].toString()
        : BackendService.razorpayKeyId;
    final amountPaise = (res['amount'] is int) ? res['amount'] as int : _priceInPaise(widget.price, ref);

    final rzpResult = await openRazorpayCheckout(
      keyId: keyId,
      amountPaise: amountPaise,
      currency: res['currency']?.toString() ?? 'INR',
      orderId: orderId,
      name: 'Delhi Angel Network',
      description: 'Membership - ${widget.tier}',
      prefillName: fullName,
      prefillEmail: email,
      prefillContact: phone,
    );

    if (!mounted) return;

    if (rzpResult['success'] != true) {
      setState(() => submitting = false);
      _toast(context, rzpResult['error']?.toString() ?? 'Payment cancelled.');
      return;
    }

    final paymentId = rzpResult['razorpay_payment_id']?.toString() ?? '';
    final rzpOrderId = rzpResult['razorpay_order_id']?.toString() ?? orderId;
    final signature = rzpResult['razorpay_signature']?.toString() ?? '';

    String memId = 'DAN-MEM-${DateTime.now().millisecondsSinceEpoch % 100000}';
    String recNo = 'DAN-REC-${DateTime.now().millisecondsSinceEpoch % 100000}';
    if (signature.isNotEmpty && rzpOrderId.isNotEmpty) {
      final verifyRes = await BackendService.verifyMembershipPayment(
        paymentId: paymentId,
        orderId: rzpOrderId,
        signature: signature,
      );
      if (verifyRes['membershipId'] != null) {
        memId = verifyRes['membershipId'].toString();
      }
      if (verifyRes['receiptNo'] != null) {
        recNo = verifyRes['receiptNo'].toString();
      }
    }

    if (!mounted) return;
    app.activateMembershipPlan(
      plan: widget.tier,
      membershipId: memId,
      receiptNo: recNo,
      paymentId: paymentId,
    );
    setState(() => submitting = false);
    Navigator.pop(context);
    _toast(context, '${widget.tier} activated! Membership ID: $memId');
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
            Expanded(child: Text('Join ${widget.tier}', style: serif(22))),
            IconButton(icon: const Icon(Icons.close, color: muted), onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 4),
          Text('Annual Membership Subscription: ${widget.price} / Year', style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 16),
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
          const SizedBox(height: 12),
          TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email Address')),
          const SizedBox(height: 12),
          TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Mobile Number')),
          const SizedBox(height: 12),
          TextField(
            controller: refCtrl,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Referral / Promo Code (Optional)',
              hintText: 'e.g. INVEST100 (100% Fee Waiver) or INVEST50',
            ),
          ),
          const SizedBox(height: 20),
          GoldButton(
            submitting ? 'Processing Secure Checkout...' : 'Pay & Activate ${widget.tier.split(' ').first}',
            icon: Icons.lock_outline,
            onTap: submitting ? null : _handlePurchase,
          ),
        ]),
      ),
    );
  }
}

// ── Full Booking Manager (2 Tabs: Book New Session + My Scheduled Sessions)
void _toast(BuildContext c, String m) => danToast(c, m);

void bookMeeting(BuildContext context, {String? initialType, String? initialNote}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => _MeetingBookingSheet(initialType: initialType, initialNote: initialNote),
  );
}

class _MeetingBookingSheet extends StatefulWidget {
  final String? initialType;
  final String? initialNote;
  const _MeetingBookingSheet({this.initialType, this.initialNote});

  @override
  State<_MeetingBookingSheet> createState() => _MeetingBookingSheetState();
}

class _MeetingBookingSheetState extends State<_MeetingBookingSheet> {
  String meetingMode = 'online'; // 'online' (₹999) | 'inperson' (₹4,999)
  bool processing = false;
  bool paymentVerified = false;
  String verifiedPaymentId = '';

  Future<void> _initiateMeetingPayment(String mode) async {
    if (processing) return;
    setState(() {
      meetingMode = mode;
      processing = true;
    });

    final amountPaise = mode == 'inperson' ? 499900 : 99900;
    final desc = mode == 'inperson'
        ? '1-on-1 In-Person Meeting · Mr. Raushan Kumar'
        : '1-on-1 Online Meeting · Mr. Raushan Kumar';

    // Fast 5s timeout for order creation so Razorpay opens smoothly without hanging
    Map<String, dynamic> orderRes = const {};
    try {
      orderRes = await BackendService.meetingCreateOrder(meetingType: mode)
          .timeout(const Duration(seconds: 5), onTimeout: () => const {'success': false});
    } catch (_) {
      orderRes = const {'success': false};
    }
    if (!mounted) return;

    final orderId = orderRes['orderId']?.toString() ?? '';
    final keyId = (orderRes['keyId']?.toString().isNotEmpty ?? false)
        ? orderRes['keyId'].toString()
        : BackendService.razorpayKeyId;

    final rzp = await openRazorpayCheckout(
      keyId: keyId,
      amountPaise: (orderRes['amount'] is int) ? orderRes['amount'] as int : amountPaise,
      currency: orderRes['currency']?.toString() ?? 'INR',
      orderId: orderId,
      name: 'Delhi Angel Network',
      description: desc,
      prefillName: app.name,
      prefillEmail: app.userEmail,
      prefillContact: app.userPhone,
    );

    if (!mounted) return;

    if (rzp['success'] != true) {
      setState(() => processing = false);
      _toast(context, rzp['error']?.toString() ?? 'Payment cancelled.');
      return;
    }

    final payId = rzp['razorpay_payment_id']?.toString() ?? '';
    final rzpOrderId = rzp['razorpay_order_id']?.toString() ?? orderId;
    final sig = rzp['razorpay_signature']?.toString() ?? '';

    if (sig.isNotEmpty && rzpOrderId.isNotEmpty) {
      await BackendService.meetingVerifyPayment(
        paymentId: payId,
        orderId: rzpOrderId,
        signature: sig,
        meetingType: mode,
      );
    }

    if (!mounted) return;
    final label = mode == 'inperson' ? 'In-Person Meeting (₹4,999)' : 'Online Meeting (₹999)';
    app.book('$label · Paid ($payId)');
    setState(() {
      processing = false;
      paymentVerified = true;
      verifiedPaymentId = payId;
    });
    _toast(context, 'Payment verified! Opening Calendly scheduler...');
    await openCalendlyPopup(prefillName: app.name, prefillEmail: app.userEmail);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 22),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: gold),
              tooltip: 'Back',
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(width: 4),
            Expanded(child: Text('Book 1-on-1 Meeting', style: serif(22))),
            IconButton(icon: const Icon(Icons.close, color: muted), onPressed: () => Navigator.pop(context)),
          ]),
          const Padding(
            padding: EdgeInsets.only(left: 12),
            child: Text('SERIOUS BUILDERS ONLY · ONLINE ₹999 / IN-PERSON ₹4,999', style: TextStyle(color: gold, fontSize: 10.5, letterSpacing: 1.1, fontWeight: FontWeight.bold)),
          ),
          const Divider(color: line, height: 22),
          if (paymentVerified) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: gold.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: gold),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.verified, color: gold, size: 22),
                  const SizedBox(width: 10),
                  Expanded(child: Text('Pass Activated · $verifiedPaymentId', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
                ]),
                const SizedBox(height: 8),
                const Text('Your meeting pass is verified. Select your preferred date and time slot directly on Calendly.', style: TextStyle(color: muted, fontSize: 12.5)),
                const SizedBox(height: 14),
                GoldButton(
                  'Open Calendly Scheduler ↗',
                  icon: Icons.calendar_month,
                  onTap: () => openCalendlyPopup(prefillName: app.name, prefillEmail: app.userEmail),
                ),
              ]),
            ),
            const SizedBox(height: 16),
          ] else ...[
            Row(children: [
              Expanded(
                child: _modeCard(
                  mode: 'online',
                  title: 'Online Meeting',
                  subtitle: 'Google Meet · 30 mins',
                  price: '₹999',
                  icon: Icons.videocam_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _modeCard(
                  mode: 'inperson',
                  title: 'In-Person',
                  subtitle: 'New Delhi Office',
                  price: '₹4,999',
                  icon: Icons.location_on_outlined,
                ),
              ),
            ]),
            const SizedBox(height: 16),
            _SlideToPayTrack(
              key: ValueKey(meetingMode),
              label: meetingMode == 'inperson'
                  ? 'Slide to Pay In-Person · ₹4,999'
                  : 'Slide to Pay Online · ₹999',
              processing: processing,
              onComplete: () => _initiateMeetingPayment(meetingMode),
            ),
            const SizedBox(height: 10),
            const Center(
              child: Text(
                'Complete Razorpay payment to unlock Calendly scheduling.',
                style: TextStyle(color: muted, fontSize: 11.5),
              ),
            ),
          ],
        ]),
      ),
    );
  }

  Widget _modeCard({
    required String mode,
    required String title,
    required String subtitle,
    required String price,
    required IconData icon,
  }) {
    final active = meetingMode == mode;
    return GestureDetector(
      onTap: () => setState(() => meetingMode = mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: active ? gold.withValues(alpha: .12) : ink,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: active ? gold : line, width: active ? 1.5 : 1),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Icon(icon, color: active ? gold : muted, size: 20),
            Text(price, style: serif(18, c: gold)),
          ]),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(color: muted, fontSize: 11)),
        ]),
      ),
    );
  }
}

class _SlideToPayTrack extends StatefulWidget {
  final String label;
  final bool processing;
  final VoidCallback onComplete;

  const _SlideToPayTrack({
    super.key,
    required this.label,
    required this.processing,
    required this.onComplete,
  });

  @override
  State<_SlideToPayTrack> createState() => _SlideToPayTrackState();
}

class _SlideToPayTrackState extends State<_SlideToPayTrack> {
  double _drag = 0.0;

  @override
  void didUpdateWidget(covariant _SlideToPayTrack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.processing && oldWidget.processing) {
      _drag = 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (_, box) {
      final maxDrag = (box.maxWidth - 56).clamp(40.0, 600.0);
      return Container(
        height: 54,
        decoration: BoxDecoration(
          color: ink,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: gold.withValues(alpha: .55)),
        ),
        child: Stack(alignment: Alignment.centerLeft, children: [
          Center(
            child: Text(
              widget.processing ? 'Opening Razorpay Checkout...' : widget.label,
              style: const TextStyle(color: goldHi, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
          Positioned(
            left: 4 + _drag,
            child: GestureDetector(
              onHorizontalDragUpdate: widget.processing
                  ? null
                  : (details) {
                      setState(() {
                        _drag = (_drag + details.delta.dx).clamp(0.0, maxDrag);
                      });
                    },
              onHorizontalDragEnd: widget.processing
                  ? null
                  : (_) {
                      if (_drag >= maxDrag * 0.78) {
                        setState(() => _drag = maxDrag);
                        widget.onComplete();
                      } else {
                        setState(() => _drag = 0.0);
                      }
                    },
              child: Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(gradient: goldGrad, shape: BoxShape.circle),
                child: Icon(
                  widget.processing ? Icons.hourglass_top : Icons.arrow_forward_rounded,
                  color: slate,
                ),
              ),
            ),
          ),
        ]),
      );
    });
  }
}

// ── Notification Center (Date-Grouped Drawer) ──────────────────────────────
void showNotificationCenter(BuildContext context) {
  app.markNotificationsRead();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => Container(
        height: MediaQuery.of(ctx).size.height * 0.75,
        padding: const EdgeInsets.all(22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Notifications & Alerts', style: serif(24)),
            if (app.notifications.isNotEmpty)
              TextButton(
                onPressed: () {
                  app.clearNotifications();
                  set(() {});
                },
                child: const Text('Clear All', style: TextStyle(color: gold, fontSize: 12)),
              ),
          ]),
          const Divider(color: line, height: 20),
          Expanded(
            child: app.notifications.isEmpty
                ? const Center(child: Text('No new notifications.', style: TextStyle(color: muted)))
                : ListView.builder(
                    itemCount: app.notifications.length,
                    itemBuilder: (_, i) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(14), border: Border.all(color: line)),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Icon(Icons.notifications_active, color: gold, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(app.notifications[i].text, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4)),
                            const SizedBox(height: 4),
                            Text(app.notifications[i].timeAgo, style: const TextStyle(color: muted, fontSize: 10.5)),
                          ]),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.close, color: muted, size: 16),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          tooltip: 'Dismiss',
                          onPressed: () {
                            app.removeNotification(i);
                            set(() {});
                          },
                        ),
                      ]),
                    ),
                  ),
          ),
        ]),
      ),
    ),
  );
}
