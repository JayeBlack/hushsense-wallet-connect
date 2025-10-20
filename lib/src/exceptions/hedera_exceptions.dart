/// Base exception for all Hedera WalletConnect plugin errors
class HederaWalletConnectException implements Exception {
  final String message;
  final dynamic originalError;

  HederaWalletConnectException(this.message, {this.originalError});

  @override
  String toString() {
    if (originalError != null) {
      return 'HederaWalletConnectException: $message (Caused by: $originalError)';
    }
    return 'HederaWalletConnectException: $message';
  }
}

/// Thrown when the plugin has not been initialized before use
class InitializationException extends HederaWalletConnectException {
  InitializationException(String message, {dynamic originalError})
      : super(message, originalError: originalError);
}

/// Thrown when no Hedera wallet apps are found on the device
class WalletNotFoundException extends HederaWalletConnectException {
  WalletNotFoundException([String message = 'No supported Hedera wallets found.'])
      : super(message);
}

/// Thrown when a specific wallet is required but not installed
class WalletNotInstalledException extends HederaWalletConnectException {
  final String walletName;
  final String packageName;
  WalletNotInstalledException(this.walletName, this.packageName)
      : super('$walletName is not installed.');
}

/// Thrown when the user rejects a request from the wallet
class UserRejectionException extends HederaWalletConnectException {
  UserRejectionException(String message, {dynamic originalError})
      : super('Request rejected by user: $message', originalError: originalError);
}

/// Thrown for errors related to the WalletConnect session
class SessionException extends HederaWalletConnectException {
  SessionException(String message, {dynamic originalError})
      : super(message, originalError: originalError);
}

/// Thrown when an operation is attempted without an active connection
class NotConnectedException extends HederaWalletConnectException {
  NotConnectedException([String message = 'Not connected to any wallet.'])
      : super(message);
}

/// Thrown for errors during transaction signing
class TransactionException extends HederaWalletConnectException {
  TransactionException(String message, {dynamic originalError})
      : super(message, originalError: originalError);
}

/// Thrown when fetching the account balance fails
class BalanceQueryException extends HederaWalletConnectException {
  BalanceQueryException(String message, {dynamic originalError})
      : super(message, originalError: originalError);
}
