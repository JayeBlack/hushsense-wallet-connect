import 'dart:async';
import 'dart:convert';
import 'package:walletconnect_flutter_v2/walletconnect_flutter_v2.dart';
import 'models/account_info.dart';
import 'models/connection_state.dart';
import 'models/hedera_transaction.dart';
import 'models/wallet_metadata.dart';
import 'constants/hedera_networks.dart';
import 'exceptions/hedera_exceptions.dart';

/// Service to manage WalletConnect v2 logic
class WalletConnectService {
  Web3App? _web3App;
  SessionData? _session;
  final StreamController<ConnectionState> _connectionStateController =
      StreamController<ConnectionState>.broadcast();
  ConnectionState _currentState = ConnectionState.initial();
  String? _network;

  /// Stream of connection state changes
  Stream<ConnectionState> get connectionStateStream =>
      _connectionStateController.stream;

  /// Current connection state
  ConnectionState get currentState => _currentState;

  /// Current account info, if connected
  AccountInfo? get accountInfo => _currentState.accountInfo;

  /// Check if connected
  bool get isConnected => _currentState.isConnected && _session != null;

  /// Initialize WalletConnect service
  Future<void> initialize({
    required String projectId,
    required WalletMetadata dappMetadata,
    required String network,
  }) async {
    _network = network;
    try {
      _web3App = await Web3App.createInstance(
        projectId: projectId,
        metadata: PairingMetadata(
          name: dappMetadata.name,
          description: dappMetadata.description,
          url: dappMetadata.url,
          icons: dappMetadata.icons,
        ),
      );
      _registerListeners();
      await _reconnectIfNeeded();
    } catch (e) {
      _updateState(ConnectionState.error('Initialization failed: $e'));
      throw InitializationException('Failed to initialize Web3App',
          originalError: e);
    }
  }

  /// Initiate a new connection
  Future<ConnectResponse> connect() async {
    if (_web3App == null) throw NotConnectedException('Service not initialized.');
    
    final requiredNamespaces = {
      'hedera': RequiredNamespace(
        chains: [HederaNetworks.getChainId(_network!)],
        methods: ['hedera_signTransaction'],
        events: ['chainChanged', 'accountsChanged'],
      ),
    };

    try {
      final connectResponse = await _web3App!.connect(
        requiredNamespaces: requiredNamespaces,
      );
      return connectResponse;
    } catch (e) {
      throw SessionException('Failed to initiate connection', originalError: e);
    }
  }

  /// Disconnect from the current session
  Future<void> disconnect() async {
    if (_session == null) return;
    try {
      await _web3App!.disconnectSession(
        topic: _session!.topic,
        reason: const WalletConnectError(code: 0, message: 'User disconnected'),
      );
      _clearSession();
    } catch (e) {
      // Still clear session locally even if disconnect fails
      _clearSession();
      throw SessionException('Failed to disconnect', originalError: e);
    }
  }

  /// Sign a transaction
  Future<HederaTransactionResult> signTransaction(
    HederaTransactionRequest request,
  ) async {
    if (_session == null) throw NotConnectedException();

    if (request is! SignTransactionsRequest) {
      throw TransactionException('Unsupported transaction request type.');
    }

    try {
      final result = await _web3App!.request(
        topic: _session!.topic,
        chainId: HederaNetworks.getChainId(_network!),
        request: SessionRequest(
          method: 'hedera_signTransaction',
          params: {
            'transaction': request.transactionBytes.first, // Assuming one for now
          },
        ),
      );
      // Assuming result is the signed transaction bytes in base64
      return HederaTransactionResult(signedTransaction: result.toString());
    } on JsonRpcError catch(e) {
       if(e.code == 5001){
        throw UserRejectionException(e.message ?? 'Transaction rejected', originalError: e);
      }
      throw TransactionException(e.message ?? 'Failed to sign transaction', originalError: e);
    } catch (e) {
      throw TransactionException('An unknown error occurred while signing', originalError: e);
    }
  }

  /// Register WalletConnect event listeners
  void _registerListeners() {
    _web3App?.onSessionConnect.subscribe(_onSessionConnect);
    _web3App?.onSessionDelete.subscribe(_onSessionDelete);
    _web3App?.onSessionEvent.subscribe(_onSessionEvent);
  }

  /// Handle session connection
  void _onSessionConnect(SessionConnect? args) {
    if (args == null) return;
    _session = args.session;
    final accountData = _session!.namespaces['hedera']?.accounts.first;
    if (accountData != null) {
      final accountId = accountData.split(':').last;
      final accountInfo = AccountInfo(
        accountId: accountId,
        network: HederaNetworks.getNetworkFromChainId(accountData.split(':')[1]),
        walletName: _session?.peer.metadata.name,
      );
      _updateState(ConnectionState.connected(accountInfo));
    } else {
      _updateState(ConnectionState.error('No account data found in session.'));
    }
  }

  /// Handle session deletion
  void _onSessionDelete(SessionDelete? args) {
    _clearSession();
  }
  
  /// Handle session events (e.g., account change)
  void _onSessionEvent(SessionEvent? args) {
    if (args != null && args.name == 'accountsChanged') {
      // Re-evaluate connection with new account
       final accountData = (args.data as List<dynamic>).first.toString();
       final accountId = accountData.split(':').last;
       final accountInfo = AccountInfo(
        accountId: accountId,
        network: HederaNetworks.getNetworkFromChainId(accountData.split(':')[1]),
        walletName: _session?.peer.metadata.name,
      );
      _updateState(ConnectionState.connected(accountInfo));
    }
  }

  /// Reconnect to a previous session if one exists
  Future<void> _reconnectIfNeeded() async {
    if (_web3App!.sessions.getAll().isNotEmpty) {
      _session = _web3App!.sessions.getAll().last;
      final accountData = _session!.namespaces['hedera']?.accounts.first;
      if (accountData != null) {
        final accountId = accountData.split(':').last;
        final accountInfo = AccountInfo(
          accountId: accountId,
          network: HederaNetworks.getNetworkFromChainId(accountData.split(':')[1]),
          walletName: _session?.peer.metadata.name,
        );
        _updateState(ConnectionState.connected(accountInfo));
      }
    }
  }

  /// Update and broadcast the connection state
  void _updateState(ConnectionState state) {
    _currentState = state;
    _connectionStateController.add(state);
  }

  /// Clear session data and update state
  void _clearSession() {
    _session = null;
    _updateState(ConnectionState.disconnected());
  }

  /// Dispose of resources
  void dispose() {
    _web3App?.onSessionConnect.unsubscribe(_onSessionConnect);
    _web3App?.onSessionDelete.unsubscribe(_onSessionDelete);
    _web3App?.onSessionEvent.unsubscribe(_onSessionEvent);
    _connectionStateController.close();
  }
}
