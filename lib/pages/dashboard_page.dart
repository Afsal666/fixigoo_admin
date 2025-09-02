import 'package:fixigoo_admin/pages/banners_page.dart';
import 'package:fixigoo_admin/pages/partners_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/controller_providers.dart';
import '../models/admin_models.dart';
import 'bookings_page.dart';
import 'categories_page.dart';
import 'subcategories_page.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  int _selectedIndex = 0;
  bool _isSidebarCollapsed = false;

  final List<NavigationItem> _navigationItems = [
    NavigationItem(
      title: 'Dashboard',
      icon: Icons.dashboard,
      isSelected: true,
    ),
    NavigationItem(
      title: 'Categories',
      icon: Icons.category,

    ),
    NavigationItem(
      title: 'Subcategories',
      icon: Icons.subdirectory_arrow_right,
    ),
    NavigationItem(
      title: 'Providers',
      icon: Icons.people,
    ),
    NavigationItem(
      title: 'Banners',
      icon: Icons.image,
    ),
    NavigationItem(
      title: 'Bookings',
      icon: Icons.calendar_today,
    ),
    NavigationItem(
      title: 'Users',
      icon: Icons.person,
    ),
    NavigationItem(
      title: 'Reports',
      icon: Icons.analytics,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          _buildSidebar(),
          
          // Main Content
          Expanded(
            child: Column(
              children: [
                // Top App Bar
                _buildAppBar(),
                
                // Main Content Area
                Expanded(
                  child: _buildMainContent(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: _isSidebarCollapsed ? 70 : 250,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          right: BorderSide(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
      ),
      child: Column(
        children: [
          // Logo/Header
          Container(
            height: 80,
            padding: const EdgeInsets.all(16),
            child: _isSidebarCollapsed
                ? Icon(
                    Icons.admin_panel_settings,
                    size: 32,
                    color: Theme.of(context).colorScheme.primary,
                  )
                : Row(
                    children: [
                      Icon(
                        Icons.admin_panel_settings,
                        size: 32,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'FixiGoo Admin',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
          ),
          
          // Navigation Items
          Expanded(
            child: ListView.builder(
              itemCount: _navigationItems.length,
              itemBuilder: (context, index) {
                final item = _navigationItems[index];
                final isSelected = _selectedIndex == index;
                
                return ListTile(
                  leading: Icon(
                    item.icon,
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                  title: _isSidebarCollapsed
                      ? null
                      : Text(
                          item.title,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                  selected: isSelected,
                  selectedTileColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  onTap: () {
                    setState(() {
                      _selectedIndex = index;
                    });
                  },
                );
              },
            ),
          ),
          
          // Collapse Button
          Padding(
            padding: const EdgeInsets.all(16),
            child: IconButton(
              onPressed: () {
                setState(() {
                  _isSidebarCollapsed = !_isSidebarCollapsed;
                });
              },
              icon: Icon(
                _isSidebarCollapsed ? Icons.chevron_right : Icons.chevron_left,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
      ),
      child: Row(
        children: [
          // Page Title
          Text(
            _navigationItems[_selectedIndex].title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const Spacer(),
          
          // User Info and Logout
          Consumer(
            builder: (context, ref, child) {
              final currentUser = ref.watch(currentUserProvider);
              return Row(
                children: [
                  if (currentUser != null) ...[
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: Text(
                        currentUser.email?.substring(0, 1).toUpperCase() ?? 'A',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      currentUser.email ?? 'Admin',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(width: 16),
                  ],
                  IconButton(
                    onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
                    icon: const Icon(Icons.logout),
                    tooltip: 'Logout',
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    switch (_selectedIndex) {
      case 0:
        return const DashboardHomePage();
      case 1:
        return const CategoriesPage();
      case 2:
        return const SubcategoriesPage();
        case 3:
        return const ProvidersPage();
        case 4:
        return const BannersPage();
        case 5:
        return const BookingsPage();
      default:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _navigationItems[_selectedIndex].icon,
                size: 64,
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              Text(
                '${_navigationItems[_selectedIndex].title} Page',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Coming soon...',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        );
    }
  }
}

class NavigationItem {
  final String title;
  final IconData icon;
  final bool isSelected;

  NavigationItem({
    required this.title,
    required this.icon,
    this.isSelected = false,
  });
}

class DashboardHomePage extends ConsumerWidget {
  const DashboardHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Section
          Text(
            'Welcome to FixiGoo Admin',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Here\'s an overview of your platform statistics',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 32),
          
          // Stats Grid
          _buildStatsGrid(ref),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 768;
        final crossAxisCount = isMobile ? 2 : 4;
        final childAspectRatio = isMobile ? 1.2 : 1.5;

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          childAspectRatio: childAspectRatio,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildStatCard(
              title: 'Total Users',
              icon: Icons.people,
              color: Colors.blue,
              provider: usersControllerProvider,
              valueExtractor: (users) => users.length.toString(),
            ),
            _buildStatCard(
              title: 'Total Providers',
              icon: Icons.business,
              color: Colors.green,
              provider: providersControllerProvider,
              valueExtractor: (providers) => providers.length.toString(),
            ),
                         _buildStatCard(
               title: 'Pending Providers',
               icon: Icons.pending,
               color: Colors.orange,
               provider: providersControllerProvider,
               valueExtractor: (providers) => providers.where((p) => p.status == false).length.toString(),
             ),
            _buildStatCard(
              title: 'Total Bookings',
              icon: Icons.calendar_today,
              color: Colors.purple,
              provider: bookingsControllerProvider,
              valueExtractor: (bookings) => bookings.length.toString(),
            ),
            _buildStatCard(
              title: 'Completed Bookings',
              icon: Icons.check_circle,
              color: Colors.teal,
              provider: bookingsControllerProvider,
              valueExtractor: (bookings) => bookings.where((b) => b.status == BookingStatus.completed).length.toString(),
            ),
            _buildStatCard(
              title: 'Total Revenue',
              icon: Icons.attach_money,
              color: Colors.indigo,
              provider: bookingsControllerProvider,
              valueExtractor: (bookings) {
                final completedBookings = bookings.where((b) => b.status == BookingStatus.completed);
                final totalRevenue = completedBookings.fold<double>(0, (sum, booking) => sum + booking.amount);
                return '\$${totalRevenue.toStringAsFixed(2)}';
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard<T>({
    required String title,
    required IconData icon,
    required Color color,
    required StateNotifierProvider<dynamic, AsyncValue<List<T>>> provider,
    required String Function(List<T>) valueExtractor,
  }) {
    return Consumer(
      builder: (context, ref, child) {
        final state = ref.watch(provider);
        
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Icon and Title
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        icon,
                        color: color,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                
                // Value
                state.when(
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (error, stack) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Error',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      Text(
                        error.toString(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  data: (data) => Text(
                    valueExtractor(data as List<T>),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}


