import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/controller_providers.dart';
import '../providers/name_providers.dart';

class BookingsPage extends ConsumerStatefulWidget {
  const BookingsPage({super.key});

  @override
  ConsumerState<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends ConsumerState<BookingsPage> {
  String? selectedStatus; // null = all
  String? selectedPaymentStatus; // null = all
  DateTime? _startDate;
  DateTime? _endDate;

  void _applyFilters() {
    ref.read(bookingsControllerProvider.notifier).loadBookings(
      status: selectedStatus,
      paymentStatus: selectedPaymentStatus,
      startDate: _startDate,
      endDate: _endDate,
    );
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

  @override
  Widget build(BuildContext context) {
    final bookingsState = ref.watch(bookingsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Bookings")),
      body: Column(
        children: [
          // 🔹 Filter Row
          Padding(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                // Status Dropdown
                DropdownButton<String>(
                  hint: const Text("Status"),
                  value: selectedStatus,
                  items: const [
                    DropdownMenuItem(value: null, child: Text("All")),
                    DropdownMenuItem(value: "pending", child: Text("Pending")),
                    DropdownMenuItem(value: "accepted", child: Text("Accepted")),
                    DropdownMenuItem(value: "completed", child: Text("Completed")),
                    DropdownMenuItem(value: "cancelled", child: Text("Cancelled")),
                  ],
                  onChanged: (val) {
                    setState(() => selectedStatus = val);
                    _applyFilters();
                  },
                ),

                // Payment Dropdown
                DropdownButton<String>(
                  hint: const Text("Payment"),
                  value: selectedPaymentStatus,
                  items: const [
                    DropdownMenuItem(value: null, child: Text("All")),
                    DropdownMenuItem(value: "paid", child: Text("Paid")),
                    DropdownMenuItem(value: "unpaid", child: Text("Unpaid")),
                    DropdownMenuItem(value: "refunded", child: Text("Refunded")),
                    DropdownMenuItem(value: "failed", child: Text("Failed")),
                  ],
                  onChanged: (val) {
                    setState(() => selectedPaymentStatus = val);
                    _applyFilters();
                  },
                ),

                // Date Filter
                OutlinedButton(
                  onPressed: _pickDateRange,
                  child: Text(
                    _startDate == null
                        ? "Select Date Range"
                        : "${_startDate!.toLocal()} → ${_endDate!.toLocal()}",
                  ),
                ),
              ],
            ),
          ),

          // 🔹 Bookings List
          Expanded(
            child: bookingsState.when(
              data: (bookings) {
                if (bookings.isEmpty) {
                  return const Center(child: Text("No bookings found"));
                }

                return ListView.builder(
                  itemCount: bookings.length,
                  itemBuilder: (context, index) {
                    final booking = bookings[index];

                    final userName = ref.watch(userNameProvider(booking.userId));
                    final providerName = ref.watch(providerNameProvider(booking.providerId));
                    final serviceName = ref.watch(serviceNameProvider(booking.serviceId));
                    final subName = ref.watch(subcategoryNameProvider(booking.subcategoryId));

                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            userName.when(
                              data: (name) => Text("User: $name"),
                              loading: () => const Text("User: Loading..."),
                              error: (_, __) => const Text("User: Error"),
                            ),
                            providerName.when(
                              data: (name) => Text("Provider: $name"),
                              loading: () => const Text("Provider: Loading..."),
                              error: (_, __) => const Text("Provider: Error"),
                            ),
                            serviceName.when(
                              data: (name) => Text("Service: $name"),
                              loading: () => const Text("Service: Loading..."),
                              error: (_, __) => const Text("Service: Error"),
                            ),
                            subName.when(
                              data: (name) => Text("Subcategory: $name"),
                              loading: () => const Text("Subcategory: Loading..."),
                              error: (_, __) => const Text("Subcategory: Error"),
                            ),
                            Text("Date: ${booking.date}"),
                            Text("Time: ${booking.time}"),
                            Text("Status: ${booking.status.name}"),
                            Text("Payment: ${booking.paymentStatus.name}"),
                            Text("Amount: ₹${booking.amount.toStringAsFixed(2)}"),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text("Error: $error")),
            ),
          ),
        ],
      ),
    );
  }
}
