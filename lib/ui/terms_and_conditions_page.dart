import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:home_rent/utils/utils.dart';

class TermsAndConditionsPage extends StatelessWidget {
  const TermsAndConditionsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Terms & Conditions",
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.dark,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [

              _SectionTitle("1. Introduction"),
              _Paragraph(
                "Welcome to Home Rent. By using this application, you agree to comply with and be bound by the following Terms and Conditions. If you do not agree, please do not use the app."
              ),

              _SectionTitle("2. Role of Home Rent"),
              _Paragraph(
                "Home Rent operates solely as an intermediary (agent) between property owners and tenants. We do not own, manage, or control any listed properties."
              ),

              _SectionTitle("3. Property Listings"),
              _Paragraph(
                "All property information is provided by property owners or their representatives. Home Rent does not guarantee the accuracy, completeness, or legality of any listing."
              ),

              _SectionTitle("4. Payments"),
              _Paragraph(
                "Payments made through Home Rent are for service facilitation only. Home Rent is not responsible for disputes related to rent amounts, refunds, or agreements between owners and tenants."
              ),

              _SectionTitle("5. User Responsibilities"),
              _Paragraph(
                "Users are responsible for verifying property details, ownership, and agreements before making any commitments. Any contract entered into is strictly between the tenant and the property owner."
              ),

              _SectionTitle("6. Limitation of Liability"),
              _Paragraph(
                "Home Rent shall not be held liable for any loss, damage, fraud, dispute, or misunderstanding arising between users, tenants, and property owners."
              ),

              _SectionTitle("7. Account Termination"),
              _Paragraph(
                "Home Rent reserves the right to suspend or terminate accounts that violate these Terms or misuse the platform."
              ),

              _SectionTitle("8. Privacy"),
              _Paragraph(
                "User information is handled in accordance with our Privacy Policy. We do not sell or misuse personal data."
              ),

              _SectionTitle("9. Changes to Terms"),
              _Paragraph(
                "Home Rent may update these Terms & Conditions at any time. Continued use of the app constitutes acceptance of the revised terms."
              ),

              _SectionTitle("10. Contact Us"),
              _Paragraph(
                "If you have any questions regarding these Terms & Conditions, please contact us through the app."
              ),

              SizedBox(height: 24),
              Center(
                child: Text(
                  "© Home Rent. All rights reserved.",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _Paragraph extends StatelessWidget {
  final String text;
  const _Paragraph(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        height: 1.5,
      ),
    );
  }
}
