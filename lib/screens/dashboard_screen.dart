import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../config/routes.dart';
import '../providers/auth_provider.dart';
import '../providers/room_provider.dart';
import '../providers/expense_provider.dart';
import '../widgets/room_card.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../widgets/notification_badge.dart';
import '../utils/validators.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  final _createRoomNameController = TextEditingController();
  final _joinCodeController = TextEditingController();
  int _selectedStartDate = 1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final roomProvider = context.read<RoomProvider>();
    await roomProvider.loadRooms();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _createRoomNameController.dispose();
    _joinCodeController.dispose();
    super.dispose();
  }

  Future<void> _handleCreateRoom() async {
    if (_createRoomNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a room name')),
      );
      return;
    }

    final roomProvider = context.read<RoomProvider>();
    final room = await roomProvider.createRoom(
      _createRoomNameController.text.trim(),
      _selectedStartDate,
    );

    if (room != null && mounted) {
      _createRoomNameController.clear();
      _tabController.animateTo(0);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Room "${room.name}" created successfully!')),
      );
    }
  }

  Future<void> _handleJoinRoom() async {
    if (_joinCodeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an invite code')),
      );
      return;
    }

    final roomProvider = context.read<RoomProvider>();
    final success = await roomProvider.joinRoom(_joinCodeController.text.trim());

    if (mounted) {
      if (success) {
        _joinCodeController.clear();
        _tabController.animateTo(0);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Successfully joined the room!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(roomProvider.errorMessage ?? 'Failed to join room')),
        );
        roomProvider.clearError();
      }
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<AuthProvider>().logout();
              if (mounted) {
                Navigator.pushReplacementNamed(context, AppRoutes.auth);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildMyRoomsTab(),
                  _buildJoinRoomTab(),
                  _buildCreateRoomTab(),
                ],
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final roomProvider = context.read<RoomProvider>();
          if (roomProvider.rooms.isNotEmpty) {
            Navigator.pushNamed(
              context,
              AppRoutes.addExpense,
              arguments: {'roomId': roomProvider.rooms.first.id},
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Create or join a room first')),
            );
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
        backgroundColor: AppTheme.accentColor,
      ),
    );
  }

  Widget _buildHeader() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, ${authProvider.user?.name ?? 'User'} 👋',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Manage your shared expenses',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              NotificationBadge(
                count: 3,
                onTap: () {},
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _showLogoutDialog,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      authProvider.user?.name.substring(0, 1).toUpperCase() ?? 'U',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search rooms or expenses...',
            prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: AppTheme.primaryColor,
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: AppTheme.textSecondary,
        padding: const EdgeInsets.all(4),
        tabs: const [
          Tab(text: 'My Rooms'),
          Tab(text: 'Join Room'),
          Tab(text: 'Create Room'),
        ],
      ),
    );
  }

  Widget _buildMyRoomsTab() {
    return Consumer2<RoomProvider, ExpenseProvider>(
      builder: (context, roomProvider, expenseProvider, child) {
        if (roomProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (roomProvider.rooms.isEmpty) {
          return _buildEmptyState(
            icon: '🏠',
            title: 'No Rooms Yet',
            subtitle: 'Create a room or join one to get started',
          );
        }

        return RefreshIndicator(
          onRefresh: _loadData,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: roomProvider.rooms.length,
            itemBuilder: (context, index) {
              final room = roomProvider.rooms[index];
              return RoomCard(
                room: room,
                onTap: () {
                  roomProvider.selectRoom(room.id);
                  Navigator.pushNamed(
                    context,
                    AppRoutes.roomDetail,
                    arguments: {'roomId': room.id},
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildJoinRoomTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.pastelBlue,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Text('🔗', style: TextStyle(fontSize: 60)),
                const SizedBox(height: 16),
                Text(
                  'Join a Room',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter the invite code shared by your roommate',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          CustomTextField(
            controller: _joinCodeController,
            label: 'Invite Code',
            hint: 'Enter 6-character code',
            prefixIcon: Icons.vpn_key_outlined,
            textCapitalization: TextCapitalization.characters,
          ),
          const SizedBox(height: 24),
          Consumer<RoomProvider>(
            builder: (context, roomProvider, child) {
              return CustomButton(
                text: 'Join Room',
                onPressed: _handleJoinRoom,
                isLoading: roomProvider.isLoading,
                icon: Icons.login,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCreateRoomTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.pastelGreen,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Text('🏡', style: TextStyle(fontSize: 60)),
                const SizedBox(height: 16),
                Text(
                  'Create a Room',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Set up a new room for your apartment',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          CustomTextField(
            controller: _createRoomNameController,
            label: 'Room Name',
            hint: 'e.g., Sunset Apartment',
            prefixIcon: Icons.home_outlined,
            validator: Validators.validateName,
          ),
          const SizedBox(height: 20),
          _buildStartDatePicker(),
          const SizedBox(height: 24),
          Consumer<RoomProvider>(
            builder: (context, roomProvider, child) {
              return CustomButton(
                text: 'Create Room',
                onPressed: _handleCreateRoom,
                isLoading: roomProvider.isLoading,
                icon: Icons.add_home,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStartDatePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Monthly Cycle Start Date',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'Choose which day of the month your expense cycle starts',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.dividerColor),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: _selectedStartDate,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down),
              items: List.generate(28, (index) {
                final day = index + 1;
                String suffix = 'th';
                if (day == 1 || day == 21) suffix = 'st';
                if (day == 2 || day == 22) suffix = 'nd';
                if (day == 3 || day == 23) suffix = 'rd';
                return DropdownMenuItem(
                  value: day,
                  child: Text('$day$suffix of each month'),
                );
              }),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedStartDate = value);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState({
    required String icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(icon, style: const TextStyle(fontSize: 80)),
          const SizedBox(height: 24),
          Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Text(
        '© 2024 Splitter. All rights reserved.',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }
}