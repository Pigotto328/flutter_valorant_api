class ValorantMap {
  final String uuid;
  final String displayName;
  final String? splash;

  ValorantMap({
    required this.uuid,
    required this.displayName,
    this.splash,
  });

  factory ValorantMap.fromJson(Map<String, dynamic> json) {
    return ValorantMap(
      uuid: json['uuid'] ?? '',
      displayName: json['displayName'] ?? '',
      splash: json['splash'],
    );
  }
}
