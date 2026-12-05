import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/firebase_service.dart';

enum Role { investor, founder, operator }

extension RoleX on Role {
  String get label => switch (this) {
        Role.investor => 'Investor',
        Role.founder => 'Founder',
        Role.operator => 'DAN Operator',
      };
}

String fmt(num l) => l >= 100 ? '₹${(l / 100).toStringAsFixed(l % 100 == 0 ? 0 : 2)}Cr' : '₹${l.toStringAsFixed(0)}L';

String formatTimeAgo(DateTime dt) {
  final now = DateTime.now();
  final diff = now.difference(dt);
  if (diff.isNegative || diff.inSeconds < 45) {
    return 'Just now';
  } else if (diff.inMinutes < 60) {
    return '${diff.inMinutes}m ago';
  } else if (diff.inHours < 24) {
    return '${diff.inHours}h ago';
  } else if (diff.inDays == 1) {
    return 'Yesterday';
  } else if (diff.inDays < 7) {
    return '${diff.inDays}d ago';
  } else {
    return DateFormat('d MMM yyyy').format(dt);
  }
}

String formatDisplayName(String idOrName) {
  final clean = idOrName.trim();
  if (!clean.startsWith('usr_')) return clean;
  const known = {
    'usr_rajesh': 'Rajesh Mittal',
    'usr_aarav': 'Aarav Mehta',
    'usr_operator': 'Raushan Kumar',
    'usr_priya': 'Priya Sharma',
    'usr_vikram': 'Vikram Dhillon',
    'usr_arushi': 'Dr. Arushi Verma',
    'usr_tanvi': 'Tanvi Sethi',
    'usr_karan': 'Karan Sethi',
    'usr_founder': 'Founder Member',
    'usr_investor': 'Investor',
    'usr_user': 'Member',
  };
  if (known.containsKey(clean)) return known[clean]!;
  final words = clean.substring(4).split('_');
  return words.where((w) => w.isNotEmpty).map((w) => '${w[0].toUpperCase()}${w.substring(1)}').join(' ');
}

String resolveDisplayName(String idOrName) => formatDisplayName(idOrName);

String resolveUserId(String name, Role? r) {
  final clean = name.trim();
  if (clean == 'Rajesh Mittal') return 'usr_rajesh';
  if (clean == 'Aarav Mehta') return 'usr_aarav';
  if (clean == 'Raushan Kumar' || r == Role.operator) return 'usr_operator';
  if (clean == 'Priya Sharma') return 'usr_priya';
  if (clean == 'Vikram Dhillon') return 'usr_vikram';
  if (clean == 'Dr. Arushi Verma') return 'usr_arushi';
  if (clean == 'Tanvi Sethi') return 'usr_tanvi';
  if (clean == 'Karan Sethi') return 'usr_karan';
  if (clean.isEmpty) {
    return switch (r) {
      Role.operator => 'usr_operator',
      Role.founder => 'usr_founder',
      Role.investor => 'usr_investor',
      null => 'usr_user',
    };
  }
  final slug = clean.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
  return 'usr_${slug.isNotEmpty ? slug : "user"}';
}

class DanNotification {
  final String text;
  final DateTime createdAt;
  bool isRead;

  DanNotification({
    required this.text,
    DateTime? createdAt,
    this.isRead = false,
  }) : createdAt = createdAt ?? DateTime.now();

  String get timeAgo => formatTimeAgo(createdAt);

  @override
  String toString() => text;

  Map toJson() => {
        'text': text,
        'ts': createdAt.toIso8601String(),
        'read': isRead,
      };

  factory DanNotification.fromJson(dynamic m) {
    if (m is Map) {
      return DanNotification(
        text: (m['text'] ?? '').toString(),
        createdAt: m['ts'] != null ? DateTime.tryParse(m['ts'].toString()) : null,
        isRead: m['read'] == true,
      );
    }
    return DanNotification(text: m.toString());
  }
}

class Comment {
  final String author, text;
  final DateTime createdAt;

  Comment({
    required this.author,
    required this.text,
    DateTime? createdAt,
    String? time,
  }) : createdAt = createdAt ?? (time != null ? _parseLegacy(time) : DateTime.now());

  static DateTime _parseLegacy(String s) {
    final lower = s.toLowerCase();
    final now = DateTime.now();
    if (lower.contains('just now')) return now;
    if (lower.contains('yesterday') || lower.contains('1d')) return now.subtract(const Duration(days: 1));
    final h = RegExp(r'(\d+)\s*h').firstMatch(lower);
    if (h != null) return now.subtract(Duration(hours: int.parse(h.group(1)!)));
    final m = RegExp(r'(\d+)\s*m').firstMatch(lower);
    if (m != null) return now.subtract(Duration(minutes: int.parse(m.group(1)!)));
    return DateTime.tryParse(s) ?? now;
  }

  String get time => formatTimeAgo(createdAt);

  Map toJson() => {'a': author, 't': text, 'ts': createdAt.toIso8601String()};

  factory Comment.fromJson(Map m) => Comment(
        author: (m['a'] ?? 'Member').toString(),
        text: (m['t'] ?? '').toString(),
        createdAt: m['ts'] != null
            ? DateTime.tryParse(m['ts'].toString())
            : (m['tm'] != null ? _parseLegacy(m['tm'].toString()) : null),
      );
}

class Post {
  final String id, title, body, cat, author;
  final Role? to;
  final String? startup, ask, sector;
  final Set<String> interested;
  final Set<String> likes;
  final List<Comment> comments;
  final DateTime createdAt;

  Post({
    required this.id,
    required this.title,
    required this.body,
    required this.cat,
    this.author = 'Delhi Angel Network',
    this.to,
    this.startup,
    this.ask,
    this.sector,
    Set<String>? interested,
    Set<String>? likes,
    List<Comment>? comments,
    DateTime? createdAt,
  })  : interested = interested ?? {},
        likes = likes ?? {},
        comments = comments ?? [],
        createdAt = createdAt ?? DateTime.now();

  String get timeAgo => formatTimeAgo(createdAt);

  Map toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'cat': cat,
        'author': author,
        'to': to?.index,
        'startup': startup,
        'ask': ask,
        'sector': sector,
        'int': interested.toList(),
        'likes': likes.toList(),
        'comments': comments.map((c) => c.toJson()).toList(),
        'ts': createdAt.toIso8601String(),
      };

  factory Post.fromJson(Map m) => Post(
        id: (m['id'] ?? '').toString(),
        title: (m['title'] ?? '').toString(),
        body: (m['body'] ?? '').toString(),
        cat: (m['cat'] ?? 'Announcement').toString(),
        author: (m['author'] ?? 'Delhi Angel Network').toString(),
        to: (m['to'] != null && m['to'] is int && (m['to'] as int) < Role.values.length)
            ? Role.values[m['to'] as int]
            : null,
        startup: m['startup']?.toString(),
        ask: m['ask']?.toString(),
        sector: m['sector']?.toString(),
        interested: (m['int'] as List?)?.map((e) => e.toString()).toSet() ?? {},
        likes: (m['likes'] as List?)?.map((e) => e.toString()).toSet() ?? {},
        comments: [
          for (final c in (m['comments'] as List? ?? []))
            if (c is Map) Comment.fromJson(c)
        ],
        createdAt: m['ts'] != null ? DateTime.tryParse(m['ts'].toString()) : null,
      );
}

class QA {
  String q, by;
  String? a;
  QA(this.q, this.by, [this.a]);
  Map toJson() => {'q': q, 'by': by, 'a': a};
  factory QA.fromJson(Map m) => QA((m['q'] ?? '').toString(), (m['by'] ?? 'Investor').toString(), m['a']?.toString());
}

class AllocationCommitment {
  final String id;
  final String investorId;
  final String investorName;
  final num amountLakhs;
  String status; // 'requested', 'confirmed', 'escrow_wired', 'allotted', 'rejected'
  String utr;
  String note;
  final DateTime createdAt;

  AllocationCommitment({
    required this.id,
    required this.investorId,
    required this.investorName,
    required this.amountLakhs,
    this.status = 'requested',
    this.utr = '',
    this.note = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map toJson() => {
        'id': id,
        'investorId': investorId,
        'investorName': investorName,
        'amountLakhs': amountLakhs,
        'status': status,
        'utr': utr,
        'note': note,
        'ts': createdAt.toIso8601String(),
      };

  factory AllocationCommitment.fromJson(Map m) => AllocationCommitment(
        id: (m['id'] ?? '').toString(),
        investorId: (m['investorId'] ?? '').toString(),
        investorName: (m['investorName'] ?? '').toString(),
        amountLakhs: (m['amountLakhs'] is num) ? m['amountLakhs'] : 25,
        status: (m['status'] ?? 'requested').toString(),
        utr: (m['utr'] ?? '').toString(),
        note: (m['note'] ?? '').toString(),
        createdAt: m['ts'] != null ? DateTime.tryParse(m['ts'].toString()) : null,
      );

  String toDisplayString() {
    final utrPart = utr.isNotEmpty ? ' · UTR: $utr' : '';
    final statusPart = status == 'confirmed'
        ? ' · Confirmed by Desk'
        : (status == 'requested' ? ' · Requested' : ' · $status');
    return '$investorName · ${amountLakhs >= 100 && amountLakhs % 100 == 0 ? '₹${(amountLakhs / 100).toInt()}Cr' : '₹${amountLakhs}L'}$statusPart$utrPart';
  }
}

class Startup {
  final String id, name, sector, stage, owner, overview, problem, solution, spv, bank, deckUrl, videoUrl;
  final List<String> team;
  final num target, minTicket; // in lakhs
  num committed;
  int daysLeft;
  String status; // live | pending | diligence
  final List<QA> qa;
  final List<String> committers;
  final List<AllocationCommitment> commitments;

  Startup({
    required this.id,
    required this.name,
    required this.sector,
    required this.stage,
    required this.target,
    this.committed = 0,
    this.minTicket = 25,
    this.daysLeft = 14,
    this.status = 'live',
    this.owner = '',
    this.overview = '',
    this.problem = '',
    this.solution = '',
    this.team = const [],
    this.spv = '',
    this.bank = 'HDFC Escrow SPV A/C',
    this.deckUrl = '',
    this.videoUrl = '',
    List<QA>? qa,
    List<String>? committers,
    List<AllocationCommitment>? commitments,
  })  : qa = qa ?? [],
        committers = committers ?? [],
        commitments = commitments ?? [];

  double get pct => target == 0 ? 0 : (committed / target).clamp(0, 1).toDouble();
  String get founder => owner;

  Map toJson() => {
        'id': id,
        'name': name,
        'sector': sector,
        'stage': stage,
        'target': target,
        'committed': committed,
        'min': minTicket,
        'days': daysLeft,
        'status': status,
        'owner': owner,
        'overview': overview,
        'problem': problem,
        'solution': solution,
        'team': team,
        'spv': spv,
        'bank': bank,
        'deck': deckUrl,
        'video': videoUrl,
        'qa': qa.map((e) => e.toJson()).toList(),
        'committers': committers,
        'commitments': commitments.map((c) => c.toJson()).toList(),
      };

  factory Startup.fromJson(Map m) {
    final rawCommitments = (m['commitments'] as List? ?? []);
    final loadedCommitments = [
      for (final c in rawCommitments)
        if (c is Map) AllocationCommitment.fromJson(c)
    ];
    return Startup(
      id: (m['id'] ?? '').toString(),
      name: (m['name'] ?? '').toString(),
      sector: (m['sector'] ?? '').toString(),
      stage: (m['stage'] ?? '').toString(),
      target: (m['target'] is num) ? m['target'] : 100,
      committed: (m['committed'] is num) ? m['committed'] : 0,
      minTicket: (m['min'] is num) ? m['min'] : 25,
      daysLeft: (m['days'] is int) ? m['days'] : 14,
      status: (m['status'] ?? 'live').toString(),
      owner: (m['owner'] ?? '').toString(),
      overview: (m['overview'] ?? '').toString(),
      problem: (m['problem'] ?? '').toString(),
      solution: (m['solution'] ?? '').toString(),
      team: (m['team'] as List?)?.map((e) => e.toString()).toList() ?? [],
      spv: (m['spv'] ?? '').toString(),
      bank: (m['bank'] ?? 'HDFC Escrow SPV A/C').toString(),
      deckUrl: (m['deck'] ?? '').toString(),
      videoUrl: (m['video'] ?? '').toString(),
      qa: [for (final e in (m['qa'] as List? ?? [])) if (e is Map) QA.fromJson(e)],
      committers: (m['committers'] as List?)?.map((e) => e.toString()).toList() ?? [],
      commitments: loadedCommitments,
    );
  }
}

class Member {
  final String id, name, roleType, tagline, ticketSize, kycStatus, planTier;
  final List<String> sectors;
  final int dealsCount;
  final bool isLead;

  Member({
    required this.id,
    required this.name,
    required this.roleType,
    required this.tagline,
    required this.ticketSize,
    required this.kycStatus,
    required this.planTier,
    required this.sectors,
    this.dealsCount = 0,
    this.isLead = false,
  });

  Map toJson() => {
        'id': id,
        'name': name,
        'roleType': roleType,
        'tagline': tagline,
        'ticketSize': ticketSize,
        'kycStatus': kycStatus,
        'planTier': planTier,
        'sectors': sectors,
        'dealsCount': dealsCount,
        'isLead': isLead,
      };

  factory Member.fromJson(Map m) => Member(
        id: (m['id'] ?? '').toString(),
        name: (m['name'] ?? '').toString(),
        roleType: (m['roleType'] ?? 'Investor').toString(),
        tagline: (m['tagline'] ?? '').toString(),
        ticketSize: (m['ticketSize'] ?? '₹25L - ₹50L').toString(),
        kycStatus: (m['kycStatus'] ?? 'SEBI Verified').toString(),
        planTier: (m['planTier'] ?? 'Silver').toString(),
        sectors: (m['sectors'] as List?)?.map((e) => e.toString()).toList() ?? [],
        dealsCount: (m['dealsCount'] is int) ? m['dealsCount'] : 0,
        isLead: m['isLead'] == true,
      );
}

class AppState extends ChangeNotifier {
  Role? role;
  String userId = '';
  String name = '';
  String userEmail = '';
  String userPhone = '';
  bool onboarded = true;
  bool isVerifiedInvestor = false;
  String activePlan = '';
  String membershipId = '';
  String receiptNo = '';
  String paymentId = '';
  DateTime? planPurchasedAt;
  Map prefs = {};
  List<String> bookings = [];
  List<String> watchlist = [];
  List<String> rsvps = [];
  List<String> blockedAuthors = [];
  List<String> reportedPostIds = [];
  List<DanNotification> notifications = [];
  List<Post> posts = _seedPosts();
  List<Startup> startups = _seedStartups();
  List<Member> members = _seedMembers();

  StreamSubscription<List<Map<String, dynamic>>>? _postsSub;
  StreamSubscription<List<Map<String, dynamic>>>? _startupsSub;
  StreamSubscription<List<Map<String, dynamic>>>? _membersSub;

  static List<Post> _seedPosts() => [
        Post(
          id: '1',
          cat: 'Announcement',
          author: 'DAN Secretariat',
          title: 'Delhi Angel Network Syndicate Cohort 2026 Kickoff',
          body: 'Verified deal alerts, founder spotlights, syndicate allocations, and diligence playbooks from the DAN desk land here first. All syndicate allocations operate under SEBI Cat-I AIF SPV frameworks with ring-fenced escrow accounts.',
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
          likes: {'usr_rajesh', 'usr_priya', 'usr_vikram'},
          comments: [
            Comment(
              author: 'Rajesh Mittal',
              text: 'Excited to review this cohort\'s deeptech deal flow.',
              createdAt: DateTime.now().subtract(const Duration(hours: 2)),
            ),
          ],
        ),
        Post(
          id: '2',
          cat: 'Founder Spotlight',
          author: 'DAN Deal Desk',
          startup: 'AeroTech AI Labs',
          sector: 'AI & Drone Logistics',
          ask: '₹1.5 Cr Seed (₹1.15 Cr Committed)',
          title: 'Autonomous Drone Logistics for Tier-2 Supply Chains',
          body: 'Diligence cleared by the DAN IC with conditional DGCA green-zone permits. 14 live pilots, 3.1x unit economics. Lead ticket of ₹50L anchored by Rajesh Mittal. Tap "I\'m Interested" to review the dataroom.',
          createdAt: DateTime.now().subtract(const Duration(hours: 4)),
          interested: {'usr_rajesh', 'usr_vikram', 'usr_priya'},
          likes: {'usr_vikram', 'usr_priya', 'usr_arushi'},
          comments: [
            Comment(
              author: 'Priya Sharma',
              text: 'The DGCA clearance makes this an exceptional entry valuation.',
              createdAt: DateTime.now().subtract(const Duration(hours: 4)),
            ),
          ],
        ),
        Post(
          id: '3',
          cat: 'Founder Spotlight',
          author: 'DAN Deal Desk',
          startup: 'BharatKavach Health',
          sector: 'HealthTech / AI Diagnostics',
          ask: '₹4.0 Cr Pre-Series A',
          title: 'Preventive Health Screening Network for 2,000+ MSMEs',
          body: 'Lead investor in place. Portable diagnostic kiosks deployed inside industrial clusters delivering 45-minute digital biopsy reports. SPV closing soon with ICICI escrow bank account, minimum cheque ₹25L.',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          interested: {'usr_arushi', 'usr_karan'},
          likes: {'usr_rajesh', 'usr_arushi'},
          comments: [
            Comment(
              author: 'Dr. Arushi Verma',
              text: 'Clinical audit completed. Strong unit economics across corporate factories.',
              createdAt: DateTime.now().subtract(const Duration(days: 1)),
            ),
          ],
        ),
        Post(
          id: '4',
          cat: 'Deal Alert',
          author: 'DAN Syndicate Lead',
          startup: 'CleanGrid Energy',
          sector: 'CleanTech & Energy Storage',
          ask: '₹1.0 Cr Round · Min Cheque ₹25L',
          title: 'CleanGrid Energy SPV Now Live for Syndicate Allocation',
          body: 'Distributed virtual power plants leasing solar battery backup to industrial clusters in Gurugram & Faridabad at 50% lower cost than diesel gensets. Pre-vetted under Cat-I AIF rules. 4 days remaining for priority commitments.',
          createdAt: DateTime.now().subtract(const Duration(hours: 5)),
          likes: {'usr_rajesh', 'usr_tanvi'},
          comments: [
            Comment(
              author: 'Rajesh Mittal',
              text: 'Committed ₹25L wire into the HDFC escrow.',
              createdAt: DateTime.now().subtract(const Duration(hours: 5)),
            ),
          ],
        ),
        Post(
          id: '5',
          cat: 'Playbook',
          author: 'Sameer K. (VP Legal & Governance)',
          title: 'The Clean Single-Line Cap Table Guide for Downstream Series A',
          body: 'Why angels pooling through SEBI Cat-I SPVs save founders from chasing 30+ physical signatures during institutional Series A rounds. Explains nominee shareholder structures, information rights, and drag-along provisions.',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          likes: {'usr_aarav', 'usr_tanvi', 'usr_vikram'},
          comments: [
            Comment(
              author: 'Aarav Mehta',
              text: 'Crucial reading for every founder raising an angel round.',
              createdAt: DateTime.now().subtract(const Duration(days: 1)),
            ),
          ],
        ),
        Post(
          id: '6',
          cat: 'Playbook',
          author: 'DAN Tax & Structuring Advisory',
          title: 'Navigating Section 80-IAC Angel Tax Exemptions & Safe Harbor',
          body: 'A step-by-step compliance checklist for DPIIT-recognized startups and resident Indian angel investors to ensure hassle-free capital gains treatment and valuation defense under the revised 2026 finance guidelines.',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          likes: {'usr_rajesh', 'usr_priya'},
        ),
        Post(
          id: '7',
          cat: 'Milestone',
          author: 'Aarav Mehta (Founder & CEO)',
          startup: 'AeroTech AI Labs',
          title: 'AeroTech Crosses ₹1.2 Cr Enterprise ARR & DGCA Green Zone Clearance!',
          body: 'Excited to share that our autonomous drone corridors between Delhi and Jaipur have surpassed 1,000 successful commercial cargo flights. Huge thanks to the DAN mentor network for steering our regulatory filings!',
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
          likes: {'usr_rajesh', 'usr_priya', 'usr_vikram', 'usr_arushi'},
          comments: [
            Comment(
              author: 'Vikram Dhillon',
              text: 'Tremendous execution team! Onwards and upwards.',
              createdAt: DateTime.now().subtract(const Duration(hours: 3)),
            ),
          ],
        ),
        Post(
          id: '8',
          cat: 'Milestone',
          author: 'Dr. Sameer Sen (Co-Founder)',
          startup: 'BharatKavach Health',
          title: 'BharatKavach Deploys 15th On-Site Industrial Diagnostic Clinic in Gurugram',
          body: 'We have now screened over 18,000 factory employees across Manesar and Neemrana manufacturing hubs. Early detection rates improved by 34% compared to traditional annual hospital visits.',
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
          likes: {'usr_arushi', 'usr_rajesh'},
        ),
        Post(
          id: '9',
          cat: 'Discussion',
          author: 'Vikram Dhillon (Syndicate Member)',
          title: 'Is Agritech SaaS in North India finally reaching sustainable unit economics?',
          body: 'Over the last 2 quarters we have seen rural supply chain margins improve due to solar cold storages and localized warehousing. Which early-stage founders are seeing strong B2B procurement retention in Punjab & Haryana?',
          createdAt: DateTime.now().subtract(const Duration(hours: 6)),
          likes: {'usr_rajesh', 'usr_tanvi'},
          comments: [
            Comment(
              author: 'Tanvi Sethi',
              text: 'Cold-chain battery storage has reduced spoilage by 28% in our tests.',
              createdAt: DateTime.now().subtract(const Duration(hours: 6)),
            ),
          ],
        ),
        Post(
          id: '10',
          cat: 'Discussion',
          author: 'Tanvi Sethi (CleanGrid Energy)',
          title: 'Founders: How are you managing cross-border LLM inference costs for Indian enterprise contracts?',
          body: 'With data residency mandates in BFSI and healthcare, are teams deploying local SLMs (Small Language Models) on private clouds, or using dedicated VPC endpoints? Would love recommendations from fellow deeptech builders.',
          createdAt: DateTime.now().subtract(const Duration(days: 4)),
          likes: {'usr_aarav', 'usr_arushi'},
        ),
      ];

  static List<Startup> _seedStartups() => [
        Startup(
          id: 's1',
          name: 'AeroTech AI Labs',
          sector: 'AI & DeepTech',
          stage: 'Seed Stage',
          target: 150,
          committed: 115,
          daysLeft: 4,
          owner: 'Aarav Mehta',
          spv: 'DAN-SPV-AEROTECH-2026',
          bank: 'HDFC Escrow SPV A/C',
          overview: 'Autonomous AI drone fleet software cutting middle-mile logistics costs by 40% in tier-2 cities.',
          problem: 'Road freight between industrial clusters and tier-2 distribution hubs takes 18+ hours with high fuel burn.',
          solution: 'Heavy-payload autonomous drones operating on designated air corridors with turnkey ground recharging stations.',
          team: ['Aarav Mehta — CEO (Ex-Airbus Engineer)', 'Dr. Nina Rao — CTO (Robotics PhD, IISc)', 'Rohan Seth — VP Sales (Ex-Delhivery)'],
          qa: [
            QA('What is your current MRR and CAC payback period?', 'Amit G.', 'Our MRR is ₹18.5L with a 4.2-month CAC payback period across 14 enterprise logistics pilots.'),
            QA('Has DGCA corridor approval been obtained for Delhi-Jaipur route?', 'Priya S.', 'Yes, conditional green-zone corridor permits have been cleared under Drone Rules 2021.'),
          ],
          committers: ['Rajesh Mittal · ₹25L', 'Vikram Dhillon · ₹50L', 'Priya Sharma · ₹40L'],
          commitments: [
            AllocationCommitment(id: 'c1', investorId: 'usr_rajesh', investorName: 'Rajesh Mittal', amountLakhs: 25, status: 'confirmed'),
            AllocationCommitment(id: 'c2', investorId: 'usr_vikram', investorName: 'Vikram Dhillon', amountLakhs: 50, status: 'confirmed'),
            AllocationCommitment(id: 'c3', investorId: 'usr_priya', investorName: 'Priya Sharma', amountLakhs: 40, status: 'confirmed'),
          ],
        ),
        Startup(
          id: 's2',
          name: 'BharatKavach Health',
          sector: 'HealthTech',
          stage: 'Pre-Series A',
          target: 400,
          committed: 220,
          daysLeft: 11,
          owner: 'Dr. Sameer Sen',
          spv: 'DAN-SPV-KAVACH-2026',
          bank: 'ICICI Escrow SPV A/C',
          overview: 'AI-assisted point-of-care pathology and preventative oncology diagnostic network for MSMEs.',
          problem: 'Over 85% of India\'s manufacturing workforce lacks annual preventive screening due to clinic distance and high costs.',
          solution: 'Portable diagnostic kiosks deployed inside corporate industrial parks delivering 45-minute digital biopsy reports.',
          team: ['Dr. Sameer Sen — Founder (Ex-Max Healthcare)', 'Anjali Mathur — Head of AI (Ex-Microsoft Research)'],
          qa: [
            QA('What is your unit gross margin per diagnostic kit?', 'Karan S.', 'Hardware gross margin is 42%, while recurring SaaS lab reporting yields 78% gross margin.'),
          ],
          committers: ['Ananya Singhal · ₹50L', 'Family Office Alpha · ₹1Cr', 'Dr. Arushi Verma · ₹70L'],
          commitments: [
            AllocationCommitment(id: 'c4', investorId: 'usr_ananya', investorName: 'Ananya Singhal', amountLakhs: 50, status: 'confirmed'),
            AllocationCommitment(id: 'c5', investorId: 'usr_alpha', investorName: 'Family Office Alpha', amountLakhs: 100, status: 'confirmed'),
            AllocationCommitment(id: 'c6', investorId: 'usr_arushi', investorName: 'Dr. Arushi Verma', amountLakhs: 70, status: 'confirmed'),
          ],
        ),
        Startup(
          id: 's3',
          name: 'CleanGrid Energy',
          sector: 'CleanTech',
          stage: 'Seed Stage',
          target: 100,
          committed: 25,
          daysLeft: 7,
          spv: 'DAN-SPV-CLEANGRID-2026',
          bank: 'HDFC Escrow SPV A/C',
          status: 'live',
          owner: 'Tanvi Sethi',
          overview: 'Distributed solar virtual power plant and smart commercial battery grid for Delhi NCR manufacturing clusters.',
          problem: 'Industrial units suffer ₹35/kWh diesel genset backup costs during peak summer grid curtailments.',
          solution: 'Connected lithium-phosphate storage network leasing peak backup capacity at 50% lower costs than diesel.',
          team: ['Tanvi Sethi — CEO (IIT Roorkee)', 'Kunal Nair — CTO (Clean Energy Grid Specialist)'],
          committers: ['Rajesh Mittal · ₹25L'],
          commitments: [
            AllocationCommitment(id: 'c7', investorId: 'usr_rajesh', investorName: 'Rajesh Mittal', amountLakhs: 25, status: 'confirmed'),
          ],
        ),
      ];

  static List<Member> _seedMembers() => [
        Member(
          id: 'm1',
          name: 'Rajesh Mittal',
          roleType: 'Investor',
          tagline: 'Ex-Infosys CXO · Active in 22+ Seed & Series A Indian Tech Ventures',
          ticketSize: '₹25L - ₹1Cr',
          kycStatus: 'SEBI Verified',
          planTier: 'Platinum',
          sectors: ['AI & DeepTech', 'B2B SaaS', 'FinTech'],
          dealsCount: 22,
          isLead: true,
        ),
        Member(
          id: 'm2',
          name: 'Priya Sharma',
          roleType: 'Investor',
          tagline: 'Principal, Sharma Family Office · Backing HealthTech & Clean Energy',
          ticketSize: '₹50L - ₹2Cr',
          kycStatus: 'SEBI Verified',
          planTier: 'Platinum',
          sectors: ['HealthTech', 'CleanTech', 'D2C'],
          dealsCount: 14,
          isLead: true,
        ),
        Member(
          id: 'm3',
          name: 'Vikram Dhillon',
          roleType: 'Venture Mentor',
          tagline: 'GTM Operator · Built ₹100Cr ARR B2B SaaS Enterprise Sales Pipeline',
          ticketSize: '₹10L - ₹25L',
          kycStatus: 'SEBI Verified',
          planTier: 'Gold',
          sectors: ['B2B SaaS', 'AI', 'Logistics'],
          dealsCount: 9,
          isLead: false,
        ),
        Member(
          id: 'm4',
          name: 'Aarav Mehta',
          roleType: 'Founder',
          tagline: 'Founder & CEO, AeroTech AI Labs · Drone Corridor Automation',
          ticketSize: 'Raising ₹1.5 Cr',
          kycStatus: 'Verified Founder',
          planTier: 'Silver',
          sectors: ['AI & DeepTech', 'Logistics'],
          dealsCount: 1,
          isLead: false,
        ),
        Member(
          id: 'm5',
          name: 'Dr. Arushi Verma',
          roleType: 'Venture Mentor',
          tagline: 'MBBS, MBA (ISB) · Clinical Due Diligence & Biotech Advisory Lead',
          ticketSize: '₹25L - ₹50L',
          kycStatus: 'SEBI Verified',
          planTier: 'Gold',
          sectors: ['HealthTech', 'BioTech'],
          dealsCount: 7,
          isLead: true,
        ),
        Member(
          id: 'm6',
          name: 'Tanvi Sethi',
          roleType: 'Founder',
          tagline: 'Founder, CleanGrid Energy · Distributed Solar Virtual Power Plants',
          ticketSize: 'Raising ₹1.0 Cr',
          kycStatus: 'Verified Founder',
          planTier: 'Silver',
          sectors: ['CleanTech', 'IoT'],
          dealsCount: 1,
          isLead: false,
        ),
      ];

  static String _defaultEmail(String uid, String n) {
    if (uid == 'usr_rajesh') return 'rajesh.mittal@delhiangelnetwork.in';
    if (uid == 'usr_aarav') return 'aarav.mehta@delhiangelnetwork.in';
    if (uid == 'usr_operator') return 'operator@delhiangelnetwork.in';
    if (uid == 'usr_priya') return 'priya.sharma@delhiangelnetwork.in';
    if (uid == 'usr_vikram') return 'vikram.dhillon@delhiangelnetwork.in';
    final slug = n.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '.').replaceAll(RegExp(r'^\.+|\.+$'), '');
    return '${slug.isNotEmpty ? slug : "member"}@delhiangelnetwork.in';
  }

  static String _defaultPhone(String uid) {
    if (uid == 'usr_rajesh') return '+919811023456';
    if (uid == 'usr_aarav') return '+919818034567';
    if (uid == 'usr_operator') return '+919810001122';
    if (uid == 'usr_priya') return '+919812045678';
    return '+919810012345';
  }

  Future<void> load() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString('dan_state');
    if (raw != null) {
      try {
        final m = jsonDecode(raw);
        if (m is Map) {
          role = (m['role'] != null && m['role'] is int && (m['role'] as int) < Role.values.length)
              ? Role.values[m['role'] as int]
              : null;
          name = m['name']?.toString() ?? '';
          userId = m['userId']?.toString() ?? resolveUserId(name, role);
          userEmail = m['userEmail']?.toString() ?? _defaultEmail(userId, name);
          userPhone = m['userPhone']?.toString() ?? _defaultPhone(userId);
          onboarded = m['onboarded'] ?? true;
          isVerifiedInvestor = m['isVerifiedInvestor'] ?? false;
          activePlan = m['activePlan']?.toString() ?? '';
          membershipId = m['membershipId']?.toString() ?? '';
          receiptNo = m['receiptNo']?.toString() ?? '';
          paymentId = m['paymentId']?.toString() ?? '';
          planPurchasedAt = m['planPurchasedAt'] != null ? DateTime.tryParse(m['planPurchasedAt'].toString()) : null;
          prefs = m['prefs'] is Map ? m['prefs'] : {};
          bookings = List<String>.from(m['bookings'] ?? []);
          watchlist = List<String>.from(m['watchlist'] ?? []);
          rsvps = List<String>.from(m['rsvps'] ?? []);

          final rawNotes = m['notes'] as List? ?? [];
          notifications = [for (final n in rawNotes) DanNotification.fromJson(n)];

          final rawPosts = m['posts'] as List? ?? [];
          final loadedPosts = [for (final p in rawPosts) if (p is Map) Post.fromJson(p)];
          if (loadedPosts.isNotEmpty) {
            posts = loadedPosts;
          }

          final rawStartups = m['startups'] as List? ?? [];
          final loadedStartups = [for (final s in rawStartups) if (s is Map) Startup.fromJson(s)];
          if (loadedStartups.isNotEmpty) {
            startups = loadedStartups;
          }

          final rawMembers = m['members'] as List? ?? [];
          final loadedMembers = [for (final mem in rawMembers) if (mem is Map) Member.fromJson(mem)];
          if (loadedMembers.isNotEmpty) {
            members = loadedMembers;
          }
        }
      } catch (e) {
        debugPrint('Error loading DAN state: $e');
      }
    }

    if (FirebaseService.isReady) {
      // Live Firebase mode: zero mockup data — sync directly from Cloud Firestore
      posts = [];
      startups = [];
      members = [];
      final uid = FirebaseService.currentUid;
      if (uid != null && uid.isNotEmpty) {
        final profile = await FirebaseService.fetchUserProfile(uid);
        if (profile != null) {
          final rStr = (profile['role'] ?? 'investor').toString().toLowerCase();
          role = rStr == 'operator'
              ? Role.operator
              : (rStr == 'founder' ? Role.founder : Role.investor);
          name = (profile['fullName'] ?? '').toString();
          userId = uid;
          userEmail = (profile['email'] ?? '').toString();
          userPhone = (profile['phone'] ?? '').toString();
          isVerifiedInvestor = profile['isVerifiedInvestor'] == true;
          onboarded = profile['onboarded'] ?? true;
          activePlan = (profile['activePlan'] ?? '').toString();
          membershipId = (profile['membershipId'] ?? '').toString();
          receiptNo = (profile['receiptNo'] ?? '').toString();
          paymentId = (profile['paymentId'] ?? '').toString();
          bookings = List<String>.from(profile['bookings'] ?? []);
          watchlist = List<String>.from(profile['watchlist'] ?? []);
          rsvps = List<String>.from(profile['rsvps'] ?? []);
          blockedAuthors = List<String>.from(profile['blockedAuthors'] ?? []);
          reportedPostIds = List<String>.from(profile['reportedPostIds'] ?? []);
          final rawNotes = profile['notes'] as List? ?? [];
          notifications = [for (final n in rawNotes) DanNotification.fromJson(n)];
        }
        _bindFirestoreStreams();
      }
      notifyListeners();
      return;
    }

    // Offline / unit-test fallback (when Firebase is not initialized)
    if (posts.isEmpty || posts.length < 8) posts = _seedPosts();
    if (startups.isEmpty || startups.length < 3) startups = _seedStartups();
    if (members.isEmpty || members.length < 6) members = _seedMembers();
  }

  void _bindFirestoreStreams() {
    _postsSub?.cancel();
    _startupsSub?.cancel();
    _membersSub?.cancel();

    _postsSub = FirebaseService.watchCollection('posts', orderByField: 'ts', descending: true).listen(
      (docs) {
        posts = docs.map((d) => Post.fromJson(d)).toList();
        notifyListeners();
      },
      onError: (e) => debugPrint('Firestore posts stream error: $e'),
    );

    _startupsSub = FirebaseService.watchCollection('startups').listen(
      (docs) {
        startups = docs.map((d) => Startup.fromJson(d)).toList();
        notifyListeners();
      },
      onError: (e) => debugPrint('Firestore startups stream error: $e'),
    );

    _membersSub = FirebaseService.watchCollection('members').listen(
      (docs) {
        members = docs.map((d) => Member.fromJson(d)).toList();
        notifyListeners();
      },
      onError: (e) => debugPrint('Firestore members stream error: $e'),
    );
  }

  void _save() async {
    notifyListeners();
    try {
      final sp = await SharedPreferences.getInstance();
      sp.setString(
        'dan_state',
        jsonEncode({
          'role': role?.index,
          'userId': userId,
          'name': name,
          'userEmail': userEmail,
          'userPhone': userPhone,
          'onboarded': onboarded,
          'isVerifiedInvestor': isVerifiedInvestor,
          'activePlan': activePlan,
          'membershipId': membershipId,
          'receiptNo': receiptNo,
          'paymentId': paymentId,
          'planPurchasedAt': planPurchasedAt?.toIso8601String(),
          'prefs': prefs,
          'bookings': bookings,
          'watchlist': watchlist,
          'rsvps': rsvps,
          'notes': notifications.map((n) => n.toJson()).toList(),
          'posts': posts.map((p) => p.toJson()).toList(),
          'startups': startups.map((s) => s.toJson()).toList(),
          'members': members.map((m) => m.toJson()).toList(),
        }),
      );
    } catch (e) {
      debugPrint('Error saving DAN state: $e');
    }
  }

  void signIn(
    Role r,
    String n, {
    bool signup = false,
    String? id,
    String? email,
    String? phone,
  }) {
    role = r;
    name = n.isEmpty ? r.label : n;
    userId = (id != null && id.isNotEmpty) ? id : resolveUserId(name, r);
    userEmail = (email != null && email.isNotEmpty) ? email : _defaultEmail(userId, name);
    userPhone = (phone != null && phone.isNotEmpty) ? phone : _defaultPhone(userId);
    onboarded = !signup;
    if (signup) {
      isVerifiedInvestor = false;
    }
    if (FirebaseService.isReady && FirebaseService.currentUid != null) {
      _bindFirestoreStreams();
    }
    _save();
  }

  void completeInvestorRegistration() {
    isVerifiedInvestor = true;
    notifications.insert(
      0,
      DanNotification(text: 'Investor profile verified! Live syndicates are now unlocked.'),
    );
    if (FirebaseService.isReady && userId.isNotEmpty) {
      FirebaseService.updateUserProfile(userId, {'isVerifiedInvestor': true});
    }
    _save();
  }

  void signOut() {
    _postsSub?.cancel();
    _startupsSub?.cancel();
    _membersSub?.cancel();
    FirebaseService.signOut();
    role = null;
    userId = '';
    name = '';
    userEmail = '';
    userPhone = '';
    isVerifiedInvestor = false;
    activePlan = '';
    membershipId = '';
    receiptNo = '';
    paymentId = '';
    planPurchasedAt = null;
    bookings.clear();
    watchlist.clear();
    rsvps.clear();
    blockedAuthors.clear();
    reportedPostIds.clear();
    notifications.clear();
    prefs.clear();
    _save();
  }

  void activateMembershipPlan({
    required String plan,
    required String membershipId,
    String receiptNo = '',
    String paymentId = '',
  }) {
    activePlan = plan;
    this.membershipId = membershipId;
    this.receiptNo = receiptNo;
    this.paymentId = paymentId;
    planPurchasedAt = DateTime.now();
    notifications.insert(
      0,
      DanNotification(text: 'Membership activated: $plan (ID: $membershipId)'),
    );
    if (FirebaseService.isReady && userId.isNotEmpty) {
      FirebaseService.updateUserProfile(userId, {
        'activePlan': plan,
        'membershipId': membershipId,
        'receiptNo': receiptNo,
        'paymentId': paymentId,
      });
    }
    _save();
  }

  void finishOnboarding(Map p) {
    prefs = p;
    onboarded = true;
    if (FirebaseService.isReady && userId.isNotEmpty) {
      FirebaseService.updateUserProfile(userId, {'onboarded': true, 'prefs': p});
    }
    _save();
  }

  List<Post> get visible => posts.where((p) {
        if (reportedPostIds.contains(p.id) || blockedAuthors.contains(p.author)) {
          return false;
        }
        if (role == null || role == Role.operator) return true;
        if (p.to == null) return true;
        return p.to == role;
      }).toList();

  void reportPost(Post p, {String reason = 'Inappropriate content'}) {
    if (!reportedPostIds.contains(p.id)) {
      reportedPostIds.add(p.id);
    }
    FirebaseService.reportContent(
      targetType: 'post',
      targetId: p.id,
      reason: reason,
      reporterUid: userId,
    );
    notifications.insert(0, DanNotification(text: 'Report submitted for "${p.title}". Thank you for keeping DAN safe.'));
    _syncUserLists();
    _save();
  }

  void blockAuthor(String authorName) {
    final clean = authorName.trim();
    if (clean.isNotEmpty && !blockedAuthors.contains(clean)) {
      blockedAuthors.add(clean);
      notifications.insert(0, DanNotification(text: 'Blocked posts from $clean.'));
      _syncUserLists();
      _save();
    }
  }

  void unblockAuthor(String authorName) {
    if (blockedAuthors.remove(authorName)) {
      notifications.insert(0, DanNotification(text: 'Unblocked $authorName.'));
      _syncUserLists();
      _save();
    }
  }

  Future<Map<String, dynamic>> deleteAccount() async {
    final res = await FirebaseService.deleteCurrentUser(userId);
    if (res['success'] == true) {
      signOut();
    }
    return res;
  }

  List<Startup> get live => startups.where((s) => s.status == 'live').toList();
  List<Startup> get pending => startups.where((s) => s.status != 'live').toList();

  void toggleInterest(Post p) {
    final uid = userId.isNotEmpty ? userId : resolveUserId(name, role);
    p.interested.contains(uid) ? p.interested.remove(uid) : p.interested.add(uid);
    if (FirebaseService.isReady) FirebaseService.upsertDoc('posts', p.id, p.toJson());
    _save();
  }

  void toggleLike(Post p) {
    final uid = userId.isNotEmpty ? userId : resolveUserId(name, role);
    p.likes.contains(uid) ? p.likes.remove(uid) : p.likes.add(uid);
    if (FirebaseService.isReady) FirebaseService.upsertDoc('posts', p.id, p.toJson());
    _save();
  }

  void addComment(Post p, String text) {
    if (text.trim().isEmpty) return;
    final authorName = name.isEmpty ? (role?.label ?? 'Member') : name;
    p.comments.add(Comment(author: authorName, text: text.trim(), createdAt: DateTime.now()));
    if (FirebaseService.isReady) FirebaseService.upsertDoc('posts', p.id, p.toJson());
    _save();
  }

  void addPost(Post p) {
    posts.insert(0, p);
    notifications.insert(0, DanNotification(text: 'New post published: "${p.title}"'));
    if (FirebaseService.isReady) FirebaseService.upsertDoc('posts', p.id, p.toJson());
    _save();
  }

  void deletePost(String postId) {
    posts.removeWhere((p) => p.id == postId);
    if (FirebaseService.isReady) FirebaseService.deleteDoc('posts', postId);
    _save();
  }

  void _syncUserLists() {
    if (FirebaseService.isReady && userId.isNotEmpty) {
      FirebaseService.updateUserProfile(userId, {
        'bookings': bookings,
        'watchlist': watchlist,
        'rsvps': rsvps,
        'blockedAuthors': blockedAuthors,
        'reportedPostIds': reportedPostIds,
        'notes': notifications.map((n) => n.toJson()).toList(),
      });
    }
  }

  void book(String s) {
    bookings.insert(0, s);
    notifications.insert(0, DanNotification(text: 'Confirmed booking: $s'));
    _syncUserLists();
    _save();
  }

  void cancelBooking(String b) {
    bookings.remove(b);
    notifications.insert(0, DanNotification(text: 'Cancelled session: $b'));
    _syncUserLists();
    _save();
  }

  void requestIntro(Member m, String note) {
    notifications.insert(0, DanNotification(text: 'Intro request dispatched with ${m.name} ($note)'));
    _syncUserLists();
    _save();
  }

  void dispatchIntro(String angelName, String startupName) {
    notifications.insert(0, DanNotification(text: '3-way intro dispatched between $angelName and $startupName'));
    _syncUserLists();
    _save();
  }

  void requestAllocation(Startup s, num lakh, {String note = '', String utr = ''}) {
    final user = name.isEmpty ? (role?.label ?? 'Investor') : name;
    final noteInfo = note.isNotEmpty ? ' · Note: $note' : '';
    final utrInfo = utr.isNotEmpty ? ' · UTR: $utr' : '';
    s.committers.add('$user · Requested ${fmt(lakh)}$noteInfo$utrInfo');
    final commitment = AllocationCommitment(
      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
      investorId: userId.isNotEmpty ? userId : resolveUserId(user, role),
      investorName: user,
      amountLakhs: lakh,
      status: 'pending',
      note: note,
      utr: utr,
    );
    s.commitments.add(commitment);
    notifications.insert(0, DanNotification(text: 'Allocation request for ${fmt(lakh)} in ${s.name} submitted to DAN Deal Desk.'));
    if (FirebaseService.isReady) FirebaseService.upsertDoc('startups', s.id, s.toJson());
    _save();
  }

  bool isWatchlisted(String startupId) => watchlist.contains(startupId);

  void toggleWatchlist(String startupId) {
    if (watchlist.contains(startupId)) {
      watchlist.remove(startupId);
    } else {
      watchlist.add(startupId);
    }
    _syncUserLists();
    _save();
  }

  bool isRsvped(String eventTitle) => rsvps.contains(eventTitle);

  void rsvpEvent(String eventTitle) {
    if (rsvps.contains(eventTitle)) {
      rsvps.remove(eventTitle);
    } else {
      rsvps.add(eventTitle);
      notifications.insert(0, DanNotification(text: 'RSVP confirmed for event: $eventTitle'));
    }
    _syncUserLists();
    _save();
  }

  String resolveDisplayName(String idOrName) {
    final clean = idOrName.trim();
    if (clean == userId && name.isNotEmpty) return name;
    for (final m in members) {
      if (m.name == clean) return clean;
      if (m.id == clean || resolveUserId(m.name, null) == clean) return m.name;
    }
    return formatDisplayName(idOrName);
  }

  void confirmAllocation(Startup s, int committerIndex) {
    if (committerIndex < 0 || committerIndex >= s.committers.length) return;
    final entry = s.committers[committerIndex];
    if (!entry.contains('Requested')) return;
    final regCr = RegExp(r'₹(\d+(?:\.\d+)?)Cr');
    final regLakh = RegExp(r'₹(\d+(?:\.\d+)?)L');
    num lakh = 0;
    final mCr = regCr.firstMatch(entry);
    if (mCr != null) {
      lakh = (double.tryParse(mCr.group(1)!) ?? 0) * 100;
    } else {
      final mLakh = regLakh.firstMatch(entry);
      if (mLakh != null) {
        lakh = double.tryParse(mLakh.group(1)!) ?? 0;
      }
    }
    if (lakh <= 0) lakh = s.minTicket;

    s.committed += lakh;
    final user = entry.split('·').first.trim();
    s.committers[committerIndex] = '$user · ${fmt(lakh)} · Confirmed by Desk';
    for (final c in s.commitments) {
      if (c.investorName == user && c.status == 'pending') {
        c.status = 'confirmed';
        break;
      }
    }
    notifications.insert(0, DanNotification(text: 'Capital commitment of ${fmt(lakh)} to ${s.name} recorded.'));
    if (FirebaseService.isReady) FirebaseService.upsertDoc('startups', s.id, s.toJson());
    _save();
  }

  void rejectAllocation(Startup s, int committerIndex, {String reason = ''}) {
    if (committerIndex < 0 || committerIndex >= s.committers.length) return;
    final entry = s.committers[committerIndex];
    final user = entry.split('·').first.trim();
    final reasonText = reason.isNotEmpty ? ' ($reason)' : '';
    s.committers[committerIndex] = '$user · Rejected by Desk$reasonText';
    for (final c in s.commitments) {
      if (c.investorName == user && c.status == 'pending') {
        c.status = 'rejected';
        break;
      }
    }
    notifications.insert(0, DanNotification(text: 'Allocation request for ${s.name} declined$reasonText.'));
    if (FirebaseService.isReady) FirebaseService.upsertDoc('startups', s.id, s.toJson());
    _save();
  }

  void commit(Startup s, num lakh, {String utr = ''}) {
    s.committed += lakh;
    final utrInfo = utr.isNotEmpty ? ' · UTR: $utr' : '';
    final user = name.isEmpty ? (role?.label ?? 'Investor') : name;
    s.committers.add('$user · ${fmt(lakh)}$utrInfo');
    s.commitments.add(AllocationCommitment(
      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
      investorId: userId.isNotEmpty ? userId : resolveUserId(user, role),
      investorName: user,
      amountLakhs: lakh,
      status: 'confirmed',
      utr: utr,
    ));
    notifications.insert(0, DanNotification(text: 'Capital commitment of ${fmt(lakh)} to ${s.name} recorded.'));
    if (FirebaseService.isReady) FirebaseService.upsertDoc('startups', s.id, s.toJson());
    _save();
  }

  void ask(Startup s, String q) {
    final user = name.isEmpty ? (role?.label ?? 'Investor') : name;
    s.qa.add(QA(q, user));
    notifications.insert(0, DanNotification(text: 'Due diligence question posted for ${s.name}'));
    if (FirebaseService.isReady) FirebaseService.upsertDoc('startups', s.id, s.toJson());
    _save();
  }

  void answer(QA q, String a) {
    q.a = a;
    if (FirebaseService.isReady) {
      for (final s in startups) {
        if (s.qa.contains(q)) {
          FirebaseService.upsertDoc('startups', s.id, s.toJson());
          break;
        }
      }
    }
    _save();
  }

  void apply(Startup s) {
    startups.add(s);
    notifications.insert(0, DanNotification(text: 'Application submitted for IC review: ${s.name}'));
    if (FirebaseService.isReady) FirebaseService.upsertDoc('startups', s.id, s.toJson());
    _save();
  }

  void setStatus(Startup s, String st) {
    s.status = st;
    if (st == 'live') {
      final p = Post(
        id: 'p${s.id}',
        cat: 'Founder Spotlight',
        author: 'DAN Deal Desk',
        startup: s.name,
        sector: s.sector,
        ask: fmt(s.target),
        title: '${s.name} is now raising ${fmt(s.target)} syndicate round',
        body: s.overview,
      );
      posts.insert(0, p);
      if (FirebaseService.isReady) FirebaseService.upsertDoc('posts', p.id, p.toJson());
    }
    if (FirebaseService.isReady) FirebaseService.upsertDoc('startups', s.id, s.toJson());
    _save();
  }

  int get unreadNotificationsCount => notifications.where((n) => !n.isRead).length;

  void markNotificationsRead() {
    var changed = false;
    for (final n in notifications) {
      if (!n.isRead) {
        n.isRead = true;
        changed = true;
      }
    }
    if (changed) {
      _save();
    }
  }

  void removeNotification(int index) {
    if (index >= 0 && index < notifications.length) {
      notifications.removeAt(index);
      _save();
    }
  }

  void clearNotifications() {
    notifications.clear();
    _save();
  }

  void resetData() {
    watchlist.clear();
    rsvps.clear();
    bookings.clear();
    notifications.clear();
    prefs.clear();
    posts = _seedPosts();
    startups = _seedStartups();
    members = _seedMembers();
    _save();
  }
}
