# Smart Link Setup Guide

This guide explains how to set up smart links that open the Travel Buddies app if installed, or redirect to Google Play Store/App Store if not installed.

## Overview

The app uses web-based smart links that:
1. **If app is installed**: Opens the app directly with the deep link
2. **If app is not installed**: Redirects to Google Play Store (Android) or App Store (iOS)

## Web Server Setup

You need to host the smart link redirect page on your domain (`travelbuddies.co.id`).

### 1. Deploy the Redirect Page

1. Copy `web/smart_link_redirect.html` to your web server
2. Configure your web server to serve this HTML file for all `/trip/*` paths
3. The page will automatically detect the platform and handle redirects

### 2. Update Store URLs

In `web/smart_link_redirect.html`, update these values:

```javascript
// Replace with your actual App Store ID
const appStoreUrl = 'https://apps.apple.com/app/id<YOUR_APP_STORE_ID>';
```

Also update in `lib/helpers/smart_link.dart`:

```dart
static const String appStoreUrl = "https://apps.apple.com/app/id<YOUR_APP_STORE_ID>";
```

## Android Setup

### App Links Configuration

The Android app is already configured in `AndroidManifest.xml` to handle:
- **App Links**: `https://travelbuddies.co.id/trip/*`
- **Intent URLs**: `intent://trip/*`

### Required: Digital Asset Links

For App Links to work, you need to host a Digital Asset Links file on your server:

1. Create a file at: `https://travelbuddies.co.id/.well-known/assetlinks.json`
2. Content should be:

```json
[{
  "relation": ["delegate_permission/common.handle_all_urls"],
  "target": {
    "namespace": "android_app",
    "package_name": "id.travelbuddies.app",
    "sha256_cert_fingerprints": [
      "YOUR_APP_SHA256_FINGERPRINT"
    ]
  }
}]
```

To get your SHA256 fingerprint:
```bash
keytool -list -v -keystore your-keystore.jks -alias your-alias
```

## iOS Setup

### Universal Links Configuration

1. **Add Associated Domains** in Xcode:
   - Open `ios/Runner.xcworkspace` in Xcode
   - Select the Runner target
   - Go to "Signing & Capabilities"
   - Add "Associated Domains" capability
   - Add: `applinks:travelbuddies.co.id`

2. **Create Apple App Site Association File**:

Create a file at: `https://travelbuddies.co.id/.well-known/apple-app-site-association`

```json
{
  "applinks": {
    "apps": [],
    "details": [
      {
        "appID": "TEAM_ID.id.travelbuddies.app",
        "paths": ["/trip/*"]
      }
    ]
  }
}
```

Replace `TEAM_ID` with your Apple Developer Team ID.

**Important**: The file must be:
- Served with `Content-Type: application/json`
- Accessible via HTTPS
- No file extension (no `.json`)
- Max 128KB

## Testing

### Test Android Intent URLs

```bash
adb shell am start -W -a android.intent.action.VIEW -d "intent://trip/123#Intent;scheme=https;package=id.travelbuddies.app;end"
```

### Test iOS Universal Links

1. Send the link via Messages or Notes
2. Long press the link
3. Should show "Open in Travel Buddies" option

### Test Web Redirect

1. Open `https://travelbuddies.co.id/trip/123` in a browser
2. On Android: Should try to open app, then redirect to Play Store if not installed
3. On iOS: Should try to open app, then redirect to App Store if not installed

## How It Works

1. User shares a trip link: `https://travelbuddies.co.id/trip/123`
2. When clicked:
   - **Android**: Uses intent URL to try opening app → Falls back to Play Store
   - **iOS**: Uses Universal Link to try opening app → Falls back to App Store
3. The web page (`smart_link_redirect.html`) handles the detection and redirect logic

## Troubleshooting

### Android App Links Not Working

- Verify `assetlinks.json` is accessible and correctly formatted
- Check that your app's SHA256 fingerprint matches
- Ensure the domain is verified in Google Search Console

### iOS Universal Links Not Working

- Verify `apple-app-site-association` file is accessible
- Check Associated Domains in Xcode
- Ensure the file is served with correct Content-Type
- Test with Apple's validator: https://search.developer.apple.com/appsearch-validation-tool/

## Notes

- The web redirect page uses a 2.5 second timeout before redirecting to stores
- Custom URL schemes can also be used as fallback (e.g., `travelbuddies://trip/123`)
- For production, consider using a URL shortener service for better analytics


