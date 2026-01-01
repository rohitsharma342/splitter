import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../config/routes.dart';
import '../models/expense.dart';
import '../providers/room_provider.dart';
import '../providers/expense_provider.dart';
import '../widgets/expense_tile.dart';
import '../widgets/member_tile.dart';
import '../widgets/invite_modal.dart';
import '../widgets/summary_chart.dart';

class RoomDetailScreen extends StatefulWidget {
  final String roomId;

  const RoomDetailScreen({super.key, required this.roomId});

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final roomProvider = context.read<RoomProvider>();
    final expenseProvider = context.read<ExpenseProvider>();
    
    roomProvider.selectRoom(widget.roomId);
    await expenseProvider.loadExpenses(widget.roomId);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showInviteModal() {
    final room = context.read<RoomProvider>().selectedRoom;
    if (room != null) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => InviteModal(room: room),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<RoomProvider, ExpenseProvider>(
      builder: (context, roomProvider, expenseProvider, child) {
        final room = roomProvider.selectedRoom;
        if (room == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final expenses = expenseProvider.getExpensesByRoom(room.id);
        final totalExpenses = expenseProvider.getTotalExpenses(room.id);

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(room.name, room.monthlyStartDate, totalExpenses),
                _buildTabBar(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildExpensesTab(expenses, expenseProvider),
                      _buildMembersTab(room.members),
                      _buildSummaryTab(expenseProvider),
                      _buildHistoryTab(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.addExpense,
                arguments: {'roomId': room.id},
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Expense'),
            backgroundColor: AppTheme.accentColor,
          ),
        );
      },
    );
  }

  Widget _buildHeader(String name, int startDate, double totalExpenses) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Text(
                      'Cycle starts on day $startDate',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _showInviteModal,
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.person_add, color: AppTheme.primaryColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total This Month',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${totalExpenses.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () {
                    final room = context.read<RoomProvider>().selectedRoom;
                    if (room != null) {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.monthlyReport,
                        arguments: {
                          'roomId': room.id,
                          'roomName': room.name,
                        },
                      );
                    }
                  },
                  icon: const Icon(Icons.download, color: Colors.white),
                  label: const Text('Report', style: TextStyle(color: Colors.white)),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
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
        labelStyle: const TextStyle(fontSize: 12),
        tabs: const [
          Tab(text: 'Expenses'),
          Tab(text: 'Members'),
          Tab(text: 'Summary'),
          Tab(text: 'History'),
        ],
      ),
    );
  }

  Widget _buildExpensesTab(List<Expense> expenses, ExpenseProvider expenseProvider) {
    return Column(
      children: [
        _buildCategoryFilter(expenseProvider),
        Expanded(
          child: expenses.isEmpty
              ? _buildEmptyState('💸', 'No Expenses', 'Add your first expense')
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: expenses.length,
                  itemBuilder: (context, index) {
                    return ExpenseTile(expense: expenses[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildCategoryFilter(ExpenseProvider expenseProvider) {
    return Container(
      height: 50,
      margin: const EdgeInsets.only(top: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _buildFilterChip(
            label: 'All',
            isSelected: expenseProvider.selectedCategory == null,
            onSelected: () => expenseProvider.setSelectedCategory(null),
          ),
          ...ExpenseCategory.values.map((category) {
            return _buildFilterChip(
              label: '${category.icon} ${category.displayName}',
              isSelected: expenseProvider.selectedCategory == category,
              onSelected: () => expenseProvider.setSelectedCategory(category),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onSelected(),
        selectedColor: AppTheme.primaryColor,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppTheme.textPrimary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
        backgroundColor: AppTheme.surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? AppTheme.primaryColor : AppTheme.dividerColor,
          ),
        ),
      ),
    );
  }

  Widget _buildMembersTab(List members) {
    if (members.isEmpty) {
      return _buildEmptyState('👥', 'No Members', 'Invite your roommates');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: members.length,
      itemBuilder: (context, index) {
        return MemberTile(member: members[index]);
      },
    );
  }

  Widget _buildSummaryTab(ExpenseProvider expenseProvider) {
    final room = context.read<RoomProvider>().selectedRoom;
    if (room == null) return const SizedBox();

    final categoryData = expenseProvider.getExpensesByCategory(room.id);
    final personData = expenseProvider.getExpensesByPerson(room.id);
    final dailyData = expenseProvider.getDailyExpenses(room.id);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Expenses by Category',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          SummaryChart(
            type: ChartType.pie,
            data: categoryData.map((key, value) => MapEntry(key.displayName, value)),
          ),
          const SizedBox(height: 32),
          Text(
            'Expenses by Person',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          SummaryChart(
            type: ChartType.bar,
            data: personData,
          ),
          const SizedBox(height: 32),
          Text(
            'Daily Spending',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          SummaryChart(
            type: ChartType.line,
            data: dailyData.map((key, value) => MapEntry('Day $key', value)),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📜', style: TextStyle(fontSize: 60)),
          const SizedBox(height: 16),
          Text(
            'Previous Months',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'View archived expenses from previous billing cycles',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildHistoryItem('October 2024', 1250.00, true),
          _buildHistoryItem('September 2024', 980.50, true),
          _buildHistoryItem('August 2024', 1120.75, true),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(String month, double total, bool isLocked) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.pastelPurple,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isLocked ? Icons.lock : Icons.lock_open,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  month,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  '\$${total.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String icon, String title, String subtitle) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(icon, style: const TextStyle(fontSize: 60)),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}