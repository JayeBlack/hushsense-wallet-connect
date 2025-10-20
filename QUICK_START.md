# Quick Start Guide - Hedera WalletConnect Plugin

## 🎯 What You Have

A complete, production-ready Flutter plugin that connects Hushsense to Hedera wallets (HashPack, Blade, Kabila) using WalletConnect.

## 📋 Before You Start

You need:
1. ✅ WalletConnect Project ID from https://cloud.walletconnect.com/
2. ✅ Flutter installed (3.0+)
3. ✅ Android Studio or VS Code
4. ✅ An Android device or emulator for testing

## 🚀 Your Setup (5 Minutes)

### Step 1: Extract the Plugin
```bash
# Extract the ZIP file to your workspace
unzip hedera_wallet_connect.zip
cd hedera_wallet_connect
```

### Step 2: Configure Environment
```bash
# Copy the example environment file
cp .env.example .env

# Edit .env and paste your WalletConnect Project ID
nano .env  # or use any text editor
```

Your `.env` should look like:
```env
WALLETCONNECT_PROJECT_ID=abc123yourrealprojectid456
HEDERA_NETWORK=mainnet
DAPP_NAME=Hushsense
DAPP_DESCRIPTION=A decentralized, community-driven platform for noise mapping
DAPP_URL=https://hushsense.com
DAPP_ICON_URL=https://hushsense.com/icon.png
```

### Step 3: Install Dependencies
```bash
# Install Flutter dependencies
flutter pub get

# Verify everything is good
flutter analyze
```

If you see "No issues found!", you're all set! ✅

## 📱 Give to Mobile Developer

### What to Share

Send your mobile developer:
1. **The entire `hedera_wallet_connect` folder**
2. **Tell them to read**: `INTEGRATION_GUIDE.md`
3. **Important**: They need to create their own `.env` file (don't share yours)

### Quick Integration for Mobile Dev

They only need to do 3 things:

**1. Add to pubspec.yaml:**
```yaml
dependencies:
  hedera_wallet_connect:
    path: ../hedera_wallet_connect
```

**2. Initialize in main.dart:**
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HederaWalletConnect.initialize();
  runApp(MyApp());
}
```

**3. Connect wallet:**
```dart
// On button click
await HederaWalletConnect.connect();
```

That's it! 🎉

## 🧪 Testing (Recommended)

### Test with HashPack on Android

1. Install HashPack wallet on Android device:
   - Go to Play Store
   - Search "HashPack"
   - Install it

2. Create a test app:
```dart
// Create a simple test app
import 'package:flutter/material.dart';
import 'package:hedera_wallet_connect/hedera_wallet_connect.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HederaWalletConnect.initialize();
  runApp(MaterialApp(home: TestScreen()));
}

class TestScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Test WalletConnect')),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            try {
              final account = await HederaWalletConnect.connect();
              print('✅ Connected: ${account.accountId}');
            } catch (e) {
              print('❌ Error: $e');
            }
          },
          child: Text('Connect Wallet'),
        ),
      ),
    );
  }
}
```

3. Run on device:
```bash
flutter run
```

4. Tap "Connect Wallet" button
5. HashPack should open
6. Approve connection
7. You should see the account ID printed!

## 📚 Documentation Reference

| Document | Purpose | Audience |
|----------|---------|----------|
| README.md | Complete API documentation | Both |
| INTEGRATION_GUIDE.md | Step-by-step integration | Mobile Dev |
| PROJECT_SUMMARY.md | Overview and setup | You |
| QUICK_START.md | This file | You |
| CHANGELOG.md | Version history | Both |

## 🔑 Get WalletConnect Project ID

If you haven't got your Project ID yet:

1. Go to https://cloud.walletconnect.com/
2. Click "Sign Up" (free account)
3. Verify your email
4. Click "Create New Project"
5. Enter project name: "Hushsense"
6. Copy the Project ID (long string like: 7a1b2c3d4e5f6...)
7. Paste in your `.env` file

## ⚠️ Important Security Notes

1. **Never commit `.env` to git** - It's already in `.gitignore`
2. **Each developer needs their own `.env`** - Don't share it
3. **For production** - Use environment-specific configs

## 🐛 Troubleshooting

### "WalletConnect Project ID is required"
→ You forgot to add Project ID to `.env` or didn't run `flutter pub get`

### "Flutter not found"
→ Install Flutter from https://flutter.dev or add to PATH

### "Package not found"
→ Run `flutter pub get` in the plugin directory

### Wallet doesn't open
→ Make sure HashPack is installed on the test device

## ✅ Success Checklist

Before giving to mobile developer:

- [ ] Extracted plugin package
- [ ] Created `.env` with your Project ID
- [ ] Ran `flutter pub get` successfully
- [ ] Ran `flutter analyze` with no errors
- [ ] (Optional) Tested connection with HashPack
- [ ] Shared `INTEGRATION_GUIDE.md` with mobile dev
- [ ] Told mobile dev to create their own `.env`

## 🎉 You're Done!

The plugin is ready to use. Your mobile developer can now integrate Hedera wallet connections in minutes instead of weeks!

## 💬 Need Help?

- **Mobile Developer Questions**: Point them to `INTEGRATION_GUIDE.md`
- **API Questions**: Check `README.md`
- **Setup Issues**: Review this file
- **Code Questions**: Check the source files in `lib/src/`

## 📞 Support Workflow

```
Mobile Dev Question
    ↓
Check INTEGRATION_GUIDE.md
    ↓
Still stuck?
    ↓
Check README.md Examples