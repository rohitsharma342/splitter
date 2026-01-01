class Member {
  final String id;
  final String userId;
  final String name;
  final String email;
  final String? avatarUrl;
  final double totalPaid;
  final double balance;
  final DateTime joinedAt;

  Member({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    this.avatarUrl,
    required this.totalPaid,
    required this.balance,
    required this.joinedAt,
  });

  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      avatarUrl: json['avatarUrl'],
      totalPaid: (json['totalPaid'] ?? 0).toDouble(),
      balance: (json['balance'] ?? 0).toDouble(),
      joinedAt: json['joinedAt'] != null
          ? DateTime.parse(json['joinedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'email': email,
      'avatarUrl': avatarUrl,
      'totalPaid': totalPaid,
      'balance': balance,
      'joinedAt': joinedAt.toIso8601String(),
    };
  }

  Member copyWith({
    String? id,
    String? userId,
    String? name,
    String? email,
    String? avatarUrl,
    double? totalPaid,
    double? balance,
    DateTime? joinedAt,
  }) {
    return Member(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      totalPaid: totalPaid ?? this.totalPaid,
      balance: balance ?? this.balance,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}