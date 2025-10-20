# Integration Guide for Mobile Developers

This guide will help you integrate the Hedera WalletConnect plugin into the Hushsense mobile app.

## Prerequisites

- Flutter SDK 3.0.0 or higher
- Android SDK (API level 21+)
- WalletConnect Project ID from [WalletConnect Cloud](https://cloud.walletconnect.com/)

## Step-by-Step Integration

### 1. Add the Plugin

Add the plugin to your `pubspec.yaml`:

```yaml
dependencies:
  hedera_wallet_connect:
    path: ../hedera_wallet_connect  # If using local path during development
    # OR
    # git:
    #   url: https://github.com/hushsense/hedera_wallet_connect.git
    #   ref: main
```

Run:
```bash
flutter pub get
```

### 2. Setup Environment Variables

Copy the `.env.example` file from the plugin to your app root:

```bash
cp hedera_wallet_connect/.env.example .env
```

Edit `.env` with your WalletConnect Project ID:

```env
WALLETCONNECT_PROJECT_ID=paste_your_project_id_here
HEDERA_NETWORK=mainnet
DAPP_NAME=Hushsense
DAPP_DESCRIPTION=A decentralized, community-driven platform for noise mapping
DAPP_URL=https://hushsense.com
DAPP_ICON_URL=https://hushsense.com/icon.png
```

Add `.env` to your `pubspec.yaml` assets:

```yaml
flutter:
  assets:
    - .env
```

**IMPORTANT**: Add `.env` to `.gitignore` to keep your Project ID secret:

```bash
echo ".env" >> .gitignore
```

### 3. Initialize in main.dart

Update your `main.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:hedera_wallet_connect/hedera_wallet_connect.dart';

Future<void> main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize Hedera WalletConnect
    await HederaWalletConnect.initialize();
    print('✅ Hedera WalletConnect initialized successfully');
  } catch (e) {
    print('❌ Failed to initialize Hedera WalletConnect: $e');
  }
  
  runApp(const MyApp());
}
```

### 4. Create Wallet Connection Screen

Create a new file `lib/screens/wallet_connect_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:hedera_wallet_connect/hedera_wallet_connect.dart';

class WalletConnectScreen extends StatefulWidget {
  const WalletConnectScreen({Key? key}) : super(key: key);

  @override
  State<WalletConnectScreen> createState() => _WalletConnectScreenState();
}

class _WalletConnectScreenState extends State<WalletConnectScreen> {
  ConnectionState _connectionState = const ConnectionState.disconnected();
  bool _isConnecting = false;

  @override
  void initState() {
    super.initState();
    _listenToConnectionChanges();
    _checkExistingConnection();
  }

  void _listenToConnectionChanges() {
    HederaWalletConnect.connectionStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _connectionState = state;
          _isConnecting = state.isConnecting;
        });

        // Show success message when connected
        if (state.isConnected) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Connected to ${state.accountId}'),
              backgroundColor: Colors.green,
            ),
          );
        }

        // Show error message if connection fails
        if (state.hasError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Connection failed'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    });
  }

  void _checkExistingConnection() {
    final state = HederaWalletConnect.getConnectionState();
    setState(() {
      _connectionState = state;
    });
  }

  Future<void> _connectWallet() async {
    setState(() {
      _isConnecting = true;
    });

    try {
      await HederaWalletConnect.connect();
    } on WalletNotFoundException catch (e) {
      _showErrorDialog('No Wallet Found', 
        'Please install a Hedera wallet like HashPack from the Play Store.');
    } on UserRejectedConnectionException catch (e) {
      _showErrorDialog('Connection Rejected', 
        'You rejected the wallet connection request.');
    } on TimeoutException catch (e) {
      _showErrorDialog('Connection Timeout', 
        'The connection request timed out. Please try again.');
    } catch (e) {
      _showErrorDialog('Connection Error', e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isConnecting = false;
        });
      }
    }
  }

  Future<void> _disconnect() async {
    try {
      await HederaWalletConnect.disconnect();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Wallet disconnected'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      _showErrorDialog('Disconnect Error', e.toString());
    }
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connect Hedera Account'),
        backgroundColor: Colors.purple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Logo or Icon
            Icon(
              Icons.account_balance_wallet,
              size: 80,
              color: _connectionState.isConnected 
                ? Colors.green 
                : Colors.grey,
            ),
            const SizedBox(height: 32),

            // Connection Status
            if (_connectionState.isConnected) ...[
              Card(
                color: Colors.green[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        '✓ Connected',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Account: ${_connectionState.accountId}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      if (_connectionState.accountInfo?.walletName != null)
                        Text(
                          'Wallet: ${_connectionState.accountInfo!.walletName}',
                          style: const TextStyle(fontSize: 12),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _disconnect,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Disconnect Wallet',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ] else if (_isConnecting) ...[
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Connecting to wallet...'),
                    SizedBox(height: 8),
                    Text(
                      'Please approve the connection in your wallet app',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ] else ...[
              const Text(
                'Connect your Hedera wallet to use Hushsense',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _connectWallet,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Connect Hedera Account',
                  style: TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: _showAvailableWallets,
                child: const Text('View Available Wallets'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showAvailableWallets() async {
    try {
      final wallets = await HederaWalletConnect.getAvailableWallets();
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Available Wallets'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: wallets.map((wallet) {
                return ListTile(
                  leading: Icon(
                    wallet.isInstalled 
                      ? Icons.check_circle 
                      : Icons.download,
                    color: wallet.isInstalled 
                      ? Colors.green 
                      : Colors.orange,
                  ),
                  title: Text(wallet.name),
                  subtitle: Text(
                    wallet.isInstalled 
                      ? 'Installed' 
                      : 'Not installed',
                  ),
                  trailing: wallet.isInstalled 
                    ? null 
                    : ElevatedButton(
                        onPressed: () async {
                          await HederaWalletConnect.openPlayStore(
                            wallet.packageName,
                          );
                        },
                        child: const Text('Install'),
                      ),
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      _showErrorDialog('Error', 'Failed to load wallets: $e');
    }
  }
}
```

### 5. Add to Your Navigation

In your main app navigation, add the wallet connect screen:

```dart
// Example: After user authentication
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const WalletConnectScreen(),
  ),
);
```

### 6. Using Connected Account in Your App

Once connected, you can use the account throughout your app:

```dart
import 'package:hedera_wallet_connect/hedera_wallet_connect.dart';

class MyFeatureScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Check if connected
    final isConnected = HederaWalletConnect.isConnected();
    
    if (!isConnected) {
      return Center(
        child: Text('Please connect your Hedera wallet first'),
      );
    }

    // Get account info
    final accountInfo = HederaWalletConnect.getAccountInfo();
    
    return Column(
      children: [
        Text('Your Account: ${accountInfo?.accountId}'),
        // Your feature UI
      ],
    );
  }
}
```

### 7. Signing Transactions

When you need to sign a transaction:

```dart
Future<void> submitNoiseReport(NoiseData data) async {
  try {
    // Create your Hedera transaction
    // (You'll need to implement this based on your needs)
    final transactionBytes = await createHederaTransaction(data);
    
    // Create signing request
    final request = HederaTransactionRequest(
      transactionId: generateTransactionId(),
      transactionBytes: base64Encode(transactionBytes),
      memo: 'Hushsense noise report',
      fee: 0.05,
    );

    // Sign with connected wallet
    final result = await HederaWalletConnect.signTransaction(request);
    
    if (result.success) {
      // Submit to Hedera network
      await submitToHedera(result.signedTransaction);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Report submitted successfully!')),
      );
    }
  } on UserRejectedTransactionException {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Transaction rejected')),
    );
  } on NotConnectedException {
    // Redirect to wallet connect screen
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => WalletConnectScreen()),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: $e')),
    );
  }
}
```

## Testing

### 1. Test with Testnet First

For development, use testnet:

```env
HEDERA_NETWORK=testnet
```

### 2. Install HashPack Wallet

Download HashPack from Play Store:
https://play.google.com/store/apps/details?id=app.hashpack.wallet

Create a testnet account in HashPack.

### 3. Test Connection Flow

1. Run your app
2. Navigate to wallet connect screen
3. Tap "Connect Hedera Account"
4. App should open HashPack
5. Approve connection in HashPack
6. App should show connected state

### 4. Test Error Cases

- Try connecting with no wallet installed
- Reject connection in wallet
- Try operations without connecting first

## Common Issues

### Issue: "WalletConnect not initialized"
**Solution**: Ensure `HederaWalletConnect.initialize()` is called in `main()` before `runApp()`.

### Issue: Wallet doesn't open
**Solution**: 
- Check wallet is installed
- Verify AndroidManifest.xml queries section
- Check deep link configuration

### Issue: Connection hangs
**Solution**:
- Check internet connection
- Verify WalletConnect Project ID is correct
- Check wallet app is up to date

### Issue: ".env file not found"
**Solution**:
- Ensure `.env` is in project root
- Add to `pubspec.yaml` assets
- Run `flutter pub get`

## Need Help?

- Check the main README.md for API documentation
- Review the CHANGELOG.md for recent changes
- Contact the blockchain team for questions

## Production Checklist

Before going to production:

- [ ] Change HEDERA_NETWORK to "mainnet" in `.env`
- [ ] Test with real mainnet account
- [ ] Add `.env` to `.gitignore`
- [ ] Never commit WalletConnect Project ID to git
- [ ] Test all error scenarios
- [ ] Test wallet installation flow
- [ ] Test transaction signing
- [ ] Add analytics for wallet connection events
- [ ] Add proper error logging

---

Happy coding! 🚀