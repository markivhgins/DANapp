import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'main.dart';
import 'services/backend_service.dart';
import 'services/firebase_service.dart';
import 'state.dart';
import 'ui.dart';
import 'website_pages.dart';

enum _AuthMode { password, emailOtp, smsOtp }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  Role role = Role.investor;
  bool signup = false;
  _AuthMode authMode = _AuthMode.password;
  bool otpSent = false;
  bool loading = false;
  bool obscurePass = true;
  int _otpCooldown = 0;
  int _otpAttempts = 0;
  Timer? _cooldownTimer;
  final name = TextEditingController();
  final email = TextEditingController();
  final pass = TextEditingController();
  final phone = TextEditingController();
  final otpCtrl = TextEditingController();

  static const _operatorEmails = {'operator@delhiangelnetwork.in', 'raushan@delhiangelnetwork.in'};
  static const _operatorSecret = 'DAN@Operator2026';

  InputDecoration deco(String h, IconData i, {Widget? suffix}) => InputDecoration(
        hintText: h,
        hintStyle: const TextStyle(fontSize: 13, color: muted),
        prefixIcon: Icon(i, color: gold, size: 18),
        suffixIcon: suffix,
        filled: true,
        fillColor: card,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: line)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: line)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: gold)),
      );

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    name.dispose();
    email.dispose();
    pass.dispose();
    phone.dispose();
    otpCtrl.dispose();
    super.dispose();
  }

  String _resolveName(String mail) {
    if (signup) {
      return name.text.trim().isNotEmpty ? name.text.trim() : role.label;
    }
    if (mail.contains('raushan') || mail.contains('operator')) return 'Raushan Kumar';
    return mail.split('@').first;
  }

  Future<void> _submitPasswordAuth() async {
    final mail = email.text.trim().toLowerCase();
    final pwd = pass.text;

    if (mail.isEmpty || !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(mail)) {
      danToast(context, 'Please enter a valid email address.', isSuccess: false);
      return;
    }
    if (pwd.length < 6) {
      danToast(context, 'Password must be at least 6 characters.', isSuccess: false);
      return;
    }

    // Specific email + password combination logs in as DAN Operator from either Investor or Founder
    if (!signup && _operatorEmails.contains(mail) && pwd == _operatorSecret) {
      app.signIn(
        Role.operator,
        'Raushan Kumar',
        email: mail,
        phone: '+919220820207',
      );
      return;
    }

    setState(() => loading = true);

    if (signup) {
      if (name.text.trim().isEmpty) {
        setState(() => loading = false);
        danToast(context, 'Please enter your full name.', isSuccess: false);
        return;
      }
      final digitsPhone = phone.text.trim();
      if (digitsPhone.isNotEmpty && digitsPhone.length != 10) {
        setState(() => loading = false);
        danToast(context, 'Please enter a valid 10-digit phone number.', isSuccess: false);
        return;
      }
      final res = FirebaseService.isReady
          ? await FirebaseService.signUpWithEmail(
              fullName: name.text.trim(),
              email: mail,
              phone: phone.text.trim(),
              password: pwd,
              role: role.name,
            )
          : await BackendService.signupUser(
              fullName: name.text.trim(),
              email: mail,
              phone: phone.text.trim(),
              password: pwd,
              role: role.name,
            );
      if (!mounted) return;
      setState(() => loading = false);

      if (res['success'] == false) {
        danToast(context, res['error']?.toString() ?? 'Sign up failed.', isSuccess: false);
        return;
      }
      app.signIn(
        role,
        name.text.trim(),
        signup: true,
        id: res['uid']?.toString(),
        email: mail,
        phone: phone.text.trim().isNotEmpty ? phone.text.trim() : null,
      );
      return;
    }

    // Sign In against Firebase Auth (when initialized) or GAS backend
    final res = FirebaseService.isReady
        ? await FirebaseService.signInWithEmail(email: mail, password: pwd)
        : await BackendService.loginUser(email: mail, password: pwd);
    if (!mounted) return;
    setState(() => loading = false);

    if (res['success'] == false) {
      danToast(context, res['error']?.toString() ?? 'Invalid credentials.', isSuccess: false);
      return;
    }

    final userMap = res['user'];
    if (userMap is Map) {
      final serverRoleStr = (userMap['role'] ?? role.name).toString().toLowerCase();
      final resolvedRole = serverRoleStr == 'operator'
          ? Role.operator
          : (serverRoleStr == 'founder' ? Role.founder : Role.investor);
      final resolvedName = (userMap['fullName'] ?? _resolveName(mail)).toString();
      final resolvedPhone = (userMap['phone'] ?? '').toString();
      final activePlan = (userMap['activePlan'] ?? '').toString();
      final memId = (userMap['membershipId'] ?? '').toString();
      final verified = userMap['isVerifiedInvestor'] == true;

      app.signIn(
        resolvedRole,
        resolvedName,
        id: res['uid']?.toString(),
        email: mail,
        phone: resolvedPhone.isNotEmpty ? resolvedPhone : null,
      );
      if (verified) {
        app.isVerifiedInvestor = true;
      }
      if (activePlan.isNotEmpty && memId.isNotEmpty) {
        app.activateMembershipPlan(plan: activePlan, membershipId: memId);
      }
    } else {
      // Fallback when GAS endpoint isn't republished with login action yet
      app.signIn(
        role,
        _resolveName(mail),
        email: mail,
        phone: phone.text.trim().isNotEmpty ? phone.text.trim() : null,
      );
    }
  }

  void _startOtpCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _otpCooldown = 60);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_otpCooldown <= 1) {
        t.cancel();
        setState(() => _otpCooldown = 0);
      } else {
        setState(() => _otpCooldown--);
      }
    });
  }

  Future<void> _sendGoogleOtp() async {
    final mail = email.text.trim().toLowerCase();
    if (mail.isEmpty || !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(mail)) {
      danToast(context, 'Please enter a valid email address for Google OTP.', isSuccess: false);
      return;
    }
    if (_otpCooldown > 0) {
      danToast(context, 'Please wait ${_otpCooldown}s before requesting another OTP.', isSuccess: false);
      return;
    }
    if (_otpAttempts >= 5) {
      danToast(context, 'Maximum OTP requests reached for this session. Try again later.', isSuccess: false);
      return;
    }
    setState(() => loading = true);
    final res = await BackendService.sendOtp(email: mail, fullName: _resolveName(mail));
    if (!mounted) return;
    final actuallySent = res['success'] == true && res['otpSent'] == true;
    setState(() {
      loading = false;
      if (actuallySent) {
        otpSent = true;
        _otpAttempts++;
      }
    });
    if (actuallySent) {
      _startOtpCooldown();
      danToast(context, 'Google OTP sent to $mail.');
    } else if (res['success'] == true) {
      danToast(
        context,
        'OTP service is not yet deployed on Apps Script. Please re-deploy Code.gs or use Google / Password sign-in.',
        isSuccess: false,
      );
    } else {
      danToast(context, res['error']?.toString() ?? 'Failed to send OTP.', isSuccess: false);
    }
  }

  Future<void> _sendSmsOtp() async {
    final digits = phone.text.trim();
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(digits)) {
      danToast(context, 'Please enter a valid 10-digit Indian mobile number.', isSuccess: false);
      return;
    }
    if (_otpCooldown > 0) {
      danToast(context, 'Please wait ${_otpCooldown}s before requesting another OTP.', isSuccess: false);
      return;
    }
    if (_otpAttempts >= 5) {
      danToast(context, 'Maximum OTP requests reached for this session. Try again later.', isSuccess: false);
      return;
    }
    setState(() => loading = true);
    final res = await BackendService.sendSmsOtp(phone: digits);
    if (!mounted) return;
    final actuallySent = res['success'] == true && res['otpSent'] == true;
    setState(() {
      loading = false;
      if (actuallySent) {
        otpSent = true;
        _otpAttempts++;
      }
    });
    if (actuallySent) {
      _startOtpCooldown();
      danToast(context, 'SMS OTP sent to +91 $digits.');
    } else {
      danToast(context, res['error']?.toString() ?? 'Failed to send SMS OTP.', isSuccess: false);
    }
  }

  Future<void> _verifyAndSignInWithSmsOtp() async {
    final digits = phone.text.trim();
    final code = otpCtrl.text.trim();
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(digits)) {
      danToast(context, 'Please enter a valid 10-digit Indian mobile number.', isSuccess: false);
      return;
    }
    if (code.length < 6) {
      danToast(context, 'Please enter the 6-digit SMS OTP.', isSuccess: false);
      return;
    }
    setState(() => loading = true);
    final res = await BackendService.verifySmsOtp(phone: digits, otp: code);
    if (!mounted) return;
    if (res['success'] == true && (res['verified'] == true || res['verified'] == null)) {
      final backendUser = res['user'] is Map ? Map<String, dynamic>.from(res['user'] as Map) : null;
      final fbRes = await FirebaseService.findOrCreatePhoneUser(
        phone10: digits,
        defaultRole: role.name,
        backendUser: backendUser,
      );
      if (!mounted) return;
      setState(() => loading = false);
      final profile = fbRes['profile'] as Map<String, dynamic>? ?? {};
      final serverRoleStr = (profile['role'] ?? role.name).toString().toLowerCase();
      final resolvedRole = serverRoleStr == 'operator'
          ? Role.operator
          : (serverRoleStr == 'founder' ? Role.founder : Role.investor);
      app.signIn(
        resolvedRole,
        (profile['fullName'] ?? (name.text.trim().isNotEmpty ? name.text.trim() : 'DAN Member')).toString(),
        signup: signup,
        id: fbRes['uid']?.toString(),
        email: (profile['email'] ?? '').toString(),
        phone: '+91 $digits',
      );
      if (profile['isVerifiedInvestor'] == true) {
        app.isVerifiedInvestor = true;
      }
      final activePlan = (profile['activePlan'] ?? '').toString();
      final memId = (profile['membershipId'] ?? '').toString();
      if (activePlan.isNotEmpty && memId.isNotEmpty) {
        app.activateMembershipPlan(plan: activePlan, membershipId: memId);
      }
    } else {
      setState(() => loading = false);
      danToast(context, res['error']?.toString() ?? 'Invalid or expired SMS OTP.', isSuccess: false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => loading = true);
    final res = await FirebaseService.signInWithGoogle(defaultRole: role.name);
    if (!mounted) return;
    setState(() => loading = false);
    if (res['success'] != true) {
      danToast(context, res['error']?.toString() ?? 'Google sign-in failed.', isSuccess: false);
      return;
    }
    final userMap = res['user'] as Map? ?? {};
    final serverRoleStr = (userMap['role'] ?? role.name).toString().toLowerCase();
    final resolvedRole = serverRoleStr == 'operator'
        ? Role.operator
        : (serverRoleStr == 'founder' ? Role.founder : Role.investor);
    app.signIn(
      resolvedRole,
      (userMap['fullName'] ?? 'Member').toString(),
      signup: res['isNew'] == true,
      id: res['uid']?.toString(),
      email: (userMap['email'] ?? '').toString(),
      phone: (userMap['phone'] ?? '').toString().isNotEmpty ? userMap['phone'].toString() : null,
    );
    if (userMap['isVerifiedInvestor'] == true) {
      app.isVerifiedInvestor = true;
    }
    final activePlan = (userMap['activePlan'] ?? '').toString();
    final memId = (userMap['membershipId'] ?? '').toString();
    if (activePlan.isNotEmpty && memId.isNotEmpty) {
      app.activateMembershipPlan(plan: activePlan, membershipId: memId);
    }
  }

  Future<void> _verifyAndSignInWithOtp() async {
    final mail = email.text.trim().toLowerCase();
    final code = otpCtrl.text.trim();
    if (code.length < 4) {
      danToast(context, 'Please enter the 6-digit OTP.', isSuccess: false);
      return;
    }
    setState(() => loading = true);
    final res = await BackendService.verifyOtp(email: mail, otp: code);
    if (!mounted) return;
    setState(() => loading = false);

    if (res['success'] == true && (res['verified'] == true || res['verified'] == null)) {
      final userMap = res['user'];
      if (userMap is Map) {
        final serverRoleStr = (userMap['role'] ?? role.name).toString().toLowerCase();
        final resolvedRole = serverRoleStr == 'operator'
            ? Role.operator
            : (serverRoleStr == 'founder' ? Role.founder : Role.investor);
        app.signIn(
          resolvedRole,
          (userMap['fullName'] ?? _resolveName(mail)).toString(),
          signup: signup,
          email: mail,
        );
      } else {
        app.signIn(
          role,
          _resolveName(mail),
          signup: signup,
          email: mail,
          phone: phone.text.trim().isNotEmpty ? phone.text.trim() : null,
        );
      }
    } else {
      danToast(context, res['error']?.toString() ?? 'Invalid or expired OTP.', isSuccess: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(center: Alignment(0, -1), radius: 1.2, colors: [Color(0xFF2A2514), ink]),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      Image.asset('assets/logo.png', height: 34),
                      const SizedBox(width: 10),
                      Expanded(child: Text('Delhi Angel Network', style: serif(18), overflow: TextOverflow.ellipsis)),
                    ]),
                    const SizedBox(height: 12),
                    Text('Backing high-velocity founders.', style: serif(24)),
                    Text('Mobilizing smart capital.', style: serif(24, c: gold)),
                    const SizedBox(height: 12),
                    const Text('I AM JOINING AS', style: TextStyle(color: gold, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(child: _compactRoleCard(Role.investor, 'Investor', Icons.trending_up)),
                      const SizedBox(width: 10),
                      Expanded(child: _compactRoleCard(Role.founder, 'Founder', Icons.rocket_launch_outlined)),
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                        child: _modeTab('Password', authMode == _AuthMode.password, () {
                          setState(() {
                            authMode = _AuthMode.password;
                            otpSent = false;
                            otpCtrl.clear();
                          });
                        }),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _modeTab('Email OTP', authMode == _AuthMode.emailOtp, () {
                          setState(() {
                            authMode = _AuthMode.emailOtp;
                            otpSent = false;
                            otpCtrl.clear();
                          });
                        }),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _modeTab('SMS OTP', authMode == _AuthMode.smsOtp, () {
                          setState(() {
                            authMode = _AuthMode.smsOtp;
                            otpSent = false;
                            otpCtrl.clear();
                          });
                        }),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    if (signup && authMode != _AuthMode.smsOtp) ...[
                      Row(children: [
                        Expanded(child: TextField(controller: name, decoration: deco('Full name', Icons.person_outline))),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: phone,
                            decoration: deco('10-digit Phone', Icons.phone_outlined),
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                          ),
                        ),
                      ]),
                      const SizedBox(height: 10),
                    ],
                    if (authMode == _AuthMode.smsOtp) ...[
                      if (signup) ...[
                        TextField(controller: name, decoration: deco('Full name', Icons.person_outline)),
                        const SizedBox(height: 10),
                      ],
                      TextField(
                        controller: phone,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        decoration: deco('10-digit Mobile Number (+91)', Icons.sms_outlined),
                      ),
                      const SizedBox(height: 10),
                      if (!otpSent)
                        GoldButton(
                          loading ? 'Sending SMS OTP...' : 'Send SMS OTP',
                          icon: Icons.sms_outlined,
                          onTap: loading ? null : _sendSmsOtp,
                        )
                      else ...[
                        TextField(
                          controller: otpCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          decoration: deco('Enter 6-digit SMS OTP', Icons.pin_outlined),
                        ),
                        const SizedBox(height: 10),
                        GoldButton(
                          loading ? 'Verifying...' : 'Verify SMS OTP & Sign in',
                          icon: Icons.verified_user_outlined,
                          onTap: loading ? null : _verifyAndSignInWithSmsOtp,
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: (loading || _otpCooldown > 0) ? null : _sendSmsOtp,
                            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 28)),
                            child: Text(
                              _otpCooldown > 0 ? 'Resend in ${_otpCooldown}s' : 'Resend SMS OTP',
                              style: TextStyle(color: _otpCooldown > 0 ? muted : gold, fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ] else ...[
                      TextField(controller: email, decoration: deco('Email', Icons.mail_outline), keyboardType: TextInputType.emailAddress),
                      const SizedBox(height: 10),
                      if (authMode == _AuthMode.emailOtp) ...[
                        if (!otpSent)
                          GoldButton(
                            loading ? 'Sending OTP...' : 'Send Google OTP',
                            icon: Icons.mark_email_read_outlined,
                            onTap: loading ? null : _sendGoogleOtp,
                          )
                        else ...[
                          TextField(
                            controller: otpCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            decoration: deco('Enter 6-digit OTP', Icons.pin_outlined),
                          ),
                          const SizedBox(height: 10),
                          GoldButton(
                            loading ? 'Verifying...' : 'Verify OTP & Sign in',
                            icon: Icons.verified_user_outlined,
                            onTap: loading ? null : _verifyAndSignInWithOtp,
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: (loading || _otpCooldown > 0) ? null : _sendGoogleOtp,
                              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 28)),
                              child: Text(
                                _otpCooldown > 0 ? 'Resend in ${_otpCooldown}s' : 'Resend OTP',
                                style: TextStyle(color: _otpCooldown > 0 ? muted : gold, fontSize: 12),
                              ),
                            ),
                          ),
                        ],
                      ] else ...[
                      TextField(
                        controller: pass,
                        obscureText: obscurePass,
                        decoration: deco(
                          'Password',
                          Icons.lock_outline,
                          suffix: IconButton(
                            icon: Icon(obscurePass ? Icons.visibility_off : Icons.visibility, color: muted, size: 18),
                            onPressed: () => setState(() => obscurePass = !obscurePass),
                          ),
                        ),
                      ),
                      if (!signup)
                        Padding(
                          padding: const EdgeInsets.only(top: 5, bottom: 7),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                              onTap: () async {
                                final mail = email.text.trim().toLowerCase();
                                if (mail.isEmpty || !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(mail)) {
                                  danToast(context, 'Enter your email above to receive a password reset link.', isSuccess: false);
                                  return;
                                }
                                final res = await FirebaseService.sendPasswordReset(mail);
                                if (!context.mounted) return;
                                if (res['success'] == true) {
                                  danToast(context, 'Password reset email sent to $mail.');
                                } else {
                                  danToast(context, res['error']?.toString() ?? 'Could not send reset email.', isSuccess: false);
                                }
                              },
                              child: const Text('Forgot password?', style: TextStyle(color: gold, fontSize: 11.5, fontWeight: FontWeight.w600)),
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: 14),
                      Row(children: [
                        Expanded(
                          flex: 3,
                          child: GoldButton(
                            loading ? 'Please wait...' : (signup ? 'Create account' : 'Sign in'),
                            onTap: loading ? null : _submitPasswordAuth,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 52,
                            child: OutlinedButton.icon(
                              onPressed: loading ? null : _signInWithGoogle,
                              icon: const Icon(Icons.g_mobiledata, color: gold, size: 22),
                              label: const Text('Google', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: line),
                                backgroundColor: card,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                              ),
                            ),
                          ),
                        ),
                      ]),
                      ],
                    ],
                    const SizedBox(height: 2),
                    Center(
                      child: TextButton(
                        onPressed: () => setState(() {
                          signup = !signup;
                          otpSent = false;
                        }),
                        style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 2), minimumSize: const Size(0, 28), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                        child: Text(signup ? 'Already a member? Sign in' : 'New here? Create an account', style: const TextStyle(color: gold, fontSize: 13)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: GestureDetector(
                        onTap: () => showLegalComplianceSheet(context),
                        child: const Text(
                          'Privacy Policy · Terms & SEBI Disclaimer',
                          style: TextStyle(color: muted, fontSize: 11, decoration: TextDecoration.underline, decorationColor: muted),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _compactRoleCard(Role r, String title, IconData icon) {
    final on = r == role;
    return GestureDetector(
      onTap: () => setState(() => role = r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: on ? gold.withValues(alpha: .12) : card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: on ? gold : line, width: on ? 1.5 : 1),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: on ? gold : muted, size: 18),
          const SizedBox(width: 8),
          Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: on ? Colors.white : muted)),
          if (on) ...[const SizedBox(width: 6), const Icon(Icons.check_circle, color: gold, size: 15)],
        ]),
      ),
    );
  }

  Widget _modeTab(String label, bool active, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? gold : card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: active ? gold : line),
          ),
          child: Text(label, style: TextStyle(color: active ? ink : Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      );
}
