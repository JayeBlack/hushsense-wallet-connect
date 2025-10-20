import 'package:equatable/equatable.dart';

/// Hedera account information
class AccountInfo extends Equatable {
  final String accountId;
  final String? publicKey;
  final String? evmAddress;
  final double? balance; // in HBAR
  final String network;
  final String? walletName;

  const AccountInfo({
    required this.accountId,
    this.publicKey,
    this.evmAddress,
    this.balance,
    required this.network,
    this.walletName,
  });

  /// Create from JSON
  factory AccountInfo.fromJson(Map<String, dynamic> json) {
    return AccountInfo(
      accountId: json['accountId'] as String,
      publicKey: json['publicKey'] as String?,
      evmAddress: json['evmAddress'] as String?,
      balance: json['balance'] != null 
          ? (json['balance'] as num).toDouble() 
          : null,
      network: json['network'] as String? ?? 'mainnet',
      walletName: json['walletName'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'accountId': accountId,
      'publicKey': publicKey,
      'evmAddress': evmAddress,
      'balance': balance,
      'network': network,
      'walletName': walletName,
    };
  }

  /// Create copy with modifications
  AccountInfo copyWith({
    String? accountId,
    String? publicKey,
    String? evmAddress,
    double? balance,
    String? network,
    String? walletName,
  }) {
    return AccountInfo(
      accountId: accountId ?? this.accountId,
      publicKey: publicKey ?? this.publicKey,
      evmAddress: evmAddress ?? this.evmAddress,
      balance: balance ?? this.balance,
      network: network ?? this.network,
      walletName: walletName ?? this.walletName,
    );
  }

  @override
  List<Object?> get props => [
        accountId,
        publicKey,
        evmAddress,
        balance,
        network,
        walletName,
      ];

  @override
  String toString() {
    return 'AccountInfo(accountId: $accountId, network: $network, wallet: $walletName)';
  }
}