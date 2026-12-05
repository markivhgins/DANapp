import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'main.dart';
import 'services/firebase_service.dart';
import 'state.dart';
import 'ui.dart';

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});
  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  String f = 'All';
  static const cats = ['All', 'Founder Spotlight', 'Deal Alert', 'Playbook', 'Announcement', 'Milestone', 'Discussion'];

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (_, __) {
          final list = app.visible.where((p) => f == 'All' || p.cat == f).toList();
          final r = app.role ?? Role.investor;

          return page([
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Community', style: serif(32)),
                  const SizedBox(height: 4),
                  Text(
                    r == Role.operator
                        ? 'Publish role-targeted updates across the syndicate.'
                        : (r == Role.founder
                            ? 'Share milestones, traction updates & asks to the network.'
                            : 'Vetted deal flow, founder spotlights & discussions.'),
                    style: const TextStyle(color: muted, fontSize: 13),
                  ),
                ]),
              ),
              const SizedBox(width: 12),
              GoldButton(
                r == Role.operator ? '+ Post' : (r == Role.founder ? '+ Milestone' : '+ Discuss'),
                icon: Icons.edit_note,
                onTap: () => composePost(context),
              ),
            ]),
            const SizedBox(height: 18),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  for (final c in cats)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c),
                        selected: f == c,
                        onSelected: (_) => setState(() => f = c),
                        selectedColor: gold,
                        backgroundColor: card,
                        side: const BorderSide(color: line),
                        labelStyle: TextStyle(
                          color: f == c ? ink : Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.all(40),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(Icons.forum_outlined, color: muted, size: 40),
                      const SizedBox(height: 12),
                      Text('No community updates in "$f".', style: const TextStyle(color: muted, fontSize: 14)),
                      const SizedBox(height: 12),
                      GhostButton('View All Posts', onTap: () => setState(() => f = 'All')),
                    ],
                  ),
                ),
              ),
            for (final p in list) PostCard(p),
          ]);
        },
      );
}

class PostCard extends StatelessWidget {
  final Post p;
  const PostCard(this.p, {super.key});

  @override
  Widget build(BuildContext context) {
    final r = app.role ?? Role.investor;
    final spotlight = p.cat == 'Founder Spotlight';
    final uid = app.userId.isNotEmpty ? app.userId : resolveUserId(app.name, app.role);
    final mine = p.interested.contains(uid);
    final isLiked = p.likes.contains(uid);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PostDetailPage(p)),
      ),
      child: Panel(
        glow: spotlight,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Tag(p.cat),
            const SizedBox(width: 8),
            if (p.to != null) Text('for ${p.to!.label}s', style: const TextStyle(color: muted, fontSize: 11)),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '${p.author} · ${p.timeAgo}',
                style: const TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                textAlign: TextAlign.end,
              ),
            ),
          ]),
          const SizedBox(height: 12),
          Text(p.title, style: serif(20)),
          if (p.startup != null) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 8, children: [
              Tag(p.startup!),
              if (p.sector != null) Tag(p.sector!),
              if (p.ask != null) Tag('Ask: ${p.ask}'),
            ]),
          ],
          const SizedBox(height: 10),
          Text(p.body, style: const TextStyle(color: Colors.white, height: 1.5, fontSize: 13.5)),
          const SizedBox(height: 14),
          Row(children: [
            InkWell(
              onTap: () => app.toggleLike(p),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isLiked ? gold.withValues(alpha: 0.15) : ink,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isLiked ? gold : line),
                ),
                child: Row(children: [
                  Icon(isLiked ? Icons.favorite : Icons.favorite_border, color: isLiked ? gold : muted, size: 16),
                  const SizedBox(width: 6),
                  Text('${p.likes.length}', style: TextStyle(color: isLiked ? gold : muted, fontSize: 12, fontWeight: FontWeight.bold)),
                ]),
              ),
            ),
            const SizedBox(width: 10),
            InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PostDetailPage(p)),
              ),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(20), border: Border.all(color: line)),
                child: Row(children: [
                  const Icon(Icons.chat_bubble_outline, color: muted, size: 15),
                  const SizedBox(width: 6),
                  Text('${p.comments.length} Discussion', style: const TextStyle(color: muted, fontSize: 12, fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.share_outlined, color: muted, size: 18),
              tooltip: 'Share post',
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: 'https://delhiangelnetwork.in/community/post/${p.id}'));
                if (context.mounted) {
                  danToast(context, 'Post link copied to clipboard!');
                }
              },
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: muted, size: 18),
              color: card,
              tooltip: 'Moderation options',
              onSelected: (value) {
                if (value == 'report') {
                  app.reportPost(p);
                  danToast(context, 'Post reported and hidden from your feed.');
                } else if (value == 'block') {
                  app.blockAuthor(p.author);
                  danToast(context, 'Blocked posts from ${p.author}.');
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'report',
                  child: Row(children: [
                    Icon(Icons.flag_outlined, color: gold, size: 18),
                    SizedBox(width: 8),
                    Text('Report Post', style: TextStyle(color: Colors.white, fontSize: 13)),
                  ]),
                ),
                PopupMenuItem(
                  value: 'block',
                  child: Row(children: [
                    const Icon(Icons.block_outlined, color: Colors.redAccent, size: 18),
                    const SizedBox(width: 8),
                    Text('Block ${p.author}', style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
                  ]),
                ),
              ],
            ),
          ]),
          if (spotlight && r == Role.investor) ...[
            const SizedBox(height: 14),
            mine
                ? OutlinedButton.icon(
                    onPressed: () => app.toggleInterest(p),
                    icon: const Icon(Icons.check, color: gold, size: 18),
                    label: const Text('Interest sent · tap to withdraw', style: TextStyle(color: gold)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: gold),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  )
                : GoldButton("I'm interested", icon: Icons.stars, onTap: () {
                    app.toggleInterest(p);
                    danToast(context, 'The DAN desk recorded your interest. An intro note is prepared.');
                  }),
          ],
          if (r == Role.operator && spotlight) ...[
            const Divider(color: line, height: 24),
            Row(children: [
              const Icon(Icons.stars, color: gold, size: 16),
              const SizedBox(width: 6),
              Text(
                '${p.interested.length} interested investor${p.interested.length == 1 ? '' : 's'}',
                style: const TextStyle(color: gold, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ]),
          ],
        ]),
      ),
    );
  }
}

String _authorRoleBadge(String author) {
  for (final m in app.members) {
    if (m.name.toLowerCase() == author.toLowerCase()) {
      return m.roleType;
    }
  }
  final lower = author.toLowerCase();
  if (lower.contains('founder') || lower.contains('ceo')) return 'Founder';
  if (lower.contains('angel') || lower.contains('investor') || lower.contains('syndicate')) return 'Angel Investor';
  if (lower.contains('desk') || lower.contains('secretariat') || lower.contains('operator') || lower.contains('lead') || lower.contains('vp') || lower.contains('advisory')) return 'DAN Operator';
  return 'Verified Member';
}

class PostDetailPage extends StatefulWidget {
  final Post post;
  const PostDetailPage(this.post, {super.key});

  @override
  State<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends State<PostDetailPage> {
  final TextEditingController _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.post;
    return Scaffold(
      appBar: AppBar(
        title: Text(p.cat, style: serif(18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: gold),
            tooltip: 'Share post',
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: 'https://delhiangelnetwork.in/community/post/${p.id}'));
              if (context.mounted) {
                danToast(context, 'Post link copied to clipboard!');
              }
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: app,
        builder: (ctx, _) {
          final p = app.posts.firstWhere((item) => item.id == widget.post.id, orElse: () => widget.post);
          final r = app.role ?? Role.investor;
          final uid = app.userId.isNotEmpty ? app.userId : resolveUserId(app.name, app.role);
          final isLiked = p.likes.contains(uid);
          final isInterested = p.interested.contains(uid);
          final spotlight = p.cat == 'Founder Spotlight';

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: gold.withValues(alpha: 0.18),
                          child: Text(
                            p.author.isNotEmpty ? p.author[0].toUpperCase() : 'D',
                            style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      p.author,
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: gold.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: gold.withValues(alpha: 0.4)),
                                    ),
                                    child: Text(
                                      _authorRoleBadge(p.author),
                                      style: const TextStyle(color: gold, fontSize: 10.5, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Tag(p.cat),
                                  if (p.to != null) ...[
                                    const SizedBox(width: 6),
                                    Text('for ${p.to!.label}s', style: const TextStyle(color: muted, fontSize: 11)),
                                  ],
                                  const SizedBox(width: 8),
                                  Text('·  ${p.timeAgo}', style: const TextStyle(color: muted, fontSize: 11)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(p.title, style: serif(24)),
                    const SizedBox(height: 12),
                    if (p.startup != null || p.sector != null || p.ask != null) ...[
                      Wrap(spacing: 8, runSpacing: 6, children: [
                        if (p.startup != null) Tag(p.startup!),
                        if (p.sector != null) Tag(p.sector!),
                        if (p.ask != null) Tag('Ask: ${p.ask}'),
                      ]),
                      const SizedBox(height: 14),
                    ],
                    Text(
                      p.body,
                      style: const TextStyle(color: Colors.white, height: 1.6, fontSize: 14.5),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: ink,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: line),
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () => app.toggleLike(p),
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              child: Row(
                                children: [
                                  Icon(isLiked ? Icons.favorite : Icons.favorite_border, color: isLiked ? gold : muted, size: 20),
                                  const SizedBox(width: 6),
                                  Text('${p.likes.length} ${p.likes.length == 1 ? 'Like' : 'Likes'}', style: TextStyle(color: isLiked ? gold : muted, fontSize: 13, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Row(
                            children: [
                              const Icon(Icons.chat_bubble_outline, color: muted, size: 18),
                              const SizedBox(width: 6),
                              Text('${p.comments.length} Comments', style: const TextStyle(color: muted, fontSize: 13, fontWeight: FontWeight.w600)),
                            ],
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.share_outlined, color: muted, size: 20),
                            tooltip: 'Share post',
                            onPressed: () async {
                              await Clipboard.setData(ClipboardData(text: 'https://delhiangelnetwork.in/community/post/${p.id}'));
                              if (context.mounted) {
                                danToast(context, 'Post link copied to clipboard!');
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    if (spotlight && r == Role.investor) ...[
                      const SizedBox(height: 16),
                      isInterested
                          ? OutlinedButton.icon(
                              onPressed: () => app.toggleInterest(p),
                              icon: const Icon(Icons.check, color: gold, size: 18),
                              label: const Text('Interest sent · tap to withdraw', style: TextStyle(color: gold)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: gold),
                                minimumSize: const Size.fromHeight(48),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                            )
                          : GoldButton("I'm interested", icon: Icons.stars, onTap: () {
                              app.toggleInterest(p);
                              danToast(context, 'The DAN desk recorded your interest. An intro note is prepared.');
                            }),
                    ],
                    if (r == Role.operator && spotlight) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(12), border: Border.all(color: line)),
                        child: Row(children: [
                          const Icon(Icons.stars, color: gold, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            '${p.interested.length} interested investor${p.interested.length == 1 ? '' : 's'}',
                            style: const TextStyle(color: gold, fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                        ]),
                      ),
                    ],
                    const SizedBox(height: 24),
                    const Divider(color: line),
                    const SizedBox(height: 12),
                    Text('Discussion Thread (${p.comments.length})', style: serif(20)),
                    const SizedBox(height: 12),
                    if (p.comments.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text('No comments yet. Start the conversation below.', style: TextStyle(color: muted, fontSize: 13)),
                        ),
                      )
                    else
                      for (final c in p.comments.where((c) => !app.blockedAuthors.contains(c.author)))
                        Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(14), border: Border.all(color: line)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(child: Text(c.author, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: gold))),
                                  Text(c.time, style: const TextStyle(color: muted, fontSize: 11)),
                                  const SizedBox(width: 4),
                                  PopupMenuButton<String>(
                                    icon: const Icon(Icons.more_horiz, color: muted, size: 16),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    color: card,
                                    onSelected: (v) {
                                      if (v == 'report') {
                                        FirebaseService.reportContent(
                                          targetType: 'comment',
                                          targetId: '${p.id}_${c.createdAt.millisecondsSinceEpoch}',
                                          reason: 'Inappropriate comment',
                                          reporterUid: app.userId,
                                        );
                                        danToast(context, 'Comment reported to DAN moderation.');
                                      } else if (v == 'block') {
                                        app.blockAuthor(c.author);
                                        danToast(context, 'Blocked ${c.author}.');
                                      }
                                    },
                                    itemBuilder: (_) => [
                                      const PopupMenuItem(value: 'report', child: Text('Report Comment', style: TextStyle(color: Colors.white, fontSize: 12))),
                                      PopupMenuItem(value: 'block', child: Text('Block ${c.author}', style: const TextStyle(color: Colors.redAccent, fontSize: 12))),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(c.text, style: const TextStyle(color: Colors.white, fontSize: 13.5)),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.fromLTRB(16, 10, 16, MediaQuery.of(context).viewInsets.bottom + 10),
                decoration: const BoxDecoration(
                  color: card,
                  border: Border(top: BorderSide(color: line)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentCtrl,
                        onSubmitted: (text) {
                          if (text.trim().isNotEmpty) {
                            app.addComment(p, text.trim());
                            _commentCtrl.clear();
                          }
                        },
                        decoration: InputDecoration(
                          hintText: 'Add to discussion...',
                          hintStyle: const TextStyle(color: muted, fontSize: 13),
                          filled: true,
                          fillColor: ink,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: line)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.send, color: gold),
                      onPressed: () {
                        if (_commentCtrl.text.trim().isNotEmpty) {
                          app.addComment(p, _commentCtrl.text.trim());
                          _commentCtrl.clear();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

void composePost(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => const _ComposePostSheet(),
  );
}

class _ComposePostSheet extends StatefulWidget {
  const _ComposePostSheet();

  @override
  State<_ComposePostSheet> createState() => _ComposePostSheetState();
}

class _ComposePostSheetState extends State<_ComposePostSheet> {
  final title = TextEditingController();
  final body = TextEditingController();
  final startup = TextEditingController();
  final ask = TextEditingController();
  late String cat;
  Role? to;
  String sector = 'AI & DeepTech';

  static const allCats = ['Milestone', 'Discussion', 'Founder Spotlight', 'Deal Alert', 'Playbook', 'Announcement'];
  static const sectors = ['AI & DeepTech', 'HealthTech', 'CleanTech', 'FinTech', 'B2B SaaS', 'Consumer & D2C', 'Logistics', 'DeepTech'];

  @override
  void initState() {
    super.initState();
    final r = app.role ?? Role.investor;
    cat = r == Role.operator ? 'Announcement' : (r == Role.founder ? 'Milestone' : 'Discussion');
  }

  @override
  void dispose() {
    title.dispose();
    body.dispose();
    startup.dispose();
    ask.dispose();
    super.dispose();
  }

  InputDecoration _d(String h) => InputDecoration(
        hintText: h,
        filled: true,
        fillColor: ink,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: line)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: line)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: gold)),
      );

  @override
  Widget build(BuildContext context) {
    final r = app.role ?? Role.investor;
    final bool needsStartupDetails = cat == 'Founder Spotlight' || cat == 'Deal Alert' || cat == 'Milestone';

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(
            r == Role.operator ? 'Publish Syndicate Post' : (r == Role.founder ? 'Post Founder Milestone / Ask' : 'Start Syndicate Discussion'),
            style: serif(24),
          ),
          const SizedBox(height: 14),
          const Text('Category', style: TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 6, children: [
            for (final c in allCats)
              ChoiceChip(
                label: Text(c),
                selected: cat == c,
                selectedColor: gold,
                backgroundColor: card,
                side: const BorderSide(color: line),
                labelStyle: TextStyle(
                  color: cat == c ? ink : Colors.white,
                  fontSize: 12,
                  fontWeight: cat == c ? FontWeight.bold : FontWeight.normal,
                ),
                onSelected: (_) => setState(() => cat = c),
              ),
          ]),
          if (r == Role.operator) ...[
            const SizedBox(height: 12),
            const Text('Audience Target', style: TextStyle(color: muted, fontSize: 12)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, children: [
              ChoiceChip(
                label: const Text('Everyone'),
                selected: to == null,
                selectedColor: gold,
                backgroundColor: card,
                side: const BorderSide(color: line),
                labelStyle: TextStyle(color: to == null ? ink : Colors.white, fontSize: 12),
                onSelected: (_) => setState(() => to = null),
              ),
              for (final ro in const [Role.investor, Role.founder])
                ChoiceChip(
                  label: Text('${ro.label}s'),
                  selected: to == ro,
                  selectedColor: gold,
                  backgroundColor: card,
                  side: const BorderSide(color: line),
                  labelStyle: TextStyle(color: to == ro ? ink : Colors.white, fontSize: 12),
                  onSelected: (_) => setState(() => to = ro),
                ),
            ]),
          ],
          const SizedBox(height: 14),
          TextField(
            controller: title,
            decoration: _d(cat == 'Milestone'
                ? 'Milestone headline (e.g. Closed ₹1.2 Cr ARR pilot)'
                : (cat == 'Founder Spotlight' ? 'Startup headline (e.g. Autonomous Drone Logistics)' : 'Post Title')),
          ),
          const SizedBox(height: 10),
          if (needsStartupDetails) ...[
            TextField(controller: startup, decoration: _d('Startup / Company Name')),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: TextField(controller: ask, decoration: _d('Ask / Round size (e.g. ₹1.5 Cr Seed)')),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: sector,
                  dropdownColor: card,
                  decoration: _d('Sector'),
                  items: sectors.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 12)))).toList(),
                  onChanged: (v) => setState(() => sector = v ?? 'AI & DeepTech'),
                ),
              ),
            ]),
            const SizedBox(height: 10),
          ],
          TextField(
            controller: body,
            maxLines: 4,
            decoration: _d(cat == 'Milestone'
                ? 'Detail your traction, unit economics, or specific asks for angels...'
                : (cat == 'Discussion' ? 'Share your question or discussion context for the community...' : 'Write your post...')),
          ),
          const SizedBox(height: 18),
          GoldButton('Publish to Network', onTap: () {
            if (title.text.trim().isEmpty) {
              danToast(context, 'Please enter a headline or title for your post.', isSuccess: false);
              return;
            }
            if (body.text.trim().isEmpty) {
              danToast(context, 'Please provide body content or details for your post.', isSuccess: false);
              return;
            }
            if (needsStartupDetails && startup.text.trim().isEmpty) {
              danToast(context, 'Please specify the startup or company name.', isSuccess: false);
              return;
            }
            app.addPost(
              Post(
                id: '${DateTime.now().millisecondsSinceEpoch}',
                title: title.text.trim(),
                body: body.text.trim(),
                cat: cat,
                author: app.name.isEmpty ? (r == Role.founder ? 'Founder' : (r == Role.investor ? 'Investor' : 'DAN Operator')) : app.name,
                to: to,
                startup: startup.text.trim().isEmpty ? null : startup.text.trim(),
                ask: ask.text.trim().isEmpty ? null : ask.text.trim(),
                sector: needsStartupDetails ? sector : null,
              ),
            );
            Navigator.pop(context);
            danToast(context, 'Post published to the DAN community!');
          }),
        ]),
      ),
    );
  }
}
