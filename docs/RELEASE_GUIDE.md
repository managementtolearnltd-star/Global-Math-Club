# Building and releasing Global Math Club without a Mac

Everything runs on GitHub's Mac computers in the cloud. You only need a web browser.

## 1. Every change is built and tested automatically

The **iOS build and test** workflow (`.github/workflows/ios-build.yml`) runs on every push and pull request. It:

1. Turns `App/project.yml` into an Xcode project with [XcodeGen](https://github.com/yonaskolb/XcodeGen).
2. Runs the unit tests on an iPhone simulator.
3. Builds the app for a real iPhone (without signing).
4. Opens the main screens in English, Portuguese (Brazil and Portugal), Spanish (Mexico and Spain) and French (France and Canada) and saves screenshots.

To see the screenshots, open the run under the repository's **Actions** tab and download the **screenshots** file at the bottom of the page.

> GitHub counts Mac minutes at 10 times the normal rate for private repositories. One build takes roughly 10 to 15 minutes. Check your remaining minutes under GitHub **Settings > Billing and plans**.

## 2. Sending the app to TestFlight and the App Store

Apple only accepts apps signed with your Apple Developer account. The **Upload to TestFlight** workflow (`.github/workflows/testflight.yml`) does the signing in the cloud with an App Store Connect API key, so you never need certificates on your own computer.

### One-time setup

1. **Apple Developer Program**: you need an active membership ($99 per year).
2. **Bundle ID**: the app uses `com.wdr.globalmathclub`. If you want a different one, change `PRODUCT_BUNDLE_IDENTIFIER` in `App/project.yml` and `BUNDLE_ID` in `scripts/simulator-screenshots.sh`.
3. **Create the app in App Store Connect** (My Apps > +, New App) with that bundle ID. If the bundle ID isn't listed, register it first at developer.apple.com > Certificates, Identifiers & Profiles > Identifiers, with the In-App Purchase capability.
4. **Create an API key**: App Store Connect > Users and Access > Integrations > App Store Connect API > Team Keys > +. Give it the **Admin** role (needed so it can create signing certificates). Download the `.p8` file. Apple only lets you download it once.
5. **Find your Team ID**: developer.apple.com > Account > Membership details.
6. **Add four repository secrets** on GitHub: repository **Settings > Secrets and variables > Actions > New repository secret**:

   | Secret name | What to paste |
   | --- | --- |
   | `APPLE_TEAM_ID` | Your 10-character Team ID |
   | `ASC_KEY_ID` | The API key's Key ID |
   | `ASC_ISSUER_ID` | The Issuer ID shown above the keys list |
   | `ASC_KEY_P8` | Open the `.p8` file in a text editor and paste all of it, including the BEGIN and END lines |

### Each release

1. Go to the **Actions** tab, pick **Upload to TestFlight**, and press **Run workflow**.
2. About 20 minutes later the build appears in App Store Connect under TestFlight. The build number is the workflow run number, so it always goes up.
3. Test it on your iPhone with the TestFlight app, then submit it for review from App Store Connect using the texts in `01_Metadata_and_ASO/` and `05_App_Review_and_Submission/`.

### Alternative: Xcode Cloud

Apple's own Xcode Cloud (25 free hours a month with the Developer Program) can also build and upload. It needs an Xcode project committed to the repository and is set up once from Xcode on a Mac, so the GitHub workflow above is the simpler route without one.

## 3. In-app purchases

The app asks the App Store for these product IDs, from `04_InApp_Purchases_and_Pricing/IAP_and_Licensing_Setup.json`:

- `com.globalmathclub.pro.monthly` and `com.globalmathclub.pro.annual` (subscription group "Global Math Club Pro")
- `com.globalmathclub.olympiad.pass`
- `com.globalmathclub.summer.bootcamp`

Create them in App Store Connect with exactly these IDs. Until they exist, the Pro screen says purchases aren't available. A Pro subscription removes the limit of 20 free practice puzzles a day. The weekly relays stay free.

## 4. Before you submit for review

The review notes in `05_App_Review_and_Submission/` describe things this first version doesn't have yet. Update them before you submit:

- **Demo teacher and parent accounts**: this version has no sign-in. Everything stays on the device. Remove the demo account lines or add an account server first.
- **Sign in with Apple**: only needed once there are accounts.
- **Parental gate**: the gate asks a multiplication question. There is no birth-year option, so remove "or enter birth year 1985".
- **Class code `GMC2026`**: any 4 to 8 letter or number code works for joining, including `GMC2026`.
- **Privacy labels**: this version collects no data, so answer "Data Not Collected" in App Privacy. Progress is stored only on the device, and `PrivacyInfo.xcprivacy` lists no collected data types.
- **Support and privacy pages**: the "Publish support and privacy pages" workflow uploads the three files in `website/globalmathclub/` to `www.wdr-uk.com/globalmathclub/` whenever they change. The app links to `support.html` and `privacy.html` there.
