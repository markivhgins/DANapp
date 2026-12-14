import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class BackendService {
  static const String webAppUrl =
      'https://script.google.com/macros/s/AKfycbxGgY_E6qcZVp6fFO2-FTc_FVOUajdAaXcFU0n7YvXVOIApTO_sOMiLN_bmsNV3X4TU/exec';

  static const String calendlyMeetingUrl =
      'https://calendly.com/delhiangelnetwork/meeting-with-mr-raushan-kumar-by-delhi-angel-network?hide_event_type_details=1&hide_gdpr_banner=1';

  static const String officialEmail = 'contact@delhiangelnetwork.in';
  static const String officialPhone = '+919220820207';
  static const String officialWebsite = 'https://delhiangelnetwork.in';
  static const String razorpayKeyId = 'rzp_live_TLIG8z146259uX';

  /// Generic POST dispatcher to Google Apps Script Web App
  static Future<Map<String, dynamic>> _sendRequest(
      Map<String, dynamic> payload) async {
    try {
      final uri = Uri.parse(webAppUrl);
      final body = jsonEncode(payload);

      var response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'text/plain;charset=utf-8',
            },
            body: body,
          )
          .timeout(const Duration(seconds: 20));

      // Google Apps Script returns 302 redirecting to script.googleusercontent.com
      if ((response.statusCode == 301 || response.statusCode == 302 || response.statusCode == 303) &&
          response.headers['location'] != null) {
        final redirectUri = Uri.parse(response.headers['location']!);
        response = await http.get(redirectUri).timeout(const Duration(seconds: 20));
      }

      if (response.statusCode >= 200 && response.statusCode < 400) {
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic>) {
            if (decoded['success'] == false) {
              return {
                'success': false,
                'error': decoded['error'] ?? 'Server error from DAN backend',
                ...decoded,
              };
            }
            return {'success': true, ...decoded};
          }
          return {'success': true, 'response': response.body};
        } catch (_) {
          return {'success': true, 'raw': response.body};
        }
      } else {
        return {
          'success': false,
          'error': 'Server returned HTTP ${response.statusCode}',
        };
      }
    } catch (e) {
      debugPrint('BackendService Error: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  /// 1. Founder Application ("action": "founder")
  static Future<Map<String, dynamic>> submitFounderApplication({
    required String fullName,
    required String email,
    required String phone,
    required String companyName,
    String companyRegisteredName = '',
    String establishmentYear = '2024',
    required String businessSector,
    required String companyStage,
    required String askAmount,
    String businessModel = 'B2B/B2C',
    String companyRevenue = '₹0 - ₹10L ARR',
    String companyWebsite = '',
    String founderLinkedin = '',
    String country = 'India',
    String state = 'Delhi NCR',
    String city = 'New Delhi',
    String pitchDeckUrl = '',
    String message = '',
    String companyDescription = '',
    String comments = '',
    String socialLinks = '',
    String partnerCode = '',
    Map<String, dynamic>? pitchDeckFile,
    Map<String, dynamic>? financialModelFile,
  }) async {
    final desc = companyDescription.isNotEmpty
        ? companyDescription
        : (message.isNotEmpty ? message : 'Seed fundraising via DAN Syndicate');
    final payload = <String, dynamic>{
      'action': 'founder',
      'fullName': fullName,
      'emailId': email,
      'contactNo': phone,
      'founderLinkedin': founderLinkedin,
      'companyBrandName': companyName,
      'companyRegisteredName': companyRegisteredName.isEmpty ? companyName : companyRegisteredName,
      'establishmentYear': establishmentYear,
      'websiteName': companyWebsite,
      'country': country,
      'state': state,
      'city': city,
      'fundingRequirement': askAmount,
      'companyRevenue': companyRevenue,
      'companyDescription': desc,
      'businessSector': businessSector,
      'companyStage': companyStage,
      'businessModel': businessModel,
      'socialLinks': socialLinks,
      'comments': comments.isNotEmpty ? comments : message,
      'partnerCode': partnerCode.isEmpty ? 'N/A' : partnerCode,
      // Legacy fallback keys
      'companyName': companyName,
      'investmentRange': askAmount,
      'companyWebsite': companyWebsite,
      'message': message,
    };
    if (pitchDeckFile != null) {
      payload['pitchDeck'] = pitchDeckFile;
    } else if (pitchDeckUrl.isNotEmpty) {
      payload['pitchDeckUrl'] = pitchDeckUrl;
    }
    if (financialModelFile != null) {
      payload['financialModel'] = financialModelFile;
    }
    return _sendRequest(payload);
  }

  /// 2. Investor Registration ("action": "investor")
  static Future<Map<String, dynamic>> submitInvestorRegistration({
    required String fullName,
    required String email,
    required String phone,
    String linkedin = '',
    String country = 'India',
    String state = 'Delhi NCR',
    String accredited = 'Yes',
    String experience = '3-5 years',
    String investmentRange = '₹10L - ₹25L',
    List<String> sectors = const ['Fintech', 'AI / Deeptech', 'CleanTech'],
    String priorInvestments = '1-3 deals',
    String message = '',
    String partnerCode = '',
    Map<String, dynamic>? investorProfileFile,
    Map<String, dynamic>? companyProfileFile,
    Map<String, dynamic>? additionalDocFile,
  }) async {
    final payload = <String, dynamic>{
      'action': 'investor',
      'fullName': fullName,
      'emailId': email,
      'contactNo': phone,
      'linkedinLink': linkedin,
      'country': country,
      'state': state,
      'accreditedInvestor': accredited,
      'investingExperience': experience,
      'investmentRange': investmentRange,
      'sectors': sectors,
      'priorInvestments': priorInvestments,
      'message': message,
      'partnerCode': partnerCode.isEmpty ? 'N/A' : partnerCode,
    };
    if (investorProfileFile != null) payload['investorProfile'] = investorProfileFile;
    if (companyProfileFile != null) payload['companyProfile'] = companyProfileFile;
    if (additionalDocFile != null) payload['additionalDoc'] = additionalDocFile;
    return _sendRequest(payload);
  }

  /// 3. Contact Inquiry (General Contact Form)
  static Future<Map<String, dynamic>> submitContactInquiry({
    required String name,
    required String email,
    required String phone,
    required String subject,
    required String message,
  }) async {
    final payload = {
      'action': 'contact',
      'name': name,
      'email': email,
      'contact': phone,
      'subject': subject,
      'message': message,
    };
    return _sendRequest(payload);
  }

  /// 4. Channel Partner Application ("action": "partner")
  static Future<Map<String, dynamic>> submitPartnerApplication({
    required String fullName,
    required String email,
    required String phone,
    String panNumber = '',
    String aadhaarNumber = '',
    String city = 'Delhi NCR',
    String profession = 'Investment Advisor',
    String businessType = 'Individual Syndicate Lead',
    String experience = '5',
    String expectedLeads = '5-10',
    String referralFocus = 'Both Founders & Investors',
    String customCode = '',
    String message = '',
  }) async {
    final payload = {
      'action': 'partner',
      'fullName': fullName,
      'emailId': email,
      'contactNo': phone,
      'panNumber': panNumber,
      'aadhaarNumber': aadhaarNumber,
      'city': city,
      'profession': profession,
      'businessType': businessType,
      'experience': experience,
      'expectedLeads': expectedLeads,
      'referralFocus': referralFocus,
      'customCode': customCode,
      'message': message,
    };
    return _sendRequest(payload);
  }

  /// 5. Career Application ("action": "career")
  static Future<Map<String, dynamic>> submitCareerApplication({
    required String fullName,
    required String email,
    required String phone,
    required String position,
    String experience = '2-5 years',
    String linkedinLink = '',
    String city = 'New Delhi',
    String country = 'India',
    String whyWorking = 'Passionate about Indian angel syndication and startup growth',
    String excitementStartups = 'High-growth early-stage ventures across India',
    String portfolioUrl = '',
    String coverLetter = '',
  }) async {
    final payload = {
      'action': 'career',
      'fullName': fullName,
      'emailId': email,
      'contactNo': phone,
      'positionApplied': position,
      'experience': experience,
      'linkedinLink': linkedinLink.isNotEmpty ? linkedinLink : portfolioUrl,
      'city': city,
      'country': country,
      'whyWorking': whyWorking,
      'excitementStartups': excitementStartups,
      'otherLinks': portfolioUrl,
      // Legacy fallback keys
      'position': position,
      'portfolioUrl': portfolioUrl,
      'coverLetter': coverLetter,
    };
    return _sendRequest(payload);
  }

  /// 6. Mentorship Program Application ("action": "mentorship_apply")
  static Future<Map<String, dynamic>> submitMentorshipApplication({
    required String fullName,
    required String email,
    required String phone,
    String mentorshipProgram = 'Build Your Startup (1-to-1 Session on Upcoming Saturday)',
    String languagePreference = 'English & Hindi',
    required String companyName,
    required String businessSector,
    required String businessModel,
    required String revenueModel,
    String companyWebsite = '',
    String whyStart = '',
    String expectations = '',
    String linkedin = '',
  }) async {
    final normalizedProgram = switch (mentorshipProgram) {
      'Startup Webinar' => 'Startup Webinar (1-to-Many Webinar)',
      '1-on-1 Mentorship' => 'Build Your Startup (1-to-1 Session on Upcoming Saturday)',
      '4-Week Cohort' => 'Build Your Startup (4-Session Program on Next 4 Saturdays)',
      _ => mentorshipProgram.contains('Webinar')
          ? 'Startup Webinar (1-to-Many Webinar)'
          : (mentorshipProgram.contains('4-') || mentorshipProgram.contains('Cohort')
              ? 'Build Your Startup (4-Session Program on Next 4 Saturdays)'
              : 'Build Your Startup (1-to-1 Session on Upcoming Saturday)'),
    };

    final payload = {
      'action': 'mentorship_apply',
      'fullName': fullName,
      'emailId': email,
      'contactNo': phone,
      'mentorshipProgram': normalizedProgram,
      'languagePreference': languagePreference,
      'companyName': companyName,
      'businessSector': businessSector,
      'businessModel': businessModel,
      'revenueModel': revenueModel,
      'companyWebsite': companyWebsite,
      'whyStart': whyStart,
      'expectations': expectations,
      'linkedinLink': linkedin,
    };
    return _sendRequest(payload);
  }

  /// 7. Membership Application ("action": "membership_apply")
  static Future<Map<String, dynamic>> submitMembershipApplication({
    String? tier,
    String? membershipPlan,
    required String fullName,
    required String email,
    required String phone,
    String company = '',
    String designation = '',
    String experience = '3-5 years',
    String city = 'New Delhi',
    String state = 'Delhi NCR',
    String country = 'India',
    String interests = 'Fintech, AI / Deeptech, CleanTech',
    String shortIntro = 'Accredited Angel Investor',
    String whyJoin = 'Co-investing via DAN SEBI Cat-I SPVs',
    String referralCode = '',
    String notes = '',
  }) async {
    final planInput = membershipPlan ?? tier ?? 'Silver Investor';
    final normalizedPlan = switch (planInput) {
      'Silver' => 'Silver Investor',
      'Gold' => 'Gold Investor',
      'Platinum' => 'Platinum Investor',
      'Elite' => 'Elite Investor Club',
      _ => planInput.contains('Gold')
          ? 'Gold Investor'
          : (planInput.contains('Platinum')
              ? 'Platinum Investor'
              : (planInput.contains('Elite') ? 'Elite Investor Club' : 'Silver Investor')),
    };

    final payload = {
      'action': 'membership_apply',
      'membershipPlan': normalizedPlan,
      'fullName': fullName,
      'emailId': email,
      'contactNo': phone,
      'company': company.isEmpty ? 'Independent Investor' : company,
      'designation': designation.isEmpty ? 'Investor' : designation,
      'experience': experience,
      'city': city,
      'state': state,
      'country': country,
      'interests': interests,
      'shortIntro': shortIntro.isEmpty ? 'Accredited Investor' : shortIntro,
      'whyJoin': whyJoin,
      'referralCode': referralCode.trim().toUpperCase(),
      'notes': notes,
      // Legacy fallback key
      'tier': normalizedPlan,
    };
    return _sendRequest(payload);
  }

  /// 8. Verify Membership Razorpay Payment ("action": "membership_verify_payment")
  static Future<Map<String, dynamic>> verifyMembershipPayment({
    required String paymentId,
    required String orderId,
    required String signature,
  }) async {
    return _sendRequest({
      'action': 'membership_verify_payment',
      'razorpay_payment_id': paymentId,
      'razorpay_order_id': orderId,
      'razorpay_signature': signature,
    });
  }

  /// 9. Verify Mentorship Razorpay Payment ("action": "mentorship_verify_payment")
  static Future<Map<String, dynamic>> verifyMentorshipPayment({
    required String paymentId,
    required String orderId,
    required String signature,
  }) async {
    return _sendRequest({
      'action': 'mentorship_verify_payment',
      'razorpay_payment_id': paymentId,
      'razorpay_order_id': orderId,
      'razorpay_signature': signature,
    });
  }

  /// 10. Google Apps Script Email OTP Service ("action": "send_otp" / "verify_otp")
  static Future<Map<String, dynamic>> sendOtp({
    required String email,
    String fullName = 'Member',
  }) async {
    return _sendRequest({
      'action': 'send_otp',
      'emailId': email.trim().toLowerCase(),
      'fullName': fullName.trim(),
    });
  }

  static Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    return _sendRequest({
      'action': 'verify_otp',
      'emailId': email.trim().toLowerCase(),
      'otp': otp.trim(),
    });
  }

  /// 10b. Fast2SMS Mobile OTP Service ("action": "send_sms_otp" / "verify_sms_otp")
  static Future<Map<String, dynamic>> sendSmsOtp({
    required String phone,
  }) async {
    return _sendRequest({
      'action': 'send_sms_otp',
      'phone': phone.trim(),
    });
  }

  static Future<Map<String, dynamic>> verifySmsOtp({
    required String phone,
    required String otp,
  }) async {
    return _sendRequest({
      'action': 'verify_sms_otp',
      'phone': phone.trim(),
      'otp': otp.trim(),
    });
  }

  /// 11. App Authentication ("action": "signup" / "login")
  static Future<Map<String, dynamic>> signupUser({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    return _sendRequest({
      'action': 'signup',
      'fullName': fullName.trim(),
      'emailId': email.trim().toLowerCase(),
      'contactNo': phone.trim(),
      'password': password,
      'role': role.trim().toLowerCase(),
    });
  }

  static Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    return _sendRequest({
      'action': 'login',
      'emailId': email.trim().toLowerCase(),
      'password': password,
    });
  }

  /// 12. 1-on-1 Meeting Order & Verification ("action": "meeting_create_order" / "meeting_verify_payment")
  static Future<Map<String, dynamic>> meetingCreateOrder({
    required String meetingType, // 'online' | 'inperson'
  }) async {
    return _sendRequest({
      'action': 'meeting_create_order',
      'meetingType': meetingType,
    });
  }

  static Future<Map<String, dynamic>> meetingVerifyPayment({
    required String paymentId,
    required String orderId,
    required String signature,
    required String meetingType,
  }) async {
    return _sendRequest({
      'action': 'meeting_verify_payment',
      'razorpay_payment_id': paymentId,
      'razorpay_order_id': orderId,
      'razorpay_signature': signature,
      'meetingType': meetingType,
    });
  }

  /// Launch Calendly Meeting Scheduler directly
  static Future<bool> launchCalendly({String? customUrl}) async {
    final target = Uri.parse(customUrl ?? calendlyMeetingUrl);
    try {
      return await launchUrl(
        target,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      debugPrint('Could not launch Calendly: $e');
      return false;
    }
  }

  /// Open external URL safely with scheme formatting
  static Future<bool> openUrl(String url) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return false;
    final formatted = trimmed.startsWith(RegExp(r'https?://', caseSensitive: false))
        ? trimmed
        : 'https://$trimmed';
    final uri = Uri.tryParse(formatted);
    if (uri == null || !uri.hasScheme) return false;
    try {
      return await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      debugPrint('Could not launch URL: $e');
      return false;
    }
  }

  /// Open Phone Dialer
  static Future<bool> launchPhone(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '');
    final uri = Uri(scheme: 'tel', path: cleanPhone);
    try {
      return await launchUrl(uri);
    } catch (e) {
      debugPrint('Could not launch phone: $e');
      return false;
    }
  }

  /// Open Mail Client
  static Future<bool> launchEmail(String email, {String subject = ''}) async {
    final uri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: subject.isNotEmpty ? {'subject': subject} : null,
    );
    try {
      return await launchUrl(uri);
    } catch (e) {
      debugPrint('Could not launch email: $e');
      return false;
    }
  }
}
