// ui/bookings_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/controller_providers.dart';
import '../models/admin_models.dart';

class BookingsPage extends ConsumerStatefulWidget {
  const BookingsPage({super.key});

  @override
  ConsumerState<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends ConsumerState<BookingsPage> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedStatus;
  String? _selectedPaymentStatus;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _loadInitialBookings();
  }

  void _loadInitialBookings() {
    ref.read(bookingsControllerProvider.notifier).loadBookings();
  }

  Future<void> _refreshBookings() async {
    setState(() => _isRefreshing = true);
    try {
      await ref.read(bookingsControllerProvider.notifier).refreshBookings();
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  void _applyFilters() {
    ref.read(bookingsControllerProvider.notifier).loadBookings(
      status: _selectedStatus,
      paymentStatus: _selectedPaymentStatus,
      startDate: _startDate,
      endDate: _endDate,
    );
  }

  void _clearFilters() {
    setState(() {
      _selectedStatus = null;
      _selectedPaymentStatus = null;
      _startDate = null;
      _endDate = null;
      _searchController.clear();
    });
    _loadInitialBookings();
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _applyFilters();
    }
  }

  void _updateBookingStatus(Booking booking, BookingStatus newStatus) {
    final updated = booking.copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
    );
    ref.read(bookingsControllerProvider.notifier).updateBooking(updated);
  }

  void _updatePaymentStatus(Booking booking, PaymentStatus newStatus) {
    final updated = booking.copyWith(
      paymentStatus: newStatus,
      updatedAt: DateTime.now(),
    );
    ref.read(bookingsControllerProvider.notifier).updateBooking(updated);
  }

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return Colors.orange;
      case BookingStatus.accepted:
        return Colors.blue;
      case BookingStatus.completed:
        return Colors.green;
      case BookingStatus.cancelled:
        return Colors.red;
    }
  }

  Color _getPaymentStatusColor(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return Colors.green;
      case PaymentStatus.unpaid:
        return Colors.red;
      case PaymentStatus.refunded:
        return Colors.blue;
      case PaymentStatus.failed:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingsState = ref.watch(bookingsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Bookings'),
        actions: [
          IconButton(
            icon: _isRefreshing
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.refresh),
            onPressed: _isRefreshing ? null : _refreshBookings,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filters Section
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by user, provider, service...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                          : null,
                    ),
                    onChanged: (value) => setState(() {}),
                  ),
                  const SizedBox(height: 16),

                  // Filter Row
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      // Status Filter
                      DropdownButton<String>(
                        hint: const Text('Status'),
                        value: _selectedStatus,
                        items: const [
                          DropdownMenuItem(value: null, child: Text('All Status')),
                          DropdownMenuItem(value: 'pending', child: Text('Pending')),
                          DropdownMenuItem(value: 'accepted', child: Text('Accepted')),
                          DropdownMenuItem(value: 'completed', child: Text('Completed')),
                          DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
                        ],
                        onChanged: (value) {
                          setState(() => _selectedStatus = value);
                          _applyFilters();
                        },
                      ),

                      // Payment Status Filter
                      DropdownButton<String>(
                        hint: const Text('Payment'),
                        value: _selectedPaymentStatus,
                        items: const [
                          DropdownMenuItem(value: null, child: Text('All Payment')),
                          DropdownMenuItem(value: 'paid', child: Text('Paid')),
                          DropdownMenuItem(value: 'unpaid', child: Text('Unpaid')),
                          DropdownMenuItem(value: 'refunded', child: Text('Refunded')),
                          DropdownMenuItem(value: 'failed', child: Text('Failed')),
                        ],
                        onChanged: (value) {
                          setState(() => _selectedPaymentStatus = value);
                          _applyFilters();
                        },
                      ),

                      // Date Range Filter
                      OutlinedButton.icon(
                        onPressed: _pickDateRange,
                        icon: const Icon(Icons.calendar_today),
                        label: Text(
                          _startDate == null
                              ? 'Date Range'
                              : '${_startDate!.day}/${_startDate!.month} - ${_endDate!.day}/${_endDate!.month}',
                        ),
                      ),

                      // Clear Filters
                      if (_selectedStatus != null || _selectedPaymentStatus != null || _startDate != null)
                        OutlinedButton.icon(
                          onPressed: _clearFilters,
                          icon: const Icon(Icons.clear),
                          label: const Text('Clear Filters'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Bookings List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshBookings,
              child: bookingsState.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text('Error: $error', textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _refreshBookings,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
                data: (bookings) {
                  // Apply search filter
                  final filteredBookings = bookings.where((booking) {
                    final query = _searchController.text.toLowerCase();
                    if (query.isEmpty) return true;

                    return booking.userName.toLowerCase().contains(query) ||
                        booking.providerName.toLowerCase().contains(query) ||
                        booking.serviceName.toLowerCase().contains(query) ||
                        booking.subcategoryName.toLowerCase().contains(query);
                  }).toList();

                  if (filteredBookings.isEmpty) {
                    return const Center(child: Text('No bookings found'));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredBookings.length,
                    itemBuilder: (context, index) {
                      final booking = filteredBookings[index];
                      return _BookingCard(
                        booking: booking,
                        onStatusUpdate: (newStatus) => _updateBookingStatus(booking, newStatus),
                        onPaymentUpdate: (newStatus) => _updatePaymentStatus(booking, newStatus),
                        statusColor: _getStatusColor(booking.status),
                        paymentColor: _getPaymentStatusColor(booking.paymentStatus),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Booking booking;
  final Function(BookingStatus) onStatusUpdate;
  final Function(PaymentStatus) onPaymentUpdate;
  final Color statusColor;
  final Color paymentColor;

  const _BookingCard({
    required this.booking,
    required this.onStatusUpdate,
    required this.onPaymentUpdate,
    required this.statusColor,
    required this.paymentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              children: [
                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    booking.status.name.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Payment Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: paymentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: paymentColor),
                  ),
                  child: Text(
                    booking.paymentStatus.name.toUpperCase(),
                    style: TextStyle(
                      color: paymentColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Spacer(),

                // Amount
                Text(
                  '₹${booking.amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.green,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Booking Details
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User & Provider Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow('User:', booking.userName),
                      _buildDetailRow('Provider:', booking.providerName),
                      _buildDetailRow('Service:', booking.serviceName),
                      _buildDetailRow('Subcategory:', booking.subcategoryName),
                    ],
                  ),
                ),

                // Date & Time
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow('Date:', booking.date),
                      _buildDetailRow('Time:', booking.time),
                      _buildDetailRow(
                          'Created:',
                          '${booking.createdAt.day}/${booking.createdAt.month}/${booking.createdAt.year}'
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Actions
            Row(
              children: [
                // Status Actions
                PopupMenuButton<BookingStatus>(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  tooltip: 'Update Status',
                  onSelected: onStatusUpdate,
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: BookingStatus.pending,
                      child: Text('Mark as Pending'),
                    ),
                    const PopupMenuItem(
                      value: BookingStatus.accepted,
                      child: Text('Mark as Accepted'),
                    ),
                    const PopupMenuItem(
                      value: BookingStatus.completed,
                      child: Text('Mark as Completed'),
                    ),
                    const PopupMenuItem(
                      value: BookingStatus.cancelled,
                      child: Text('Mark as Cancelled'),
                    ),
                  ],
                ),

                // Payment Actions
                PopupMenuButton<PaymentStatus>(
                  icon: const Icon(Icons.payment, color: Colors.green),
                  tooltip: 'Update Payment',
                  onSelected: onPaymentUpdate,
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: PaymentStatus.paid,
                      child: Text('Mark as Paid'),
                    ),
                    const PopupMenuItem(
                      value: PaymentStatus.unpaid,
                      child: Text('Mark as Unpaid'),
                    ),
                    const PopupMenuItem(
                      value: PaymentStatus.refunded,
                      child: Text('Mark as Refunded'),
                    ),
                    PopupMenuItem(
                      value: PaymentStatus.failed,
                      child: const Text('Mark as Failed'),
                    ),
                  ],
                ),

                const Spacer(),

                IconButton(
                  onPressed: () {

                  },
                  icon: const Icon(Icons.visibility, color: Colors.grey),
                  tooltip: 'View Details',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87),
          children: [
            TextSpan(
              text: '$label ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}