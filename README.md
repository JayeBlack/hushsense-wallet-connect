# Hedera WalletConnect Flutter Plugin

A Flutter plugin for seamless integration of Hedera wallets using the WalletConnect protocol. Built specifically for the Hushsense DAPP to enable users to connect their Hedera accounts through popular wallet apps like HashPack, Blade, and Kabila.

## Mission

Our mission is to create a decentralized, community-driven platform that not only helps individuals find peace and quiet in their daily lives, but also provides invaluable data to urban planners, policymakers, and businesses to create healthier, more livable cities for everyone.

## Features

- ✅ WalletConnect v2 integration for Hedera network
- ✅ Support for HashPack, Blade, and Kabila wallets
- ✅ Android deep linking to wallet apps
- ✅ Automatic Play Store fallback for uninstalled wallets
- ✅ Stream-based connection state management
- ✅ Transaction signing support
- ✅ Account balance queries
- ✅ Session persistence
- ✅ Comprehensive error handling
- ✅ Clean, simple API

## Supported Platforms

- ✅ Android (21+)
- ⏳ iOS (Coming soon)

## Supported Wallets

- **HashPack** - The most popular Hedera wallet
- **Blade Wallet** - Multi-chain wallet with Hedera support
- **Kabila** - Hedera-focused wallet

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  hedera_wallet_connect: ^1.0.0
```

Run:
```bash
flutter pub get
```

## Configuration

### 1. Get WalletConnect Project ID

Register your project at [WalletConnect Cloud](https://cloud.walletconnect.com/) to get your Project ID.

### 2. Setup Environment Variables

Create a `.env` file in your project root:

```bash
# Copy the example file
cp .env.example .env
```

Edit `.env` with your actual values:

```env
WALLETCONNECT_PROJECT_ID=your_actual_project_id_here
HEDERA_NETWORK=mainnet
DAPP_NAME=Hushsense
DAPP_DESCRIPTION=A decentralized, community-driven platform for noise mapping
DAPP_URL=https://hushsense.com
DAPP_ICON_URL=https://hushsense.com/icon.png
```

### 3. Update Android Manifest

The plugin automatically handles Android manifest configuration, but ensure your app's `AndroidManifest.xml` includes:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Internet permission is required -->
    <uses-permission android:name="android.permission.INTERNET" />
    
    <application>
        <!-- Your app configuration -->
    </application>
</manifest>
```

### 4. Load .env in pubspec.yaml

Add to your `pubspec.yaml`:

```yaml
flutter:
  assets:
    - .env
```

## Usage

### Initialize

Initialize the plugin in your app's `main()` function:

```dart
import 'package:hedera_wallet_connect/hedera_wallet_connect.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hedera WalletConnect
  await HederaWalletConnect.initialize();
  
  runApp(MyApp());
}
```

### Connect Wallet

```dart
import 'package:hedera_wallet_connect/hedera_wallet_connect.dart';

// Connect to wallet
try {
  final accountInfo = await HederaWalletConnect.connect();
  print('Connected: ${accountInfo.accountId}');
  print('Network: ${accountInfo.network}');
  print('Wallet: ${accountInfo.walletName}');
} on WalletNotFoundException catch (e) {
  print('No wallet found: $e');
} on UserRejectedConnectionException catch (e) {
  print('User rejected: $e');
} catch (e) {
  print('Connection error: $e');
}
```

### Connect to Specific Wallet

```dart
// Connect to HashPack specifically
final accountInfo = await HederaWalletConnect.connect(
  preferredWallet: 'hashpack',
);
```

### Check Connection Status

```dart
bool connected = HederaWalletConnect.isConnected();

if (connected) {
  String? accountId = HederaWalletConnect.getAccountId();
  AccountInfo? info = HederaWalletConnect.getAccountInfo();
}
```

### Listen to Connection State

```dart
HederaWalletConnect.connectionStateStream.listen((state) {
  if (state.isConnected) {
    print('Connected to: ${state.accountId}');
  } else if (state.isConnecting) {
    print('Connecting...');
  } else if (state.hasError) {
    print('Error: ${state.errorMessage}');
  } else {
    print('Disconnected');
  }
});
```

### Sign Transaction

```dart
import 'package:hedera_wallet_connect/hedera_wallet_connect.dart';

try {
  // Create transaction request
  final request = HederaTransactionRequest(
    transactionId: '0.0.12345@1234567890.000000000',
    transactionBytes: base64EncodedTransactionBytes,
    memo: 'Hushsense noise report',
    fee: 0.05, // in HBAR
  );

  // Sign transaction
  final result = await HederaWalletConnect.signTransaction(request);
  
  if (result.success) {
    print('Transaction signed: ${result.signedTransaction}');
    // Submit to Hedera network
  }
} on UserRejectedTransactionException catch (e) {
  print('User rejected transaction');
} on NotConnectedException catch (e) {
  print('Not connected to wallet');
} catch (e) {
  print('Transaction error: $e');
}
```

### Get Account Balance

```dart
try {
  double balance = await HederaWalletConnect.getAccountBalance();
  print('Balance: $balance HBAR');
} catch (e) {
  print('Failed to get balance: $e');
}
```

### Get Available Wallets

```dart
List<AvailableWallet> wallets = await HederaWalletConnect.getAvailableWallets();

for (var wallet in wallets) {
  print('${wallet.name}: ${wallet.isInstalled ? "Installed" : "Not installed"}');
  
  if (!wallet.isInstalled) {
    // Open Play Store for installation
    await HederaWalletConnect.openPlayStore(wallet.packageName);
  }
}
```

### Disconnect

```dart
await HederaWalletConnect.disconnect();
```

## Complete Example

```dart
import 'package:flutter/material.dart';
import 'package:hedera_wallet_connect/hedera_wallet_connect.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HederaWalletConnect.initialize();
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ConnectionState _connectionState = ConnectionState.disconnected();

  @override
  void initState() {
    super.initState();
    
    // Listen to connection changes
    HederaWalletConnect.connectionStateStream.listen((state) {
      setState(() {
        _connectionState = state;
      });
    });
  }

  Future<void> _connectWallet() async {
    try {
      await HederaWalletConnect.connect();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Connection failed: $e')),
      );
    }
  }

  Future<void> _disconnect() async {
    try {
      await HederaWalletConnect.disconnect();
    } catch (e) {
      print('Disconnect error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text('Hushsense')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_connectionState.isConnected) ...[
                Text('Connected!'),
                Text('Account: ${_connectionState.accountId}'),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _disconnect,
                  child: Text('Disconnect'),
                ),
              ] else ...[
                Text('Not connected'),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _connectWallet,
                  child: Text('Connect Hedera Account'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
```

## Error Handling

The plugin provides specific exception types for different error scenarios:

```dart
try {
  await HederaWalletConnect.connect();
} on WalletNotFoundException catch (e) {
  // No compatible wallet found
} on WalletNotInstalledException catch (e) {
  // Specific wallet not installed
  print('Install ${e.walletName} from Play Store');
} on UserRejectedConnectionException catch (e) {
  // User declined connection
} on UserRejectedTransactionException catch (e) {
  // User declined transaction
} on NotConnectedException catch (e) {
  // Attempted operation without connection
} on SessionException catch (e) {
  // Session error
} on NetworkException catch (e) {
  // Network connectivity issue
} on TimeoutException catch (e) {
  // Operation timed out
} on HederaWalletConnectException catch (e) {
  // General plugin error
}
```

## Networks

The plugin supports all Hedera networks:

- `mainnet` - Production network (default)
- `testnet` - Test network
- `previewnet` - Preview network

Configure via environment variable:
```env
HEDERA_NETWORK=mainnet
```

Or pass during initialization:
```dart
await HederaWalletConnect.initialize(network: 'testnet');
```

## API Reference

### Main Methods

| Method | Description | Returns |
|--------|-------------|---------|
| `initialize()` | Initialize the plugin | `Future<void>` |
| `connect()` | Connect to wallet | `Future<AccountInfo>` |
| `disconnect()` | Disconnect wallet | `Future<void>` |
| `isConnected()` | Check connection status | `bool` |
| `getAccountInfo()` | Get current account | `AccountInfo?` |
| `getAccountId()` | Get account ID | `String?` |
| `getAccountBalance()` | Get account balance | `Future<double>` |
| `signTransaction()` | Sign transaction | `Future<HederaTransactionResult>` |
| `getAvailableWallets()` | List available wallets | `Future<List<AvailableWallet>>` |
| `openPlayStore()` | Open Play Store | `Future<void>` |

### Streams

| Stream | Description | Type |
|--------|-------------|------|
| `connectionStateStream` | Connection state changes | `Stream<ConnectionState>` |

## Troubleshooting

### Connection fails

- Ensure your WalletConnect Project ID is correct
- Check internet connectivity
- Verify wallet app is installed
- Check Android permissions in manifest

### Wallet not detected

- Ensure package names in constants match actual wallet apps
- Check Android queries section in manifest
- Verify QUERY_ALL_PACKAGES permission

### Deep linking fails

- Verify deep link schemes in constants
- Check wallet app supports WalletConnect
- Ensure app is properly installed

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## License

MIT License - see LICENSE file for details

## Support

For issues and questions:
- GitHub Issues: [Create an issue](https://github.com/hushsense/hedera_wallet_connect/issues)
- Email: support@hushsense.com

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for version history.

---

Built with ❤️ for Hushsense - Creating healthier, more livable cities through community-driven noise mapping.