# Manglish Translate — iPhone ESign build kit

This kit contains an XcodeGen project and a GitHub Actions workflow that builds an **unsigned** iOS IPA on a hosted macOS runner. It does not contain an IPA already signed for your device.

## Important: signing and installation

- ESign can sign an IPA only if its inbuilt certificate is valid for app signing and the resulting app's bundle IDs and entitlements are compatible.
- The app and keyboard extension both need signing. A certificate/profile that signs only the main app may not be enough.
- This project uses the App Group `group.com.example.manglishtranslate` to share the backend URL between the host app and keyboard. Your signing setup must support this App Group. If it does not, the app/keyboard may fail to install or share settings.
- Do not share your certificate, private key, `.p12` file, or password with strangers or upload them to a public repository.
- The GitHub workflow creates an unsigned IPA. ESign signing is a separate step and is not guaranteed to work with every certificate.
- This is a development starter. Test on a spare device first. No guarantee is made that Instagram will accept third-party keyboards in every field.

## Build the unsigned IPA using only your iPhone

1. Create a private GitHub repository in Safari or the GitHub app.
2. Upload the contents of this folder to the repository (keep the `.github/workflows` folder).
3. Open the repository → Actions → `Build unsigned iOS IPA` → Run workflow.
4. When the workflow finishes, open the run and download the `ManglishTranslate-unsigned-IPA` artifact.
5. Extract the ZIP artifact to obtain `ManglishTranslate-unsigned.ipa`.
6. In ESign, import the IPA and attempt signing with your inbuilt certificate. If ESign reports a provisioning-profile, bundle-ID, or entitlement error, stop; do not try random certificates or profiles.

GitHub Actions hosted macOS usage may have account limits. Keep the repository private because it contains your app source.

## Configure the translation service

The keyboard sends POST requests to `<base-url>/translate`. Deploy the included Backend over HTTPS and configure the URL in the host app. The backend needs an OpenAI API key stored as a server-side secret. Never place the API key in the iOS app or GitHub source.

## App Group requirement

The app and keyboard use `group.com.example.manglishtranslate`. To use a different group, change it in:
- `HostApp/HostApp.entitlements`
- `KeyboardExtension/KeyboardExtension.entitlements`
- `HostApp/ManglishTranslateApp.swift`
- `KeyboardExtension/KeyboardViewController.swift`

The App Group must also be permitted by the signing provisioning profile.

## Known behaviour / limitations

- Automatic translation is triggered when a sentence-ending `.`, `?`, or `!` is typed; there is also a Translate key.
- The extension tracks only text typed through its own buffer. It cannot safely replace arbitrary pre-existing text in Instagram.
- Translation needs network access and keyboard Full Access. Without Full Access, online translation will not work.
- The source currently uses a minimal keyboard layout. It is a starter, not a production keyboard; cursor handling, delete behaviour, accessibility, rate limiting, and error recovery need more testing.
- The output may need review because Manglish spellings vary.
