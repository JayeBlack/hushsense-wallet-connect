import 'package:equatable/equatable.dart';

/// Base class for Hedera transaction requests
abstract class HederaTransactionRequest extends Equatable {
  const HederaTransactionRequest();
}

/// Represents a request to sign a batch of transactions
class SignTransactionsRequest extends HederaTransactionRequest {
  /// List of base64 encoded, unsigned transaction bytes
  final List<String> transactionBytes;

  const SignTransactionsRequest({required this.transactionBytes});

  @override
  List<Object?> get props => [transactionBytes];
}


/// Represents the result of a transaction signing operation
class HederaTransactionResult extends Equatable {
  /// The signed transaction bytes, base64 encoded
  final String signedTransaction;

  /// The topic of the WalletConnect pairing
  final String? topic;

  /// The response data, if any
  final dynamic response;

  const HederaTransactionResult({
    required this.signedTransaction,
    this.topic,
    this.response,
  });

  @override
  List<Object?> get props => [signedTransaction, topic, response];
}
