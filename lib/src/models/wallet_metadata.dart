import 'package:equatable/equatable.dart';

/// Wallet metadata for WalletConnect
class WalletMetadata extends Equatable {
  final String name;
  final String description;
  final String url;
  final List<String> icons;

  const WalletMetadata({
    required this.name,
    required this.description,
    required this.url,
    required this.icons,
  });

  /// Convert to WalletConnect format
  Map<String, dynamic> toWalletConnectMetadata() {
    return {
      'name': name,
      'description': description,
      'url': url,
      'icons': icons,
    };
  }

  @override
  List<Object?> get props => [name, description, url, icons];
};
  final String description;
  final String url;
  final List<String> icons;

  const WalletMetadata({
    required this.name,
    required this.description,
    required this.url,
    required this.icons,
  });

  /// Convert to WalletConnect format
  Map<String, dynamic> toWalletConnectMetadata() {
    return {
      'name': name,
      'description': description,
      'url': url,
      'icons': icons,
    };
  }

  @override
  List<Object?> get props => [name, description, url, icons];
}

/// Available wallet information
class AvailableWallet extends Equatable {
  final String id;
  final String name;
  final String packageName;
  final String deepLinkScheme;
  final bool isInstalled;
  final String? iconUrl;

  const AvailableWallet({
    required this.id,
    required this.name,
    required this.packageName,
    required this.deepLinkScheme,
    required this.isInstalled,
    this.iconUrl,
  });

  /// Get Play Store URL
  String get playStoreUrl =>
      'https://play.google.com/store/apps/details?id=$packageName';

  @override
  List<Object?> get props => [
        id,
        name,
        packageName,
        deepLinkScheme,
        isInstalled,
        iconUrl,
      ];

  @override
  String toString() {
    return 'AvailableWallet(name: $name, installed: $isInstalled)';
  }
}