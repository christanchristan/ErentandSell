import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/house.dart';

class OwnerPaymentPage extends StatefulWidget {
  final List<String> imageUrls;
  final List<String> videoUrls;
  final Map<String, dynamic> houseFormData;
  final VoidCallback onPaymentSuccess;
  final int videoPrice;
  const OwnerPaymentPage({
    Key? key,
    required this.imageUrls,
    required this.videoUrls,
    required this.houseFormData,
    required this.onPaymentSuccess,
    required this.videoPrice,
  }) : super(key: key);

  @override
  State<OwnerPaymentPage> createState() => _OwnerPaymentPageState();
}

class _OwnerPaymentPageState extends State<OwnerPaymentPage> {
  bool freeTrialSelected = false;
  bool enableFreeTrial = false;
  bool freeTrialUsed = false;
  String? selectedWallet;
  String transactionId = '';

  final _formKey = GlobalKey<FormState>();

  final Map<String, String> wallets = {
    'Tele-Birr': '1234567890',
    'CBE Birr': '1000054534',
    'Paypal': 'paypal@ourcompany.com',
    'E-Birr': '1234567890',
    'HelloCash': '0987654321',
    'Amole': '0987654321',
    'Lion Mobile': 'lion@ourcompany.com',
    'Oromia Bank Mobile': '0987654323',
    'COOPayEBIRR': 'coopay@example.com',
    'eBirr-Kaafi': 'ebirr-kaafi@example.com',
  };

  @override
  void initState() {
    super.initState();
    _fetchFreeTrialFlag();
  }

  Future<void> _fetchFreeTrialFlag() async {
    try {
      final docSnapshot = await FirebaseFirestore.instance
          .collection('settings')
          .doc('appConfig')
          .get();

      if (docSnapshot.exists) {
        final data = docSnapshot.data();
        setState(() => enableFreeTrial = data?['isFreeTrialEnabled'] ?? false);
        debugPrint('Free trial enabled: $enableFreeTrial');
      } else {
        setState(() => enableFreeTrial = false);
      }
    } catch (e) {
      setState(() => enableFreeTrial = false);
      debugPrint('Error fetching free trial flag: $e');
    }
  }

  /// Verify transaction from Firestore (or your SMS/payment table)
  Future<Map<String, dynamic>?> verifyTransaction(String transactionId) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('sms_messages')
          .where('transactionId', isEqualTo: transactionId)
          .where('status', isEqualTo: 'pending')
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        await doc.reference.update({'status': 'confirmed'});
        return doc.data();
      }
      return null;
    } catch (e) {
      debugPrint('Error verifying transaction: $e');
      return null;
    }
  }



int calculateCost() {
  return widget.videoUrls.length * widget.videoPrice;
}

  @override
  Widget build(BuildContext context) {
    int cost = calculateCost();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Payment"),
        backgroundColor: Colors.blue[700],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ================= FREE TRIAL =================
              if (enableFreeTrial && !freeTrialUsed)
                CheckboxListTile(
                  value: freeTrialSelected,
                  onChanged: (v) {
                    setState(() => freeTrialSelected = v ?? false);
                  },
                  title: const Text("Use Free Trial"),
                  subtitle: const Text("Try the service for free once"),
                ),
              const SizedBox(height: 16),

              // ================= DISPLAY COST =================
              Text(
                "Total Videos: ${widget.videoUrls.length}",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 4),
       

       

const SizedBox(height: 16),


              // ================= SELECT WALLET =================
              if (!freeTrialSelected) ...[
                const Text("Select Wallet", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  children: wallets.keys.map((wallet) {
                    final isSelected = selectedWallet == wallet;
                    return ChoiceChip(
                      label: Text(wallet),
                      selected: isSelected,
                      onSelected: (_) => setState(() => selectedWallet = wallet),
                      selectedColor: Colors.blue[200],
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // ================= WALLET DETAILS =================
                if (selectedWallet != null) ...[
                  Text("Wallet Info:",
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(wallets[selectedWallet]!,
                        style: const TextStyle(fontWeight: FontWeight.w500)),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: "Transaction ID",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.confirmation_num),
                    ),
                    validator: (v) => v == null || v.isEmpty
                        ? 'Transaction ID required'
                        : null,
                    onChanged: (v) => transactionId = v,
                  ),
                  const SizedBox(height: 24),
                ],
              ],

              // ================= SUBMIT PAYMENT =================
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitPayment,
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: const Text("Submit Payment",
                      style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitPayment() async {
    if (_formKey.currentState!.validate() == false) return;

    if (!freeTrialSelected && selectedWallet == null) {
      Fluttertoast.showToast(msg: "Please select a wallet");
      return;
    }

    // Verify transaction if not free trial
    if (!freeTrialSelected) {
      final smsData = await verifyTransaction(transactionId);
      if (smsData == null) {
        Fluttertoast.showToast(
            msg: "Transaction ID not valid, pending, or already used");
        return;
      }

      final verifiedAmount = smsData['amount'] ?? 0;
      final cost = calculateCost();
      if (verifiedAmount != cost) {
        Fluttertoast.showToast(
            msg:
                "Transaction amount (${verifiedAmount.toString()}) does not match the required cost (\$${cost.toStringAsFixed(2)})");
        return;
      }
    }

    Fluttertoast.showToast(
        msg: freeTrialSelected
            ? "Free Trial Activated"
            : "Payment Successful");

    // Call callback to create Firestore record
    widget.onPaymentSuccess();

    // Pop payment page
    Navigator.pop(context);
  }
}
