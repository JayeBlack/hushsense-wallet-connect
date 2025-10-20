import 'package:equatable/equatable.dart';
import 'account_info.dart';

/// Represents the current state of the wallet connection
class ConnectionState extends Equatable {
  /// True if the DApp is connected to a wallet
  final bool isConnected;

  /// Information about the connected account, null if not connected
  final AccountInfo? accountInfo;

  /// Error message if a connection attempt failed
  final String? errorMessage;

  const ConnectionState({
    this.isConnected = false,
    this.accountInfo,
    this.errorMessage,
  });

  /// Initial state, not connected
  factory ConnectionState.initial() {
    return const ConnectionState();
  }

  /// State when connecting
  factory ConnectionState.connecting() {
    return const ConnectionState();
  }

  /// State when successfully connected
  factory ConnectionState.connected(AccountInfo accountInfo) {
    return ConnectionState(
      isConnected: true,
      accountInfo: accountInfo,
    );
  }

  /// State when disconnected
  factory ConnectionState.disconnected() {
    return const ConnectionState();
  }

  /// State when an error occurs
  factory ConnectionState.error(String message) {
    return ConnectionState(
      errorMessage: message,
    );
  }

  /// True if there is an error
  bool get hasError => errorMessage != null && errorMessage!.isNotEmpty;

  @override
  List<Object?> get props => [isConnected, accountInfo, errorMessage];

  @override
  String toString() {
    if (isConnected) {
      return 'ConnectionState(Connected: ${accountInfo?.accountId})';
    } else if (hasError) {
      return 'ConnectionState(Error: $errorMessage)';
    } else {
      return 'ConnectionState(Disconnected)';
    }
  }
}
