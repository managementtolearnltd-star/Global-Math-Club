# Apple Kids Category, Privacy & Age Rating Compliance Guide (2026)

## 1. Kids Category (Guideline 1.3) — Critical Rules for Ages 8–11
Because Global Math Club targets Grades 3–6 (ages 8–11), listing in the **Kids Category** (or serving minors) enforces strict Apple rules:
- **No Third-Party Advertising or Behavioral Tracking:** `NSPrivacyTracking` MUST be `false`. Do not include third-party ad SDKs or cross-app analytics SDKs.
- **Parental Gate Required:** Any outbound links (Privacy Policy, Support URL, Teacher/School web portal) or In-App Purchase prompts MUST sit behind a **Parental Gate** (e.g., an adult-level multiplication problem or birth-year verification prompt).
- **Student Account Creation:** Students join clubs via a **6-character Teacher Class Code + Nickname** (no student email required). Only Teachers and Parents create email-authenticated accounts.
- **In-App Account Deletion (Guideline 5.1.1(v)):** Include a clearly accessible `Delete Account & Data` button inside Parent/Teacher Settings.

## 2. App Store Connect Age Rating Questionnaire Answers
- **Cartoon or Fantasy Violence:** None
- **Realistic Violence:** None
- **Sexual Content or Nudity:** None
- **Profanity or Crude Humor:** None
- **Alcohol, Tobacco, or Drug Use:** None
- **Simulated Gambling:** None
- **Unrestricted Web Access:** No (All web links gated)
- **User-Generated Content / Chat:** No open text chat (Students communicate via preset math stickers/emotes only, avoiding CSAE/moderation rejection risks).
- **Resulting Rating:** **4+ (Made for Kids: Ages 6–8 / 9–11)**

## 3. App Privacy Nutrition Label Mapping
- **Contact Info (Email Address):** Collected from Parents/Teachers only -> Linked to User -> Purpose: App Functionality (Account login & weekly progress reports).
- **Usage Data (Product Interaction):** Collected -> Linked to User -> Purpose: App Functionality & First-Party Analytics (Tracking mastery progress).
- **Data Used to Track You:** None.
