import 'package:flutter/material.dart';
import 'main.dart';
import 'state.dart';
import 'ui.dart';
import 'services/backend_service.dart';

class Questionnaire extends StatefulWidget {
  const Questionnaire({super.key});
  @override
  State<Questionnaire> createState() => _QState();
}

class _QState extends State<Questionnaire> {
  int step = 0;

  // Investor fields
  final investorSectors = <String>{'AI', 'FinTech'};
  final investorStages = <String>{'Seed', 'Pre-Series A'};
  String cheque = '₹25L - ₹50L';
  String annualGoal = '4-8 Syndicate Deals';
  bool accredited = false;

  // Founder fields
  final startupNameCtrl = TextEditingController();
  final websiteCtrl = TextEditingController();
  final deckUrlCtrl = TextEditingController();
  String founderSector = 'AI & DeepTech';
  String founderStage = 'Seed Stage';
  String targetRound = '₹1.5 Cr';

  // Operator fields
  String deskAssignment = 'Due Diligence & Valuation Desk';
  final operatorFocus = <String>{'AI & DeepTech', 'CleanTech & Energy'};
  String clearanceLevel = 'Senior IC Associate';
  bool operatorAgreed = true;

  @override
  void dispose() {
    startupNameCtrl.dispose();
    websiteCtrl.dispose();
    deckUrlCtrl.dispose();
    super.dispose();
  }

  Widget _chips(List<String> options, Set<String> selected) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final s in options)
            FilterChip(
              label: Text(s),
              selected: selected.contains(s),
              selectedColor: gold,
              backgroundColor: card,
              checkmarkColor: ink,
              side: const BorderSide(color: line),
              labelStyle: TextStyle(
                color: selected.contains(s) ? ink : Colors.white,
                fontWeight: selected.contains(s) ? FontWeight.bold : FontWeight.normal,
              ),
              onSelected: (v) => setState(() => v ? selected.add(s) : selected.remove(s)),
            ),
        ],
      );

  Widget _singleChoice(List<String> options, String current, void Function(String) onSelect) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final c in options)
            ChoiceChip(
              label: Text(c),
              selected: current == c,
              selectedColor: gold,
              backgroundColor: card,
              side: const BorderSide(color: line),
              labelStyle: TextStyle(
                color: current == c ? ink : Colors.white,
                fontWeight: current == c ? FontWeight.bold : FontWeight.normal,
              ),
              onSelected: (_) => onSelect(c),
            ),
        ],
      );

  InputDecoration _inputDeco(String label, String hint, IconData icon) => InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: gold, size: 20),
        filled: true,
        fillColor: card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: line)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: line)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: gold)),
      );

  @override
  Widget build(BuildContext context) {
    final role = app.role ?? Role.investor;

    final titles = switch (role) {
      Role.founder => [
          'What is your startup called?',
          'Sector & funding stage',
          'Target round size & pitch deck',
        ],
      Role.investor => [
          'Which sectors excite you?',
          'Stages & check size',
          'Accreditation & compliance',
        ],
      Role.operator => [
          'Select your desk assignment',
          'Syndicate focus area',
          'Desk clearance & compliance',
        ],
    };

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TAILOR YOUR ${role.label.toUpperCase()} DESK · ${step + 1}/3',
                style: const TextStyle(
                  color: gold,
                  fontSize: 11,
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: (step + 1) / 3,
                color: gold,
                backgroundColor: line,
                minHeight: 4,
              ),
              const SizedBox(height: 24),
              Text(titles[step], style: serif(28)),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: switch (role) {
                    Role.founder => _buildFounderStep(step),
                    Role.investor => _buildInvestorStep(step),
                    Role.operator => _buildOperatorStep(step),
                  },
                ),
              ),
              Row(children: [
                if (step > 0) ...[
                  OutlinedButton(
                    onPressed: () => setState(() => step--),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: line),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                    ),
                    child: const Text('Back', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: GoldButton(
                    step < 2 ? 'Continue' : 'Enter ${role.label} Desk',
                    onTap: _onContinue,
                  ),
                ),
              ]),
              if (step < 2) ...[
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: () => app.finishOnboarding({}),
                    child: const Text('Skip for now', style: TextStyle(color: muted)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFounderStep(int stepIndex) {
    switch (stepIndex) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Enter company name and website or LinkedIn link:', style: TextStyle(color: muted, fontSize: 13)),
            const SizedBox(height: 14),
            TextField(
              controller: startupNameCtrl,
              decoration: _inputDeco('Startup Name', 'e.g. AeroTech AI Labs', Icons.rocket_launch_outlined),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: websiteCtrl,
              decoration: _inputDeco('Website / LinkedIn URL', 'https://aerotech.ai', Icons.language_outlined),
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('PRIMARY SECTOR FOCUS', style: TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.4)),
            const SizedBox(height: 10),
            _singleChoice(
              ['AI & DeepTech', 'HealthTech', 'CleanTech', 'FinTech', 'B2B SaaS', 'Consumer & D2C', 'Logistics'],
              founderSector,
              (v) => setState(() => founderSector = v),
            ),
            const SizedBox(height: 24),
            const Text('CURRENT FUNDING STAGE', style: TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.4)),
            const SizedBox(height: 10),
            _singleChoice(
              ['Pre-seed', 'Seed Stage', 'Pre-Series A', 'Series A'],
              founderStage,
              (v) => setState(() => founderStage = v),
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('TARGET ROUND SIZE', style: TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.4)),
            const SizedBox(height: 10),
            _singleChoice(
              ['₹50 Lakhs', '₹1.0 Cr', '₹1.5 Cr', '₹2.5 Cr+', '₹5.0 Cr+'],
              targetRound,
              (v) => setState(() => targetRound = v),
            ),
            const SizedBox(height: 20),
            const Text('PITCH DECK URL', style: TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.4)),
            const SizedBox(height: 10),
            TextField(
              controller: deckUrlCtrl,
              decoration: _inputDeco('Pitch Deck Link (Google Drive / DocSend)', 'https://drive.google.com/deck.pdf', Icons.link),
            ),
          ],
        );
    }
  }

  Widget _buildInvestorStep(int stepIndex) {
    switch (stepIndex) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select target industries for syndicate allocations:', style: TextStyle(color: muted, fontSize: 13)),
            const SizedBox(height: 12),
            _chips(
              ['AI', 'FinTech', 'B2B SaaS', 'HealthTech', 'CleanTech', 'Consumer & D2C', 'DeepTech', 'Logistics'],
              investorSectors,
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('PREFERRED STAGES', style: TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.4)),
            const SizedBox(height: 10),
            _chips(['Pre-seed', 'Seed', 'Pre-Series A', 'Series A'], investorStages),
            const SizedBox(height: 22),
            const Text('AVERAGE CHEQUE SIZE', style: TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.4)),
            const SizedBox(height: 10),
            _singleChoice(
              ['₹10L - ₹25L', '₹25L - ₹50L', '₹50L - ₹1Cr', '₹1Cr+'],
              cheque,
              (v) => setState(() => cheque = v),
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
              child: CheckboxListTile(
                value: accredited,
                activeColor: gold,
                checkColor: ink,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text(
                  'I confirm I am an accredited investor as per SEBI AIF / Investor norms with qualifying net worth and investment criteria.',
                  style: TextStyle(fontSize: 13, height: 1.45),
                ),
                onChanged: (v) => setState(() => accredited = v ?? false),
              ),
            ),
            const SizedBox(height: 16),
            const Text('ANNUAL INVESTMENT GOAL', style: TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.4)),
            const SizedBox(height: 10),
            _singleChoice(
              ['1-3 Syndicate Deals', '4-8 Syndicate Deals', '8+ Portfolio Deals'],
              annualGoal,
              (v) => setState(() => annualGoal = v),
            ),
          ],
        );
    }
  }

  Widget _buildOperatorStep(int stepIndex) {
    switch (stepIndex) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Choose your primary syndicate desk responsibility:', style: TextStyle(color: muted, fontSize: 13)),
            const SizedBox(height: 12),
            _singleChoice(
              [
                'Due Diligence & Valuation Desk',
                'Deal Sourcing & Curation Desk',
                'SPV Legal & Escrow Desk',
                'Founder Relations & Mentorship Desk',
              ],
              deskAssignment,
              (v) => setState(() => deskAssignment = v),
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('SECTOR COVERAGE AREA', style: TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.4)),
            const SizedBox(height: 10),
            _chips(
              [
                'AI & DeepTech',
                'HealthTech & Biotech',
                'CleanTech & Energy',
                'Enterprise SaaS & FinTech',
                'Consumer & Logistics',
              ],
              operatorFocus,
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('DESK CLEARANCE LEVEL', style: TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.4)),
            const SizedBox(height: 10),
            _singleChoice(
              ['Analyst Operator', 'Senior IC Associate', 'Syndicate Desk Lead'],
              clearanceLevel,
              (v) => setState(() => clearanceLevel = v),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
              child: CheckboxListTile(
                value: operatorAgreed,
                activeColor: gold,
                checkColor: ink,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text(
                  'I confirm strict adherence to DAN Deal Desk confidentiality agreements, escrow handling policies, and SEBI compliance.',
                  style: TextStyle(fontSize: 13, height: 1.45),
                ),
                onChanged: (v) => setState(() => operatorAgreed = v ?? false),
              ),
            ),
          ],
        );
    }
  }

  void _onContinue() {
    final role = app.role ?? Role.investor;

    if (step == 0 && role == Role.founder && startupNameCtrl.text.trim().isEmpty) {
      danToast(context, 'Please enter your startup name to continue.', isSuccess: false);
      return;
    }

    if (step == 0 && role == Role.investor && investorSectors.isEmpty) {
      danToast(context, 'Please select at least one sector of interest.', isSuccess: false);
      return;
    }

    if (step < 2) {
      setState(() => step++);
      return;
    }

    // Step 2 validations
    if (role == Role.investor && !accredited) {
      danToast(context, 'Please confirm your accredited investor status under SEBI guidelines.', isSuccess: false);
      return;
    }

    if (role == Role.operator && !operatorAgreed) {
      danToast(context, 'Please confirm adherence to DAN confidentiality and compliance terms.', isSuccess: false);
      return;
    }

    // Complete onboarding and dispatch
    final userEmail = app.userEmail.isNotEmpty
        ? app.userEmail
        : (app.name.contains('@') ? app.name : '${app.userId}@delhiangelnetwork.in');
    final userPhone = app.userPhone.isNotEmpty ? app.userPhone : '+91 98100 00000';

    if (role == Role.founder) {
      final sName = startupNameCtrl.text.trim().isEmpty ? 'My Startup' : startupNameCtrl.text.trim();
      final webUrl = websiteCtrl.text.trim().isNotEmpty
          ? (websiteCtrl.text.trim().startsWith(RegExp(r'https?://', caseSensitive: false))
              ? websiteCtrl.text.trim()
              : 'https://${websiteCtrl.text.trim()}')
          : '';
      final deckUrl = deckUrlCtrl.text.trim().isNotEmpty
          ? (deckUrlCtrl.text.trim().startsWith(RegExp(r'https?://', caseSensitive: false))
              ? deckUrlCtrl.text.trim()
              : 'https://${deckUrlCtrl.text.trim()}')
          : '';

      BackendService.submitFounderApplication(
        fullName: app.name,
        email: userEmail,
        phone: userPhone,
        companyName: sName,
        businessSector: founderSector,
        companyStage: founderStage,
        askAmount: targetRound,
        companyWebsite: webUrl,
        pitchDeckUrl: deckUrl,
        message: 'Onboarded via Founder Questionnaire. Target Round: $targetRound.',
      );
      final num targetAmt = switch (targetRound) {
        '₹50L' => 50,
        '₹1 Cr' => 100,
        '₹1.5 Cr' => 150,
        '₹3 Cr' => 300,
        '₹5 Cr+' => 500,
        _ => 150,
      };
      final newStartup = Startup(
        id: 's_${DateTime.now().millisecondsSinceEpoch}',
        name: sName,
        target: targetAmt,
        committed: 0,
        minTicket: 25,
        daysLeft: 30,
        sector: founderSector,
        stage: founderStage,
        owner: app.name,
        overview: 'Venture raising $targetRound. Deck: $deckUrl',
        spv: 'DAN-SPV-${sName.replaceAll(RegExp(r'\s+'), '').toUpperCase()}',
        bank: 'HDFC Escrow (Pending IC Approval)',
        status: 'pending',
        deckUrl: deckUrl,
      );
      app.apply(newStartup);

      app.finishOnboarding({
        'startupName': sName,
        'website': webUrl,
        'sector': founderSector,
        'stage': founderStage,
        'round': targetRound,
        'deckUrl': deckUrl,
      });
    } else if (role == Role.investor) {
      BackendService.submitInvestorRegistration(
        fullName: app.name,
        email: userEmail,
        phone: userPhone,
        accredited: accredited ? 'Yes' : 'Pending',
        investmentRange: cheque,
        sectors: investorSectors.toList(),
      );
      app.finishOnboarding({
        'sectors': investorSectors.toList(),
        'stages': investorStages.toList(),
        'cheque': cheque,
        'accredited': accredited,
      });
    } else {
      // Operator
      BackendService.submitContactInquiry(
        name: app.name,
        email: app.userEmail.isNotEmpty ? app.userEmail : 'operator@delhiangelnetwork.in',
        phone: userPhone,
        subject: 'Operator Onboarded: $deskAssignment ($clearanceLevel)',
        message: 'Desk: $deskAssignment\nClearance: $clearanceLevel\nFocus: ${operatorFocus.join(", ")}',
      );
      app.finishOnboarding({
        'desk': deskAssignment,
        'focus': operatorFocus.toList(),
        'clearance': clearanceLevel,
      });
    }
  }
}

