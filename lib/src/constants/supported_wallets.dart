/// Supported Hedera wallet constants
/// This class contains information about all wallets supported by the plugin
class SupportedWallets {
  SupportedWallets._();

  // Wallet IDs
  static const String hashpack = 'hashpack';
  static const String blade = 'blade';
  static const String kabila = 'kabila';

  /// Get wallet deep link scheme
  static String getDeepLinkScheme(String wallet) {
    switch (wallet.toLowerCase()) {
      case hashpack:
        return 'hashpack://';
      case blade:
        return 'blade://';
      case kabila:
        return 'kabila://';
      default:
        return '';
    }
  }

  /// Get wallet Play Store package name
  static String getPackageName(String wallet) {
    switch (wallet.toLowerCase()) {
      case hashpack:
        return 'app.hashpack.wallet';
      case blade:
        return 'com.bladewallet.mobile';
      case kabila:
        return 'com.kabila.wallet';
      default:
        return '';
    }
  }

  /// Get wallet display name
  static String getDisplayName(String wallet) {
    switch (wallet.toLowerCase()) {
      case hashpack:
        return 'HashPack';
      case blade:
        return 'Blade Wallet';
      case kabila:
        return 'Kabila';
      default:
        return wallet;
    }
  }

  /// Get Play Store URL for wallet
  static String getPlayStoreUrl(String wallet) {
    final packageName = getPackageName(wallet);
    return 'https://play.google.com/store/apps/details?id=$packageName';
  }

  /// Get wallet icon URL (placeholder - update with actual URLs)
  static String? getIconUrl(String wallet) {
    switch (wallet.toLowerCase()) {
      case hashpack:
        return 'https://www.hashpack.app/img/logo.png';
      case blade:
        return null; // Add Blade icon URL if available
      case kabila:
        return null; // Add Kabila icon URL if available
      default:
        return null;
    }
  }

  /// Get all supported wallet IDs
  static List<String> getAllWallets() {
    return [hashpack, blade, kabila];
  }

  /// Check if wallet ID is supported
  static bool isSupported(String wallet) {
    return getAllWallets().contains(wallet.toLowerCase());
  }

  /// Get wallet description
  static String getDescription(String wallet) {
    switch (wallet.toLowerCase()) {
      case hashpack:
        return 'The most popular Hedera wallet with full ecosystem support';
      case blade:
        return 'Multi-chain wallet with Hedera support and browser extension';
      case kabila:
        return 'Hedera-focused mobile wallet with simple interface';
      default:
        return 'Hedera-compatible wallet';
    }
  }
}