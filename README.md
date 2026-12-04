# Delhi Angel Network (DAN) Flutter App

Official cross-platform Flutter application for **Delhi Angel Network** (Investors, Founders & Operators), powered by **Firebase** (Auth + Cloud Firestore), **Google Apps Script** (Forms, Google Drive file uploads & Gmail OTP), **Razorpay**, and **Calendly**.

## Features
- **Firebase Auth & Cloud Firestore**: Real-time sync for user profiles (`users/`), investor accreditation (`investors/`), live syndicate deals & SPV commitments (`startups/`), community posts (`posts/`), and network directory (`members/`).
- **Investor Onboarding Gate**: Mandatory accreditation form before accessing live syndicate deal rooms.
- **Founder Fundraising & Operator Desk**: Full funding application with Pitch Deck & Financial Model uploads, plus Operator vetting queue and live deal creation.
- **Payments & Scheduling**: Razorpay Checkout for Memberships, Mentorship & 1-on-1 Meetings, with strict post-payment Calendly gating.

## CI/CD (GitHub Actions)
Every push to `main` runs `.github/workflows/flutter-build.yml`:
1. `flutter analyze`
2. `flutter test`
3. `flutter build apk --release` (artifact: `dan-app-release-apk`)
4. `flutter build web --release` (artifact: `dan-app-web-build`)
