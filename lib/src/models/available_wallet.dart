import 'package:equatable/equatable.dart';

/// Available wallet information
class AvailableWallet extends Equatable {
  final String id;
  final String name;
  final String packageName;
  final String deepLinkScheme;
  final bool isInstalled;
  final String? iconUrl;
  final String? description;

  const AvailableWallet({
    required this.id,
    required this.name,
    required this.packageName,
    required this.deepLinkScheme,
    required this.isInstalled,
    this.iconUrl,
    this.description,
  });

  /// Get Play Store URL
  String get playStoreUrl =>
      'https://play.google.com/store/apps/details?id=$packageName';

  /// Get market URI for opening Play Store app
  String get marketUri => 'market://details?id=$packageName';

  @override
  List<Object?> get props => [
        id,
        name,
        packageName,
        deepLinkScheme,
        isInstalled,
        iconUrl,
        description,
      ];

  @override
  String toString() {
    return 'AvailableWallet(name: $name, installed: $isInstalled)';
  }

  /// Create copy with modifications
  AvailableWallet copyWith({
    String? id,
    String? name,
    String? packageName,
    String? deepLinkScheme,
    bool? isInstalled,
    String? iconUrl,
    String? description,
  }) {
    return AvailableWallet(
      id: id ?? this.id,
      name: name ?? this.name,
      packageName: packageName ?? this.packageName,
      deepLinkScheme: deepLinkScheme ?? this.deepLinkScheme,
      isInstalled: isInstalled ?? this.isInstalled,
      iconUrl: iconUrl ?? this.iconUrl,
      description: description ?? this.description,
    );
  }
}