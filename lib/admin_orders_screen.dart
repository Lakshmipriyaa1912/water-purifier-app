
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'ai_image_generator_screen.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() =>
      _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  int selectedIndex = 0;

  final List<String> menuItems = [
    'Orders',
    'Customers',
    'Delivery',
    'Products',
    'Services',
    'Dealers',
    'AI Generator',
  ];

  final List<IconData> menuIcons = [
    Icons.shopping_bag_outlined,
    Icons.people_outline,
    Icons.local_shipping_outlined,
    Icons.inventory_2_outlined,
    Icons.build_outlined,
    Icons.store_outlined,
    Icons.auto_awesome,
  ];

  final List<String> statuses = [
    'PLACED',
    'CONFIRMED',
    'SHIPPED',
    'DELIVERED',
    'CANCELLED',
  ];

  Future<void> updateStatus(
    String orderId,
    String status,
  ) async {
    await FirebaseFirestore.instance
        .collection('orders')
        .doc(orderId)
        .update({'orderStatus': status});
  }

  Future<void> updateDealerStatus(
    String dealerId,
    String status,
  ) async {
    await FirebaseFirestore.instance
        .collection('dealers')
        .doc(dealerId)
        .update({'status': status});
  }

  Color statusColor(String status) {
    switch (status) {
      case 'DELIVERED':
        return Colors.green;
      case 'SHIPPED':
        return Colors.indigo;
      case 'CONFIRMED':
        return Colors.blue;
      case 'CANCELLED':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(menuItems.length, (index) {
                  final selected = selectedIndex == index;

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        setState(() {
                          selectedIndex = index;
                        });
                      },
                      child: Container(
                        width: 85,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 3,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? Colors.blue
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              menuIcons[index],
                              color: selected
                                  ? Colors.white
                                  : Colors.blue,
                              size: 23,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              menuItems[index],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          Expanded(child: buildSelectedSection()),
        ],
      ),
    );
  }

  // SELECT DASHBOARD SECTION

  Widget buildSelectedSection() {
    if (selectedIndex == 4) {
      return buildServiceBookings();
    }

    if (selectedIndex == 5) {
      return buildDealers();
    }

    if (selectedIndex == 6) {
      return const AIImageGeneratorScreen();
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Error: ${snapshot.error}'),
          );
        }

        final orders = snapshot.data?.docs ?? [];

        if (selectedIndex == 0 || selectedIndex == 2) {
          return buildOrders(orders);
        }

        if (selectedIndex == 1) {
          return buildCustomers(orders);
        }

        return buildProducts(orders);
      },
    );
  }

  // ORDERS SECTION

  Widget buildOrders(List<QueryDocumentSnapshot> orders) {
    if (orders.isEmpty) {
      return const Center(child: Text('No customer orders'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order =
            orders[index].data() as Map<String, dynamic>;

        return buildOrderCard(orders[index].id, order);
      },
    );
  }

  Widget detailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: Colors.blue),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildOrderCard(
    String orderId,
    Map<String, dynamic> order,
  ) {
    final items = order['items'] as List? ?? [];
    final currentStatus = order['orderStatus'] ?? 'PLACED';

    return Card(
      elevation: 3,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            color: Colors.blue,
            child: Row(
              children: [
                const Icon(
                  Icons.receipt_long,
                  color: Colors.white,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Order ID: $orderId',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    currentStatus.toString(),
                    style: TextStyle(
                      color: statusColor(currentStatus.toString()),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Customer Details',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 13),
                detailRow(
                  Icons.person_outline,
                  'Customer: ${order['customerName'] ?? 'N/A'}',
                ),
                detailRow(
                  Icons.phone_outlined,
                  'Phone: ${order['phoneNumber'] ?? order['phone'] ?? 'N/A'}',
                ),
                detailRow(
                  Icons.location_on_outlined,
                  'Address: ${order['deliveryAddress'] ?? order['address'] ?? 'N/A'}',
                ),
                if (order['orderType'] == 'Dealer')
                  detailRow(
                    Icons.store_outlined,
                    'Order Type: Dealer Bulk Order',
                  ),
                const Divider(height: 25),
                const Text(
                  'Ordered Products',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                if (items.isEmpty)
                  const Text('No product details available'),
                ...items.map((item) {
                  final product =
                      Map<String, dynamic>.from(item as Map);

                  final name = product['productName'] ??
                      product['name'] ??
                      product['title'] ??
                      'Water Purifier';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.water_drop,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            name.toString(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          'x ${product['quantity'] ?? 1}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const Divider(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Amount',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '₹${order['totalAmount'] ?? 0}',
                      style: const TextStyle(
                        fontSize: 19,
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                detailRow(
                  Icons.payment,
                  'Payment: ${order['paymentStatus'] ?? 'N/A'}',
                ),
                const SizedBox(height: 8),
                const Text(
                  'Update Delivery Status',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 9),
                DropdownButtonFormField<String>(
                  value: statuses.contains(currentStatus)
                      ? currentStatus
                      : 'PLACED',
                  isExpanded: true,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.blue.shade50,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: statuses.map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(
                        status,
                        style: TextStyle(
                          color: statusColor(status),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) async {
                    if (value == null) return;

                    try {
                      await updateStatus(orderId, value);

                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.green,
                          content: Text('Status updated to $value'),
                        ),
                      );
                    } catch (e) {
                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $e')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // CUSTOMERS SECTION

  Widget buildCustomers(List<QueryDocumentSnapshot> orders) {
    if (orders.isEmpty) {
      return const Center(child: Text('No customers found'));
    }

    return ListView(
      padding: const EdgeInsets.all(12),
      children: orders.map((doc) {
        final order = doc.data() as Map<String, dynamic>;

        return Card(
          color: Colors.white,
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.blue,
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: Text(order['customerName'] ?? 'Unknown'),
            subtitle: Text(
              'Phone: ${order['phoneNumber'] ?? order['phone'] ?? 'N/A'}\n'
              'Address: ${order['deliveryAddress'] ?? order['address'] ?? 'N/A'}',
            ),
          ),
        );
      }).toList(),
    );
  }

  // PRODUCTS SECTION

  Widget buildProducts(List<QueryDocumentSnapshot> orders) {
    if (orders.isEmpty) {
      return const Center(child: Text('No products ordered'));
    }

    return ListView(
      padding: const EdgeInsets.all(12),
      children: orders.expand((doc) {
        final order = doc.data() as Map<String, dynamic>;
        final items = order['items'] as List? ?? [];

        return items.map((item) {
          final product =
              Map<String, dynamic>.from(item as Map);

          return Card(
            color: Colors.white,
            child: ListTile(
              leading: const Icon(
                Icons.water_drop,
                color: Colors.blue,
              ),
              title: Text(
                product['productName'] ??
                    product['name'] ??
                    product['title'] ??
                    'Water Purifier',
              ),
              subtitle: Text(
                'Quantity: ${product['quantity'] ?? 1}',
              ),
            ),
          );
        });
      }).toList(),
    );
  }

  // SERVICE BOOKINGS SECTION

  Widget buildServiceBookings() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('service_bookings')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Error: ${snapshot.error}'),
          );
        }

        final bookings = snapshot.data?.docs ?? [];

        if (bookings.isEmpty) {
          return const Center(
            child: Text('No service bookings found'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(14),
          itemCount: bookings.length,
          itemBuilder: (context, index) {
            final booking = bookings[index];

            return buildServiceBookingCard(
              booking.id,
              booking.data() as Map<String, dynamic>,
            );
          },
        );
      },
    );
  }

  Widget buildServiceBookingCard(
    String bookingId,
    Map<String, dynamic> booking,
  ) {
    final currentStatus = booking['status'] ?? 'Pending';

    final serviceStatuses = [
      'Pending',
      'Accepted',
      'Completed',
      'Cancelled',
    ];

    Color color;

    switch (currentStatus) {
      case 'Completed':
        color = Colors.green;
        break;
      case 'Accepted':
        color = Colors.blue;
        break;
      case 'Cancelled':
        color = Colors.red;
        break;
      default:
        color = Colors.orange;
    }

    return Card(
      elevation: 3,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.build_circle_outlined,
                  color: Colors.blue,
                  size: 25,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Service Booking',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    currentStatus,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 25),
            detailRow(
              Icons.confirmation_number_outlined,
              'Booking ID: $bookingId',
            ),
            detailRow(
              Icons.person_outline,
              'Customer: ${booking['customerName'] ?? 'N/A'}',
            ),
            detailRow(
              Icons.phone_outlined,
              'Phone: ${booking['phone'] ?? 'N/A'}',
            ),
            detailRow(
              Icons.water_drop_outlined,
              'Product: ${booking['productName'] ?? 'N/A'}',
            ),
            detailRow(
              Icons.miscellaneous_services,
              'Service: ${booking['serviceType'] ?? 'N/A'}',
            ),
            detailRow(
              Icons.location_on_outlined,
              'Address: ${booking['address'] ?? 'N/A'}',
            ),
            const SizedBox(height: 12),
            const Text(
              'Update Booking Status',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: serviceStatuses.contains(currentStatus)
                  ? currentStatus
                  : 'Pending',
              isExpanded: true,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.blue.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              items: serviceStatuses.map((status) {
                return DropdownMenuItem<String>(
                  value: status,
                  child: Text(
                    status,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) async {
                if (value == null) return;

                try {
                  await FirebaseFirestore.instance
                      .collection('service_bookings')
                      .doc(bookingId)
                      .update({'status': value});

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: Colors.green,
                      content: Text(
                        'Booking status updated to $value',
                      ),
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // DEALERS SECTION

  Widget buildDealers() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('dealers')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Error: ${snapshot.error}'),
          );
        }

        final dealers = snapshot.data?.docs ?? [];

        if (dealers.isEmpty) {
          return const Center(
            child: Text('No dealer registrations found'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: dealers.length,
          itemBuilder: (context, index) {
            final doc = dealers[index];
            final dealer =
                doc.data() as Map<String, dynamic>;

            final name = dealer['name'] ?? 'Unknown';
            final email = dealer['email'] ?? 'N/A';
            final status = dealer['status'] ?? 'Pending';

            final isPending = status == 'Pending';
            final isApproved = status == 'Approved';

            return Card(
              elevation: 3,
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Colors.blue,
                          child: Icon(
                            Icons.store,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            name.toString(),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    detailRow(
                      Icons.email_outlined,
                      'Email: $email',
                    ),
                    detailRow(
                      Icons.badge_outlined,
                      'Dealer ID: ${doc.id}',
                    ),
                    Row(
                      children: [
                        const Text(
                          'Status: ',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          status.toString(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isApproved
                                ? Colors.green
                                : status == 'Rejected'
                                    ? Colors.red
                                    : Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    if (isPending) ...[
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.check),
                              label: const Text('Approve'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () async {
                                try {
                                  await updateDealerStatus(
                                    doc.id,
                                    'Approved',
                                  );

                                  if (!mounted) return;

                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Dealer approved successfully',
                                      ),
                                    ),
                                  );
                                } catch (e) {
                                  if (!mounted) return;

                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    SnackBar(
                                      content: Text('Error: $e'),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.close),
                              label: const Text('Reject'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () async {
                                try {
                                  await updateDealerStatus(
                                    doc.id,
                                    'Rejected',
                                  );

                                  if (!mounted) return;

                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Dealer rejected',
                                      ),
                                    ),
                                  );
                                } catch (e) {
                                  if (!mounted) return;

                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    SnackBar(
                                      content: Text('Error: $e'),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
