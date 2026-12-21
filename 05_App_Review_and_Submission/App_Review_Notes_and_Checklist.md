# App Store Connect — App Review Notes & 2026 Submission Checklist

## 1. Copy-Paste Notes for Apple App Reviewer
> **App Review Information (Paste into App Store Connect -> App Review Notes):**
>
> Thank you for reviewing Global Math Club!
>
> **1. Demo Accounts (No Sign-Up Required to Test):**
> - **Teacher / Club Leader Account:** `reviewer.teacher@globalmathclub.app` | Password: `Review2026!Math`
> - **Parent Account:** `reviewer.parent@globalmathclub.app` | Password: `Review2026!Parent`
> - **Student Quick-Join Code:** Tap "Join a Club" and enter Class Code `GMC2026` (no email required).
>
> **2. Parental Gate Instructions:**
> - Per Guideline 1.3 (Kids Category), accessing Parent Settings, external Privacy/Support URLs, or In-App Purchases triggers a Parental Gate. Simply solve the two-digit multiplication prompt (or enter birth year `1985`) to proceed.
>
> **3. B2B School & Teacher Club Access:**
> - Teachers can create one free club for up to 15 students directly in the app. Institutional school licenses are provisioned via Apple School Manager (VPP) or school-issued roster codes. No external payment links exist inside the app.

---

## 2. 2026 Technical & Policy Pre-Submission Checklist
- [ ] **Xcode & SDK Version:** Built with **Xcode 26+** and **iOS 26 / iPadOS 26 SDK** (Mandatory for all App Store submissions after April 28, 2026).
- [ ] **Bundle Identifier:** Registered in Apple Developer Portal (e.g., `com.globalmathclub.ios`) with In-App Purchase and Sign in with Apple capabilities enabled.
- [ ] **Sign in with Apple (Guideline 4.8):** Enabled for Parent/Teacher login screens alongside email login.
- [ ] **Privacy Manifest (`PrivacyInfo.xcprivacy`):** Included in the main app bundle (`03_Privacy_and_Compliance/PrivacyInfo.xcprivacy`).
- [ ] **Parental Gate Verified:** Tested on all external links, IAP paywalls, and account settings.
- [ ] **In-App Account Deletion:** Verified working in Parent/Teacher Profile -> Account Settings -> Delete Account.
- [ ] **Accessibility Check:** Tested with VoiceOver, Dynamic Type (larger text), and high-contrast legibility on visual bar models.
- [ ] **TestFlight Internal & External Beta:** Tested on physical iPhone and iPad devices running iOS 26 with zero crashes.
