class Player {
  final int id;
  final String firstName;
  final String lastName;
  final String team;
  final String position;

  const Player({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.team,
    required this.position,
  });

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: (json['id'] as num).toInt(),
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      team: json['team'] as String? ?? '',
      position: json['position'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'team': team,
        'position': position,
      };

  Player copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? team,
    String? position,
  }) {
    return Player(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      team: team ?? this.team,
      position: position ?? this.position,
    );
  }
}
