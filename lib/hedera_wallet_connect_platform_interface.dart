import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// Platform interface for Hedera WalletConnect
abstract class HederaWalletConnectPlatform extends PlatformInterface {
  HederaWalletConnectPlatform() : super(token: _token);

  static final Object _token = Object();

  static HederaWalletConnectPlatform _instance = _PlaceholderImplementation();

  static HederaWalletConnectPlatform get instance => _instance;

  static set instance(HederaWalletConnectPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Check if an app is installed on the device
  Future<bool> isAppInstalled(String packageName) {
    throw UnimplementedError('isAppInstalled() has not been implemented.');
  }

  /// Open a wallet app
  Future<bool> openWallet(String packageName, String deepLink, String uri) {
    throw UnimplementedError('openWallet() has not been implemented.');
  }

  /// Get platform version
  Future<String?> getPlatformVersion() {
    throw UnimplementedError('getPlatformVersion() has not been implemented.');
  }
}

/// Placeholder implementation
class _PlaceholderImplementation extends HederaWalletConnectPlatform {
  @override
  Future<bool> isAppInstalled(String packageName) async => false;

  @override
  Future<bool> openWallet(String packageName, String deepLink, String uri) async => false;

  @override
  Future<String?> getPlatformVersion() async => null;
}