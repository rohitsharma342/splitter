import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/room.dart';
import '../models/member.dart';

class RoomProvider with ChangeNotifier {
  List<Room> _rooms = [];
  Room? _selectedRoom;
  bool _isLoading = false;
  String? _errorMessage;

  List<Room> get rooms => _rooms;
  Room? get selectedRoom => _selectedRoom;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  RoomProvider() {
    _loadStaticRooms();
  }

  void _loadStaticRooms() {
    _rooms = [
      Room(
        id: 'room_001',
        name: 'Sunset Apartment',
        inviteCode: 'SUN2024',
        monthlyStartDate: 1,
        members: [
          Member(
            id: 'member_001',
            userId: 'user_001',
            name: 'John Doe',
            email: 'john@example.com',
            totalPaid: 450.00,
            balance: 75.00,
            joinedAt: DateTime.now().subtract(const Duration(days: 30)),
          ),
          Member(
            id: 'member_002',
            userId: 'user_002',
            name: 'Jane Smith',
            email: 'jane@example.com',
            totalPaid: 325.00,
            balance: -50.00,
            joinedAt: DateTime.now().subtract(const Duration(days: 28)),
          ),
          Member(
            id: 'member_003',
            userId: 'user_003',
            name: 'Mike Johnson',
            email: 'mike@example.com',
            totalPaid: 375.00,
            balance: -25.00,
            joinedAt: DateTime.now().subtract(const Duration(days: 25)),
          ),
        ],
        totalExpenses: 1150.00,
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
        createdBy: 'user_001',
      ),
      Room(
        id: 'room_002',
        name: 'Downtown Loft',
        inviteCode: 'DWN2024',
        monthlyStartDate: 15,
        members: [
          Member(
            id: 'member_004',
            userId: 'user_001',
            name: 'John Doe',
            email: 'john@example.com',
            totalPaid: 600.00,
            balance: 100.00,
            joinedAt: DateTime.now().subtract(const Duration(days: 45)),
          ),
          Member(
            id: 'member_005',
            userId: 'user_004',
            name: 'Sarah Wilson',
            email: 'sarah@example.com',
            totalPaid: 400.00,
            balance: -100.00,
            joinedAt: DateTime.now().subtract(const Duration(days: 40)),
          ),
        ],
        totalExpenses: 1000.00,
        createdAt: DateTime.now().subtract(const Duration(days: 90)),
        createdBy: 'user_001',
      ),
    ];
  }

  Future<void> loadRooms() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));
    _loadStaticRooms();
    
    _isLoading = false;
    notifyListeners();
  }

  void selectRoom(String roomId) {
    _selectedRoom = _rooms.firstWhere(
      (room) => room.id == roomId,
      orElse: () => _rooms.first,
    );
    notifyListeners();
  }

  Future<Room?> createRoom(String name, int monthlyStartDate) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final newRoom = Room(
      id: 'room_${const Uuid().v4()}',
      name: name,
      inviteCode: _generateInviteCode(),
      monthlyStartDate: monthlyStartDate,
      members: [
        Member(
          id: 'member_${const Uuid().v4()}',
          userId: 'user_001',
          name: 'John Doe',
          email: 'john@example.com',
          totalPaid: 0,
          balance: 0,
          joinedAt: DateTime.now(),
        ),
      ],
      totalExpenses: 0,
      createdAt: DateTime.now(),
      createdBy: 'user_001',
    );

    _rooms.add(newRoom);
    _selectedRoom = newRoom;
    _isLoading = false;
    notifyListeners();

    return newRoom;
  }

  Future<bool> joinRoom(String inviteCode) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final roomIndex = _rooms.indexWhere(
      (room) => room.inviteCode.toUpperCase() == inviteCode.toUpperCase(),
    );

    if (roomIndex != -1) {
      final room = _rooms[roomIndex];
      final newMember = Member(
        id: 'member_${const Uuid().v4()}',
        userId: 'user_001',
        name: 'John Doe',
        email: 'john@example.com',
        totalPaid: 0,
        balance: 0,
        joinedAt: DateTime.now(),
      );

      final updatedMembers = [...room.members, newMember];
      _rooms[roomIndex] = room.copyWith(members: updatedMembers);
      
      _isLoading = false;
      notifyListeners();
      return true;
    }

    _isLoading = false;
    _errorMessage = 'Invalid invite code';
    notifyListeners();
    return false;
  }

  Future<bool> sendInvite(String roomId, String email) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return true;
  }

  String _generateInviteCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return List.generate(6, (index) {
      return chars[(DateTime.now().millisecondsSinceEpoch + index) % chars.length];
    }).join();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}