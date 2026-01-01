import 'member.dart';

class Room {
  final String id;
  final String name;
  final String inviteCode;
  final int monthlyStartDate;
  final List<Member> members;
  final double totalExpenses;
  final DateTime createdAt;
  final String createdBy;

  Room({
    required this.id,
    required this.name,
    required this.inviteCode,
    required this.monthlyStartDate,
    required this.members,
    required this.totalExpenses,
    required this.createdAt,
    required this.createdBy,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      inviteCode: json['inviteCode'] ?? '',
      monthlyStartDate: json['monthlyStartDate'] ?? 1,
      members: (json['members'] as List<dynamic>?)
              ?.map((m) => Member.fromJson(m))
              .toList() ??
          [],
      totalExpenses: (json['totalExpenses'] ?? 0).toDouble(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      createdBy: json['createdBy'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'inviteCode': inviteCode,
      'monthlyStartDate': monthlyStartDate,
      'members': members.map((m) => m.toJson()).toList(),
      'totalExpenses': totalExpenses,
      'createdAt': createdAt.toIso8601String(),
      'createdBy': createdBy,
    };
  }

  Room copyWith({
    String? id,
    String? name,
    String? inviteCode,
    int? monthlyStartDate,
    List<Member>? members,
    double? totalExpenses,
    DateTime? createdAt,
    String? createdBy,
  }) {
    return Room(
      id: id ?? this.id,
      name: name ?? this.name,
      inviteCode: inviteCode ?? this.inviteCode,
      monthlyStartDate: monthlyStartDate ?? this.monthlyStartDate,
      members: members ?? this.members,
      totalExpenses: totalExpenses ?? this.totalExpenses,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
    );
  }
}