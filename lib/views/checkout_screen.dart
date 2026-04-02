import 'dart:async';
import 'dart:convert';
import 'package:final_ecommerce/controller/cart_controller.dart';
import 'package:final_ecommerce/views/mainview.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:http/http.dart' as http;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class CheckoutScreen extends StatefulWidget {
  final double totalAmount;
  final String? orderId;

  const CheckoutScreen({super.key, required this.totalAmount, this.orderId});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool isLoading = false;
  Timer? _pollTimer;
  bool _dialogOpen = false;

  static const String baseUrl = "http://10.0.2.2:5000";

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _processPayment() async {
    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/payment/create-aba-transaction"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "amount": widget.totalAmount.toStringAsFixed(2),
          "orderId": widget.orderId,
          "firstname": "Test",
          "lastname": "User",
          "email": "test@test.com",
          "phone": "012345678",
        }),
      );

      final data = jsonDecode(response.body);
      debugPrint("CHECK STATUS RESPONSE: $data");
      if (response.statusCode == 200 && data["success"] == true) {
        final String tranId = data["tran_id"]?.toString() ?? "";
        final String qrString = data["qr_string"]?.toString() ?? "";
        final String? deepLink = data["abapay_deeplink"]?.toString();

        if (tranId.isEmpty || qrString.isEmpty) {
          throw Exception("Missing transaction or QR data from server");
        }

        if (!mounted) return;

        _showQRDialog(qrData: qrString, tranId: tranId, deepLink: deepLink);

        _startPolling(tranId);
      } else {
        throw Exception(
          data["message"]?.toString() ??
              data["error"]?.toString() ??
              jsonEncode(data),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Payment Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _startPolling(String tranId) {
    _pollTimer?.cancel();

    _pollTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      try {
        final response = await http.post(
          Uri.parse("$baseUrl/api/payment/check-status"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({"tran_id": tranId}),
        );

        if (response.statusCode != 200) return;

        final data = jsonDecode(response.body);
        debugPrint("CHECK STATUS RESPONSE: $data");

       
        final dynamic rawStatus = data["status"];
        final String statusCode = rawStatus?.toString() ?? "";

        final String description =
            data["description"]?.toString().toLowerCase() ?? "";

        final String paymentStatus =
            data["payment_status"]?.toString().toLowerCase() ?? "";

        final String nestedMessage = data["status"] is Map
            ? (data["status"]["message"]?.toString().toLowerCase() ?? "")
            : "";

        final bool isPaid =
            statusCode == "0" ||
            statusCode == "00" ||
            description.contains("approved") ||
            description.contains("success") ||
            paymentStatus.contains("approved") ||
            paymentStatus.contains("paid") ||
            nestedMessage.contains("approved") ||
            nestedMessage.contains("success");

        if (isPaid) {
  timer.cancel();
  _pollTimer = null;

  if (_dialogOpen && mounted) {
    Navigator.of(context, rootNavigator: true).pop();
    _dialogOpen = false;
  }

  if (!mounted) return;

  
  Get.find<CartController>().clearCart();

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text("Payment successful"),
      backgroundColor: Colors.green,
    ),
  );

  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(
      builder: (context) => const MainLayout(),
    ),
    (route) => false,
  );
}
      } catch (e) {
        debugPrint("Polling error: $e");
      }
    });
  }

  void _showQRDialog({
    required String qrData,
    required String tranId,
    String? deepLink,
  }) {
    _dialogOpen = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF121212),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.qr_code_2_rounded,
                  color: Colors.orange,
                  size: 30,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                "Scan to Pay",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Use ABA Mobile or ABA Simulator to scan this payment QR.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.70),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: SizedBox(
                  width: 220,
                  height: 220,
                  child: QrImageView(
                    data: qrData,
                    version: QrVersions.auto,
                    size: 220,
                    backgroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Text(
                      "Transaction ID",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.60),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SelectableText(
                      tranId,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.orange,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text(
                            "Waiting for payment...",
                            style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (deepLink != null && deepLink.isNotEmpty)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final uri = Uri.parse(deepLink);
                      final canLaunch = await canLaunchUrl(uri);

                      if (canLaunch) {
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: const Text(
                      "Open ABA App",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    _pollTimer?.cancel();
                    _pollTimer = null;
                    Navigator.of(dialogContext, rootNavigator: true).pop();
                    _dialogOpen = false;
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: Colors.white.withOpacity(0.15)),
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    "Close",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).then((_) {
      _dialogOpen = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          "KHQR Payment",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.qr_code, size: 50, color: Colors.orange),
                        SizedBox(height: 12),
                        Text(
                          "ABA KHQR Payment",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          "Tap the button below to generate QR and pay.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Total To Pay",
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                        Text(
                          "\$${widget.totalAmount.toStringAsFixed(2)}",
                          style: const TextStyle(
                            color: Colors.orange,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      minimumSize: const Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _processPayment,
                    child: const Text(
                      "Next",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
