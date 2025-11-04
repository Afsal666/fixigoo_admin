
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/controller_providers.dart';
import '../models/admin_models.dart';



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
        final crossAxisCount = isMobile ? 3 : 6;
        final childAspectRatio = isMobile ? 1.3: 1.2;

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
              provider: pendingProvidersControllerProvider,
              valueExtractor: (providers) => providers.length.toString(),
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
                    valueExtractor(data),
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


