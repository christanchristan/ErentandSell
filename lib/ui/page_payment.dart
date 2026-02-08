import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../model/house.dart';
import 'pdf_invoice.dart'; // your generateDocument function

class PaymentPage extends StatefulWidget {
  final HouseFormData house;
  final String ownerFirstName;
  final String ownerLastName;
  final String ownerEmail;
  final String ownerMobileNo;

  // Current logged-in user info
  final String currentUserId;
  final String? currentUserEmail;
  final String? currentUserName;
  final String? currentPhone;

  PaymentPage({
    Key? key,
    required this.house,
    required this.ownerFirstName,
    required this.ownerLastName,
    required this.ownerEmail,
    required this.ownerMobileNo,
    required this.currentUserId,
    this.currentUserEmail,
    this.currentUserName,
    this.currentPhone,
  }) : super(key: key);

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  bool freeTrialSelected = false;
  String? selectedWallet;
  String transactionId = '';
  bool enableFreeTrial = false;
  bool freeTrialUsed = false;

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

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _fetchFreeTrialFlag();
  }

Future<void> _fetchFreeTrialFlag() async {
  try {
    // Fetch the document from Firestore
    final docSnapshot = await FirebaseFirestore.instance
        .collection('settings') // your collection name
        .doc('appConfig')       // your document name
        .get();

    if (docSnapshot.exists) {
      final data = docSnapshot.data();
      bool isEnabled = data?['isFreeTrialEnabled'] ?? false;

      // Update the state
      setState(() => enableFreeTrial = isEnabled);

      // Print to console so you can see if it's enabled
      debugPrint('Free trial enabled in Firebase: $enableFreeTrial');
    } else {
      setState(() => enableFreeTrial = false);
      debugPrint('Settings document does not exist, free trial disabled');
    }
  } catch (e) {
    setState(() => enableFreeTrial = false);
    debugPrint('Error fetching free trial flag from Firebase: $e');
  }
}


  /// ================= VERIFY TRANSACTION FUNCTION =================
  Future<Map<String, dynamic>?> verifyTransaction(String transactionId) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('sms_messages')
          .where('transactionId', isEqualTo: transactionId)
          .where('status', isEqualTo: 'pending') // only pending transactions
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        await doc.reference.update({'status': 'confirmed'});
        return doc.data();
      } else {
        return null;
      }
    } catch (e) {
      debugPrint('Error verifying transaction: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final house = widget.house;

    return Scaffold(
      appBar: AppBar(title: const Text("Payment"), backgroundColor: Colors.blue),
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
                  subtitle: const Text("You can try the service for free once"),
                ),
              const SizedBox(height: 16),

              // ================= SELECT WALLET =================
              const Text("Select Wallet",
                  style: TextStyle(fontWeight: FontWeight.bold)),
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
              const SizedBox(height: 24),

              // ================= WALLET DETAILS =================
              if (selectedWallet != null && !freeTrialSelected) ...[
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

    final house = widget.house;

    // ================= VERIFY TRANSACTION ID =================
    Map<String, dynamic>? smsData;
    if (!freeTrialSelected) {
      smsData = await verifyTransaction(transactionId);
      if (smsData == null) {
        Fluttertoast.showToast(
            msg: "Transaction ID not valid, pending, or already used");
        return;
      }

      final verifiedAmount = smsData['amount'] ?? 0;
      if (verifiedAmount != 1) {
        Fluttertoast.showToast(
            msg:
                "Transaction amount (${verifiedAmount.toString()}) does not match the property price (${house.propertyPrice})");
        return;
      }
    }

    // ================= PAYMENT INFO =================
  final payment = {
  'paymentID': 'INV${DateTime.now().millisecondsSinceEpoch}',
  'tenantName': widget.currentUserName ?? 'Unknown',
  'tenantContact': widget.currentPhone ?? 'Unknown',
  'tenantEmail': widget.currentUserEmail ?? '',
  'propertyAddress':
      '${house.address.houseNo}, ${house.address.locality}, ${house.propertyCity}, ${house.address.state}',
  'startDate': DateFormat('dd-MM-yyyy').format(DateTime.now()),
  'lastDate': DateFormat('dd-MM-yyyy')
      .format(DateTime.now().add(const Duration(days: 2))),
  'amount': freeTrialSelected ? 0 : house.propertyPrice,
  'status': 'SUCCESS',
  'dateCreated': DateTime.now(),
  'imageUrl': house.imageUrl,
  'room': house.room,
  'available': house.available,
  'preferredType': house.preferredType,
  'propertyDesc': house.propertyDesc,
  'bathroom': house.bathroom,
  'builtUpArea': house.builtUpArea,
  'ownerName': '${widget.ownerFirstName} ${widget.ownerLastName}',
  'ownerEmail': widget.ownerEmail,
  'ownerPhone': house.address.pincode,
  'transactionId': transactionId,
  'verifiedSMS': smsData,
};


    // ================= GENERATE PDF =================
    final pdfDoc = await generateDocument(PdfPageFormat.a4, payment, payment);
    await Printing.layoutPdf(onLayout: (format) async => pdfDoc.save());

    if (freeTrialSelected) freeTrialUsed = true;

    Fluttertoast.showToast(
        msg: freeTrialSelected
            ? "Free Trial Activated"
            : "Payment Successful");
  }
}
