import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'community.dart';
import 'home.dart';
import 'main.dart';
import 'more.dart';
import 'more_hub.dart';
import 'state.dart';
import 'ui.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with SingleTickerProviderStateMixin {
  int i = 0;
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  // Slot positions in the 5-column nav (index 2 is the centre FAB gap).
  static const _slots = 5;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final r = app.role ?? Role.investor;
          final (tab0Label, tab0Icon, tab0IconOn) = switch (r) {
            Role.investor => ('Home', Icons.home_outlined, Icons.home_rounded),
            Role.founder => ('Home', Icons.home_outlined, Icons.home_rounded),
            Role.operator => ('Desk', Icons.dashboard_outlined, Icons.dashboard_rounded),
          };
          final (tab1Label, tab1Icon, tab1IconOn) = switch (r) {
            Role.investor => ('Invest', Icons.paid_outlined, Icons.paid_rounded),
            Role.founder => ('Raise', Icons.bar_chart_rounded, Icons.bar_chart_rounded),
            Role.operator => ('Pipeline', Icons.account_tree_outlined, Icons.account_tree_rounded),
          };
          final fabLabel = switch (r) {
            Role.investor => 'Book Meeting',
            Role.founder => 'Book Meeting',
            Role.operator => 'Actions',
          };
          final fabIcon = switch (r) {
            Role.investor => Icons.calendar_month_outlined,
            Role.founder => Icons.calendar_month_outlined,
            Role.operator => Icons.bolt_rounded,
          };
          final (tab3Label, tab3Icon, tab3IconOn) = switch (r) {
            Role.investor => ('Community', Icons.forum_outlined, Icons.forum_rounded),
            Role.founder => ('Peers', Icons.forum_outlined, Icons.forum_rounded),
            Role.operator => ('Broadcast', Icons.campaign_outlined, Icons.campaign_rounded),
          };
          final (tab4Label, tab4Icon, tab4IconOn) = switch (r) {
            Role.investor => ('More', Icons.grid_view_outlined, Icons.grid_view_rounded),
            Role.founder => ('More', Icons.grid_view_outlined, Icons.grid_view_rounded),
            Role.operator => ('CRM', Icons.badge_outlined, Icons.badge_rounded),
          };

          final pages = [
            HomePage(go: (n) => setState(() => i = n)),
            DealsPage(r),
            const SizedBox(),
            const CommunityPage(),
            r == Role.operator ? const MembersPage() : const MoreHubPage(),
          ];

          return Scaffold(
            extendBody: true,
            backgroundColor: ink,
            body: IndexedStack(
              index: i,
              children: pages,
            ),
            bottomNavigationBar: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: SafeArea(
                top: false,
                child: Stack(clipBehavior: Clip.none, alignment: Alignment.bottomCenter, children: [
                  // glass bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                      child: Container(
                        height: 72,
                        decoration: BoxDecoration(
                          color: const Color(0xCC272C36),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: gold.withValues(alpha: .22)),
                        ),
                        child: LayoutBuilder(builder: (_, box) {
                          final w = box.maxWidth / _slots;
                          return Stack(children: [
                            // sliding gold indicator (spring-like, like the site's nav `.ind`)
                            AnimatedPositioned(
                              duration: const Duration(milliseconds: 480),
                              curve: const Cubic(.3, 1.3, .4, 1),
                              left: i * w + w * .2,
                              top: 0,
                              width: w * .6,
                              height: 3,
                              child: Container(decoration: const BoxDecoration(gradient: goldGrad, borderRadius: BorderRadius.vertical(bottom: Radius.circular(4)))),
                            ),
                            Row(children: [
                              _item(0, tab0Label, tab0Icon, tab0IconOn),
                              _item(1, tab1Label, tab1Icon, tab1IconOn),
                              const Expanded(child: SizedBox()),
                              _item(3, tab3Label, tab3Icon, tab3IconOn),
                              _item(4, tab4Label, tab4Icon, tab4IconOn),
                            ]),
                          ]);
                        }),
                      ),
                    ),
                  ),
                  // centre action with pulsing ring
                  Positioned(
                    bottom: 18,
                    child: Pressable(
                      onTap: () {
                        if (r == Role.operator) {
                          _showOperatorDeskSheet(context);
                        } else {
                          bookMeeting(context);
                        }
                      },
                      child: Column(children: [
                        RepaintBoundary(
                          child: SizedBox(
                            width: 84,
                            height: 70,
                            child: Stack(alignment: Alignment.center, children: [
                              AnimatedBuilder(
                                animation: _pulse,
                                builder: (_, __) => Container(
                                  width: 66 + 18 * _pulse.value,
                                  height: 66 + 18 * _pulse.value,
                                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: gold.withValues(alpha: .5 * (1 - _pulse.value)), width: 1.5)),
                                ),
                              ),
                              Container(
                                width: 62,
                                height: 62,
                                decoration: BoxDecoration(
                                  gradient: goldGrad,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: ink, width: 5),
                                  boxShadow: [BoxShadow(color: gold.withValues(alpha: .45), blurRadius: 24, spreadRadius: -2)],
                                ),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  child: Icon(
                                    fabIcon,
                                    key: ValueKey<Role>(r),
                                    color: slate,
                                    size: 26,
                                  ),
                                ),
                              ),
                            ]),
                          ),
                        ),
                        Text(fabLabel, style: sans(9.5, c: Colors.white, w: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),
          );
        },
      );

  void _showOperatorDeskSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: line, borderRadius: BorderRadius.circular(4)))),
          const SizedBox(height: 14),
          Text('DAN Operator Desk Actions', style: serif(22)),
          const SizedBox(height: 4),
          const Text('Quick syndication, deal vetting & communication tools.', style: TextStyle(color: muted, fontSize: 12.5)),
          const SizedBox(height: 16),
          ListTile(
            tileColor: ink,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: line)),
            leading: const Icon(Icons.campaign, color: gold),
            title: const Text('Publish Syndicate Post / Alert', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: const Text('Broadcast announcements, spotlights or deal alerts', style: TextStyle(color: muted, fontSize: 11)),
            trailing: const Icon(Icons.chevron_right, color: gold),
            onTap: () {
              Navigator.pop(ctx);
              composePost(context);
            },
          ),
          const SizedBox(height: 10),
          ListTile(
            tileColor: ink,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: line)),
            leading: const Icon(Icons.fact_check_outlined, color: gold),
            title: const Text('Review Deal Vetting Queue', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: const Text('Review pending applications and launch live rounds', style: TextStyle(color: muted, fontSize: 11)),
            trailing: const Icon(Icons.chevron_right, color: gold),
            onTap: () {
              Navigator.pop(ctx);
              setState(() => i = 1);
            },
          ),
          const SizedBox(height: 10),
          ListTile(
            tileColor: ink,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: line)),
            leading: const Icon(Icons.groups_outlined, color: gold),
            title: const Text('Trigger 3-Way Syndicate Intro', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: const Text('Connect accredited investors with portfolio founders', style: TextStyle(color: muted, fontSize: 11)),
            trailing: const Icon(Icons.chevron_right, color: gold),
            onTap: () {
              Navigator.pop(ctx);
              setState(() => i = 4);
            },
          ),
        ]),
      ),
    );
  }

  Widget _item(int n, String l, IconData off, IconData onIcon) {
    final on = i == n;
    return Expanded(
      child: Pressable(
        scale: .9,
        onTap: () => setState(() => i = n),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          AnimatedScale(
            scale: on ? 1.15 : 1,
            duration: const Duration(milliseconds: 350),
            curve: const Cubic(.3, 1.3, .4, 1),
            child: Icon(on ? onIcon : off, color: on ? gold : Colors.white70, size: 23),
          ),
          const SizedBox(height: 4),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 250),
            style: sans(10.5, c: on ? gold : Colors.white70, w: FontWeight.w700),
            child: Text(l),
          ),
        ]),
      ),
    );
  }
}
