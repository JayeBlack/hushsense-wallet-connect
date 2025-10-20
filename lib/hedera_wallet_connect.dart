import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'wallet_connect_service.dart';
import 'models/account_info.dart';
import 'models/wallet_metadata.dart';
import 'models/hedera_transaction.dart';
import 'models/connection_state.dart';
import 'models/available_wallet.dart';
import 'constants/hedera_networks.dart';
import 'constants/supported_wallets.dart';
import 'exceptions/hedera_exceptions.dart';
import 'models/available_wallet.dart';
import 'hedera_wallet_connect_platform_interface.dart';

/// Main class for Hedera WalletConnect integration
class HederaWalletConnect {
  static final HederaWalletConnect _instance = HederaWalletConnect._internal();
  factory HederaWalletConnect() => _instance;
  HederaWalletConnect._internal();

  static const MethodChannel _channel = MethodChannel('hedera_wallet_connect');

  final WalletConnectService _walletConnectService = WalletConnectService();
  bool _isInitialized = false;
  WalletMetadata? _dappMetadata;
  String? _network;

  /// Initialize the plugin
  static Future<void> initialize({
    String? projectId,
    String? network,
    WalletMetadata? dappMetadata,
  }) async {
    try {
      // Load environment variables
      await dotenv.load(fileName: ".env");

      final actualProjectId = projectId ?? dotenv.env['WALLETCONNECT_PROJECT_ID'];
      final actualNetwork = network ?? dotenv.env['HEDERA_NETWORK'] ?? 'mainnet';
      
      if (actualProjectId == null || actualProjectId.isEmpty) {
        throw InitializationException(
          'WalletConnect Project ID is required. Please provide it via parameter or .env file.',
        );
      }

      final actualMetadata = dappMetadata ?? WalletMetadata(
        name: dotenv.env['DAPP_NAME'] ?? 'Hushsense',
        description: dotenv.env['DAPP_DESCRIPTION'] ??
            'A decentralized, community-driven platform for noise mapping',
        url: dotenv.env['DAPP_URL'] ?? 'https://hushsense.com',
        icons: [
          dotenv.env['DAPP_ICON_URL'] ?? 'https://hushsense.com/icon.png',
        ],
      );

      _instance._dappMetadata = actualMetadata;
      _instance._network = actualNetwork;

      await _instance._walletConnectService.initialize(
        projectId: actualProjectId,
        dappMetadata: actualMetadata,
        network: actualNetwork,
      );

      _instance._isInitialized = true;
    } catch (e) {
      throw InitializationException(
        'Failed to initialize Hedera WalletConnect: ${e.toString()}',
        originalError: e,
      );
    }
  }

  /// Connect to a Hedera wallet
  static Future<AccountInfo> connect({String? preferredWallet}) async {
    _instance._ensureInitialized();

    try {
      // Get available wallets
      final availableWallets = await getAvailableWallets();
      
      if (availableWallets.isEmpty) {
        throw WalletNotFoundException();
      }

      // If preferred wallet specified, check if installed
      if (preferredWallet != null) {
        final wallet = availableWallets.firstWhere(
          (w) => w.id == preferredWallet,
          orElse: () => throw WalletNotFoundException(
            'Preferred wallet $preferredWallet not found',
          ),
        );

        if (!wallet.isInstalled) {
          throw WalletNotInstalledException(wallet.name, wallet.packageName);
        }
      }

      // Initiate connection
      final connectResponse = await _instance._walletConnectService.connect();
      final uri = connectResponse.uri.toString();

      // Open wallet app or show wallet selection
      if (preferredWallet != null) {
        await _openWallet(preferredWallet, uri);
      } else {
        // For now, default to HashPack if no preference
        await _openWallet(SupportedWallets.hashpack, uri);
      }

      // Wait for connection with timeout
      final connectionState = await _instance._walletConnectService
          .connectionStateStream
          .firstWhere(
            (state) => state.isConnected || state.hasError,
            orElse: () => throw TimeoutException('Connection timeout'),
          )
          .timeout(
            const Duration(minutes: 2),
            onTimeout: () => throw TimeoutException('Connection timeout'),
          );

      if (connectionState.hasError) {
        throw HederaWalletConnectException(
          connectionState.errorMessage ?? 'Unknown error',
        );
      }

      if (connectionState.accountInfo == null) {
        throw SessionException('No account info received');
      }

      // Save connection state
      await _saveConnectionState(connectionState.accountInfo!);

      return connectionState.accountInfo!;
    } catch (e) {
      if (e is HederaWalletConnectException) {
        rethrow;
      }
      throw HederaWalletConnectException(
        'Connection failed: ${e.toString()}',
        originalError: e,
      );
    }
  }

  /// Open wallet app with WalletConnect URI
  static Future<void> _openWallet(String walletId, String uri) async {
    try {
      final deepLink = SupportedWallets.getDeepLinkScheme(walletId);
      final packageName = SupportedWallets.getPackageName(walletId);

      // Try to open via platform channel (Android specific)
      try {
        final result = await _channel.invokeMethod('openWallet', {
          'packageName': packageName,
          'deepLink': deepLink,
          'uri': uri,
        });

        if (result == true) return;
      } catch (e) {
        // Fall through to URL launcher
      }

      // Fallback: Try URL launcher
      final walletUri = Uri.parse('$deepLink?uri=$uri');
      if (await canLaunchUrl(walletUri)) {
        await launchUrl(walletUri, mode: LaunchMode.externalApplication);
      } else {
        // Wallet not installed, open Play Store
        await openPlayStore(packageName);
      }
    } catch (e) {
      throw HederaWalletConnectException(
        'Failed to open wallet: ${e.toString()}',
        originalError: e,
      );
    }
  }

  /// Disconnect from wallet
  static Future<void> disconnect() async {
    _instance._ensureInitialized();

    try {
      await _instance._walletConnectService.disconnect();
      await _clearConnectionState();
    } catch (e) {
      throw HederaWalletConnectException(
        'Failed to disconnect: ${e.toString()}',
        originalError: e,
      );
    }
  }

  /// Check if wallet is connected
  static bool isConnected() {
    return _instance._isInitialized &&
        _instance._walletConnectService.isConnected;
  }

  /// Get current connection state
  static ConnectionState getConnectionState() {
    _instance._ensureInitialized();
    return _instance._walletConnectService.currentState;
  }

  /// Stream of connection state changes
  static Stream<ConnectionState> get connectionStateStream {
    _instance._ensureInitialized();
    return _instance._walletConnectService.connectionStateStream;
  }

  /// Get current account info
  static AccountInfo? getAccountInfo() {
    if (!isConnected()) return null;
    return _instance._walletConnectService.accountInfo;
  }

  /// Get account ID
  static String? getAccountId() {
    return getAccountInfo()?.accountId;
  }

  /// Get account balance
  static Future<double> getAccountBalance() async {
    _instance._ensureInitialized();
    
    final accountInfo = getAccountInfo();
    if (accountInfo == null) {
      throw NotConnectedException();
    }

    try {
      // Query mirror node for balance
      final balance = await _queryAccountBalance(accountInfo.accountId);
      return balance;
    } catch (e) {
      throw BalanceQueryException(
        'Failed to get account balance: ${e.toString()}',
        originalError: e,
      );
    }
  }

  /// Query account balance from mirror node
  static Future<double> _queryAccountBalance(String accountId) async {
    // Implementation would query Hedera mirror node API
    // For now, return 0.0 as placeholder
    // TODO: Implement actual mirror node query
    return 0.0;
  }

  /// Sign transaction
  static Future<HederaTransactionResult> signTransaction(
    HederaTransactionRequest request,
  ) async {
    _instance._ensureInitialized();

    if (!isConnected()) {
      throw NotConnectedException();
    }

    try {
      return await _instance._walletConnectService.signTransaction(request);
    } catch (e) {
      if (e is HederaWalletConnectException) {
        rethrow;
      }
      throw TransactionException(
        'Failed to sign transaction: ${e.toString()}',
        originalError: e,
      );
    }
  }

  /// Get list of available Hedera wallets
  static Future<List<AvailableWallet>> getAvailableWallets() async {
    final wallets = <AvailableWallet>[];

    for (final walletId in SupportedWallets.getAllWallets()) {
      final isInstalled = await _isWalletInstalled(walletId);
      
      wallets.add(AvailableWallet(
        id: walletId,
        name: SupportedWallets.getDisplayName(walletId),
        packageName: SupportedWallets.getPackageName(walletId),
        deepLinkScheme: SupportedWallets.getDeepLinkScheme(walletId),
        isInstalled: isInstalled,
      ));
    }

    return wallets;
  }

  /// Check if wallet is installed
  static Future<bool> _isWalletInstalled(String walletId) async {
    try {
      final packageName = SupportedWallets.getPackageName(walletId);
      final result = await _channel.invokeMethod<bool>(
        'isAppInstalled',
        {'packageName': packageName},
      );
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Open Play Store for wallet installation
  static Future<void> openPlayStore(String packageName) async {
    try {
      final uri = Uri.parse(
        'https://play.google.com/store/apps/details?id=$packageName',
      );
      
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw HederaWalletConnectException(
          'Could not open Play Store for $packageName',
        );
      }
    } catch (e) {
      throw HederaWalletConnectException(
        'Failed to open Play Store: ${e.toString()}',
        originalError: e,
      );
    }
  }

  /// Save connection state to persistent storage
  static Future<void> _saveConnectionState(AccountInfo accountInfo) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('hedera_account_id', accountInfo.accountId);
      await prefs.setString('hedera_network', accountInfo.network);
      if (accountInfo.walletName != null) {
        await prefs.setString('hedera_wallet_name', accountInfo.walletName!);
      }
    } catch (e) {
      // Non-critical error, just log it
      print('Failed to save connection state: $e');
    }
  }

  /// Clear connection state from persistent storage
  static Future<void> _clearConnectionState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('hedera_account_id');
      await prefs.remove('hedera_network');
      await prefs.remove('hedera_wallet_name');
    } catch (e) {
      // Non-critical error, just log it
      print('Failed to clear connection state: $e');
    }
  }

  /// Ensure plugin is initialized
  void _ensureInitialized() {
    if (!_isInitialized) {
      throw InitializationException(
        'HederaWalletConnect not initialized. Call initialize() first.',
      );
    }
  }

  /// Dispose resources
  static void dispose() {
    _instance._walletConnectService.dispose();
    _instance._isInitialized = false;
  }
}