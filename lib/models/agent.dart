class Agent {
  final String uuid;
  final String displayName;
  final String description;
  final String displayIcon;
  final String? fullPortrait;
  bool isFavorite;

  Agent({
    required this.uuid,
    required this.displayName,
    required this.description,
    required this.displayIcon,
    this.fullPortrait,
    this.isFavorite = false,
  });

  factory Agent.fromJson(Map<String, dynamic> json) {
    return Agent(
      uuid: json['uuid'] ?? '',
      displayName: json['displayName'] ?? '',
      description: json['description'] ?? '',
      displayIcon: json['displayIcon'] ?? '',
      fullPortrait: json['fullPortrait'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uuid': uuid,
      'displayName': displayName,
      'description': description,
      'displayIcon': displayIcon,
      'fullPortrait': fullPortrait,
      'isFavorite': isFavorite,
    };
  }

  factory Agent.fromMap(Map<dynamic, dynamic> map) {
    return Agent(
      uuid: map['uuid'] ?? '',
      displayName: map['displayName'] ?? '',
      description: map['description'] ?? '',
      displayIcon: map['displayIcon'] ?? '',
      fullPortrait: map['fullPortrait'],
      isFavorite: map['isFavorite'] ?? false,
    );
  }
}
