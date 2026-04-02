import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../service/auth_service.dart';
import 'welcome_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String name = "Loading...";
  String email = "Loading...";

  
  String selectedPaymentMethod = "Credit Card";

  static const String baseUrl = "http://10.0.2.2:5000";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    final userData = await AuthService.getUser();
    setState(() {
      name = userData['name'] ?? "Admin";
      email = userData['email'] ?? "admin@gmail.com";
    });
  }

  Future<List<dynamic>> _fetchMyOrders() async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse("$baseUrl/api/orders/my-orders"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(response.body);
    }
  }



  void _showPaymentOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Select Payment Method",
                    style: TextStyle(
                      color: Colors.orange,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _paymentTile(
                    context,
                    setModalState,
                    Icons.credit_card,
                    "Credit Card",
                    "Visa / MasterCard",
                  ),
                  _paymentTile(
                    context,
                    setModalState,
                    Icons.account_balance_wallet,
                    "Debit Card",
                    "Local Bank Cards",
                  ),
                  _paymentTile(
                    context,
                    setModalState,
                    Icons.qr_code_scanner,
                    "KHQR",
                    "Bakong / Any Bank App",
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _paymentTile(
    BuildContext context,
    StateSetter setModalState,
    IconData icon,
    String title,
    String subtitle,
  ) {
    return ListTile(
      leading: Icon(icon, color: Colors.orange, size: 30),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: Colors.white54, fontSize: 12),
      ),
    
      trailing: Radio<String>(
        value: title,
        groupValue: selectedPaymentMethod,
        activeColor: Colors.orange,
        onChanged: (String? value) {
          setModalState(() => selectedPaymentMethod = value!);
          setState(() {}); 
        },
      ),
      onTap: () {
        setModalState(() => selectedPaymentMethod = title);
        setState(() {});
      },
    );
  }



  void _showOrderHistoryDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.grey[900],
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: SizedBox(
          width: double.maxFinite,
          height: MediaQuery.of(context).size.height * 0.7,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.history, color: Colors.orange),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        "Order History",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white70),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: FutureBuilder<List<dynamic>>(
                    future: _fetchMyOrders(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Colors.orange,
                          ),
                        );
                      }
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            "Error fetching orders",
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                        );
                      }
                      final orders = snapshot.data ?? [];
                      if (orders.isEmpty) {
                        return const Center(
                          child: Text(
                            "No orders yet",
                            style: TextStyle(color: Colors.white70),
                          ),
                        );
                      }
                      return ListView.builder(
                        itemCount: orders.length,
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          final products = order["products"] ?? [];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1A1A1A),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.white10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Order ID: ${order['_id']}",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  "Status: ${order['status']}",
                                  style: const TextStyle(
                                    color: Colors.orange,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Divider(color: Colors.white10),
                                ...products
                                    .map<Widget>(
                                      (p) => Text(
                                        "- ${p['name']} x${p['quantity']}",
                                        style: const TextStyle(
                                          color: Colors.white70,
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void handleLogout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 30),
              const Center(
                child: CircleAvatar(
                  radius: 55,
                  backgroundColor: Color(0xFF1E1E1E),
                  backgroundImage: NetworkImage(
                    "https://thumbs.dreamstime.com/b/sean-combs-cannes-france-may-p-diddy-gala-screening-lawless-competition-th-festival-de-picture-paul-smith-176309894.jpg?w=768",
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                email,
                style: const TextStyle(color: Colors.white54, fontSize: 16),
              ),
              const SizedBox(height: 30),
              _item(
                Icons.history,
                "Order History",
                onTap: _showOrderHistoryDialog,
              ),
              _item(
                Icons.payment,
                "Payment Methods",
                onTap: () => _showPaymentOptions(context),
              ),
              _item(Icons.lock_outline, "Change Password", onTap: () {}),
              const SizedBox(height: 40),
              SizedBox(
                width: 150,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  onPressed: handleLogout,
                  child: const Text(
                    "Logout",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(IconData icon, String title, {VoidCallback? onTap}) => ListTile(
    onTap: onTap,
    leading: Icon(icon, color: Colors.orange),
    title: Text(title, style: const TextStyle(color: Colors.white)),
    trailing: const Icon(
      Icons.arrow_forward_ios,
      size: 14,
      color: Colors.white24,
    ),
  );
}
