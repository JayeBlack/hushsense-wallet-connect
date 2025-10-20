/// Defines Hedera network constants used for WalletConnect
class HederaNetworks {
  HederaNetworks._();

  // Network Names
  static const String mainnet = 'mainnet';
  static const String testnet = 'testnet';
  static const String previewnet = 'previewnet';

  /// Get the chain ID for a given network
  /// Follows the CAIP-2 standard: "hedera:<network>"
  static String getChainId(String network) {
    switch (network.toLowerCase()) {
      case mainnet:
        return 'hedera:mainnet';
      case testnet:
        return 'hedera:testnet';
      case previewnet:
        return 'hedera:previewnet';
      default:
        // Default to mainnet if network is unknown
        return 'hedera:mainnet';
    }
  }

  /// Get the network name from a chain ID
  static String getNetworkFromChainId(String chainId) {
    if (chainId.startsWith('hedera:')) {
      return chainId.split(':')[1];
    }
    return mainnet; // Default
  }

  /// Get a display-friendly name for the network
  static String getDisplayName(String network) {
    switch (network.toLowerCase()) {
      case mainnet:
        return 'Hedera Mainnet';
      case testnet:
        return 'Hedera Testnet';
      case previewnet:
        return 'Hedera Previewnet';
      default:
        return 'Unknown Network';
    }
  }

  /// List of all supported networks
  static List<String> getAllNetworks() {
    return [mainnet, testnet, previewnet];
  }
}
