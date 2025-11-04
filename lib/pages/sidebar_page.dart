import 'package:fixigoo_admin/pages/add_service_areas.dart';
import 'package:fixigoo_admin/pages/banners_page.dart';
import 'package:fixigoo_admin/pages/partners_page.dart';
import 'package:fixigoo_admin/pages/service_templates_management.dart';
import 'package:fixigoo_admin/pages/users_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/controller_providers.dart';
import '../models/admin_models.dart';
import 'bookings_page.dart';
import 'categories_page.dart';
import 'dashboard_page.dart';
import 'subcategories_page.dart';

class SidebarPage extends ConsumerStatefulWidget {
  const SidebarPage({super.key});

  @override
  ConsumerState<SidebarPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<SidebarPage> {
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
    ), NavigationItem(
      title: 'Users',
      icon: Icons.person,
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
      title: 'Service Area',
      icon: Icons.area_chart,
    ),
    NavigationItem(
      title: 'AdminServicePage',
      icon: Icons.home_repair_service,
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
        return const UsersPage();
      case 5:
        return const BannersPage();
      case 6:
        return const BookingsPage();
      case 7:
        return const ServiceAreaAdminPage();
      case 8:
        return const AdminServicePage();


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