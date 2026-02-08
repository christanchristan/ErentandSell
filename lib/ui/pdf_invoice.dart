import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdf;
import 'package:cloud_firestore/cloud_firestore.dart';

Future<pdf.Document> generateDocument(
  PdfPageFormat format,
  Map<String, dynamic> payment,
  Map<String, dynamic> owner,
) async {
  // ---------- SAVE TO FIREBASE ----------
  await FirebaseFirestore.instance
      .collection('invoices')
      .doc(payment['paymentID'])
      .set({
    'invoiceId': payment['paymentID'],
    'issueDate': payment['dateCreated'],
    'amount': payment['amount'],
    'status': payment['status'],

    'owner': {
      'name': owner['name'] ?? payment['ownerName'],
      'email': owner['email'] ?? payment['ownerEmail'],
      'phone': owner['mobileNo'] ?? payment['ownerMobileNo'],
      'address': payment['propertyAddress'],
    },

    'tenant': {
      'name': payment['tenantName'] ?? 'Unknown User',
      'phone': payment['tenantContact'] ?? 'Unknown Phone',
      'email': payment['tenantEmail'] ?? 'Unknown Email',
    },

    'property': {
      'address': payment['propertyAddress'],
      'rooms': payment['room'],
      'bathrooms': payment['bathroom'],
      'builtUpArea': payment['builtUpArea'],
      'available': payment['available'],
      'preferredType': payment['preferredType'],
      'description': payment['propertyDesc'],
    },

    'startDate': payment['startDate'],
    'endDate': payment['lastDate'],
    'createdAt': FieldValue.serverTimestamp(),
  });

  // ---------- PDF GENERATION ----------
  final pdf.Document doc =
      pdf.Document(title: 'Payment Invoice', author: 'Rent Home');

  final String date = payment['dateCreated'] != null
      ? DateFormat('dd-MM-yyyy').format(payment['dateCreated'])
      : 'N/A';

  doc.addPage(
    pdf.Page(
      pageFormat: format,
      build: (context) {
        return pdf.Padding(
          padding: const pdf.EdgeInsets.all(24),
          child: pdf.Column(
            crossAxisAlignment: pdf.CrossAxisAlignment.start,
            children: [
              pdf.Center(
                child: pdf.Text(
                  'RENT HOME',
                  style: pdf.TextStyle(
                    fontSize: 28,
                    fontWeight: pdf.FontWeight.bold,
                    color: PdfColors.blue,
                  ),
                ),
              ),
              pdf.SizedBox(height: 10),
              pdf.Center(
                child: pdf.Text(
                  'PAYMENT INVOICE',
                  style: pdf.TextStyle(
                    fontSize: 20,
                    fontWeight: pdf.FontWeight.bold,
                  ),
                ),
              ),
              pdf.SizedBox(height: 20),
              _row('Invoice ID:', payment['paymentID']),
              _row('Issue Date:', date),
              pdf.Divider(),

              // Owner
              _sectionTitle('Owner Information'),
              _row('Name:', owner['name'] ?? payment['ownerName']),
              _row('Phone:', owner['mobileNo'] ?? payment['ownerMobileNo']),
              _row('Email:', owner['email'] ?? payment['ownerEmail']),
              _row('Address:', payment['propertyAddress']),

              pdf.SizedBox(height: 20),

              // Tenant
              _sectionTitle('Tenant Information'),
              _row('Name:', payment['tenantName'] ?? 'Unknown User'),
              _row('Phone:', payment['tenantContact'] ?? 'Unknown Phone'),
              _row('Email:', payment['tenantEmail'] ?? 'Unknown Email'),

              pdf.SizedBox(height: 20),

              // Property
              _sectionTitle('Property Details'),
              _row('Address:', payment['propertyAddress']),
              _row('Rooms:', payment['room']),
              _row('Bathrooms:', payment['bathroom']),
              _row('Built-up Area:', payment['builtUpArea']),
              _row('Available:', payment['available']),
              _row('Preferred Type:', payment['preferredType']),
              _row('Description:', payment['propertyDesc']),

              pdf.SizedBox(height: 12),

              // Payment Summary
              pdf.Container(
                width: double.infinity,
                padding: const pdf.EdgeInsets.all(12),
                decoration: pdf.BoxDecoration(border: pdf.Border.all()),
                child: pdf.Column(
                  crossAxisAlignment: pdf.CrossAxisAlignment.start,
                  children: [
                    pdf.Text(
                      'Payment Summary',
                      style: pdf.TextStyle(
                        fontSize: 18,
                        fontWeight: pdf.FontWeight.bold,
                      ),
                    ),
                    pdf.SizedBox(height: 8),
                    _row('Amount:', payment['amount'].toString() + ' ETB'),
                    _row('Status:', payment['status']),
                    _row(
                      'Validity:',
                      '${payment['startDate'] ?? 'N/A'} → ${payment['lastDate'] ?? 'N/A'}',
                    ),
                  ],
                ),
              ),
              pdf.SizedBox(height: 30),
              pdf.Center(
                child: pdf.Text(
                  'This is a system-generated invoice.\nThank you for using Rent Home.',
                  textAlign: pdf.TextAlign.center,
                  style: const pdf.TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );

  return doc;
}

pdf.Widget _sectionTitle(String title) {
  return pdf.Padding(
    padding: const pdf.EdgeInsets.only(bottom: 6),
    child: pdf.Text(
      title,
      style: pdf.TextStyle(
        fontSize: 18,
        fontWeight: pdf.FontWeight.bold,
      ),
    ),
  );
}

// ---------- SAFE _row FUNCTION ----------
pdf.Widget _row(String label, dynamic value) {
  final displayValue = value?.toString() ?? 'N/A';
  return pdf.Padding(
    padding: const pdf.EdgeInsets.symmetric(vertical: 3),
    child: pdf.Row(
      crossAxisAlignment: pdf.CrossAxisAlignment.start,
      children: [
        pdf.SizedBox(
          width: 130,
          child: pdf.Text(
            label,
            style: pdf.TextStyle(fontWeight: pdf.FontWeight.bold),
          ),
        ),
        pdf.Expanded(child: pdf.Text(displayValue)),
      ],
    ),
  );
}
