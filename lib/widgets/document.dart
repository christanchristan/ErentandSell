import 'dart:async';
import 'package:flutter/widgets.dart' as fw;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart';
import 'package:printing/printing.dart';

// Color constants
const PdfColor grey300 = PdfColor.fromInt(0xffe0e0e0);
const PdfColor grey400 = PdfColor.fromInt(0xffbdbdbd);
const PdfColor grey500 = PdfColor.fromInt(0xff9e9e9e);
const PdfColor grey600 = PdfColor.fromInt(0xff757575);
const PdfColor grey800 = PdfColor.fromInt(0xff424242);
const PdfColor blue = PdfColor.fromInt(0xff1976d2);
const PdfColor lightblue = PdfColor.fromInt(0xff90caf9);

// Custom Page with diagonal background
class MyPage extends Page {
  MyPage({
    PdfPageFormat pageFormat = PdfPageFormat.a4,
    required BuildCallback build,
    EdgeInsets? margin,
  }) : super(pageFormat: pageFormat, build: build, margin: margin);

  @override
  void paint(Widget child, Context context) {
    final pageFormat = this.pageFormat;
    context.canvas
      ..setColor(lightblue)
      ..moveTo(0, pageFormat.height)
      ..lineTo(0, pageFormat.height - 230)
      ..lineTo(60, pageFormat.height)
      ..fillPath()
      ..setColor(blue)
      ..moveTo(0, pageFormat.height)
      ..lineTo(0, pageFormat.height - 100)
      ..lineTo(100, pageFormat.height)
      ..fillPath()
      ..setColor(lightblue)
      ..moveTo(30, pageFormat.height)
      ..lineTo(110, pageFormat.height - 50)
      ..lineTo(150, pageFormat.height)
      ..fillPath()
      ..moveTo(pageFormat.width, 0)
      ..lineTo(pageFormat.width, 230)
      ..lineTo(pageFormat.width - 60, 0)
      ..fillPath()
      ..setColor(blue)
      ..moveTo(pageFormat.width, 0)
      ..lineTo(pageFormat.width, 100)
      ..lineTo(pageFormat.width - 100, 0)
      ..fillPath()
      ..setColor(lightblue)
      ..moveTo(pageFormat.width - 30, 0)
      ..lineTo(pageFormat.width - 110, 50)
      ..lineTo(pageFormat.width - 150, 0)
      ..fillPath();

    super.paint(child, context);
  }
}

// Draw horizontal line
Widget drawLine(double size) {
  return Container(
    color: grey300,
    height: size * PdfPageFormat.cm,
  );
}

// Detail widget for tenant/owner
Widget detailWidget(
    bool isOwner, String name, String add1, String city, String mobile, String email) {
  var size = PdfPageFormat.cm;
  return Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: EdgeInsets.only(top: 1 * size),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            isOwner ? "Owner's Details:" : "Tenant's Details:",
            textAlign: TextAlign.left,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: grey800),
          ),
          Text(name, textAlign: TextAlign.left, style: TextStyle(fontSize: 14, color: grey600)),
          Text(add1, textAlign: TextAlign.left, style: TextStyle(fontSize: 13, color: grey600)),
          Text(city, textAlign: TextAlign.left, style: TextStyle(fontSize: 13, color: grey600)),
          Text(mobile, textAlign: TextAlign.left, style: TextStyle(fontSize: 13, color: grey600)),
          Text(email, textAlign: TextAlign.left, style: TextStyle(fontSize: 13, color: grey600)),
        ],
      ),
    ),
  );
}


// Generate PDF document
Future<Document> generateDocument(
    PdfPageFormat format, Map<String, dynamic> payment, Map<String, dynamic> owner) async {
  final Document pdf = Document(title: 'Payment Invoice', author: ' Rent   Home');
  var _date = DateFormat('dd-MM-yyyy').format(payment['dateCreated']);
  var size = PdfPageFormat.cm;

  pdf.addPage(MyPage(
    pageFormat: format.applyMargin(
      left: 2.0 * size,
      top: 2.0 * size,
      right: 2.0 * size,
      bottom: 2.0 * size,
    ),
    build: (Context context) => ListView(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '  Rent   Home',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: blue),
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(width: 60, height: 60, color: lightblue),
              ),
            ),
          ],
        ),
        SizedBox(height: 0.5 * size),
        Row(
          children: <Widget>[
            Text('INVOICE # : ', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: grey800)),
            Text(payment['paymentID'], style: TextStyle(fontSize: 15, color: grey800)),
          ],
        ),
        Row(
          children: <Widget>[
            Text('ISSUE DATE: ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: grey800)),
            Text(_date, style: TextStyle(fontSize: 13, color: grey800)),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: detailWidget(false, payment['tenantName'], payment['propertyAddress'], payment['city'],
                  payment['tenantContact'], payment['tenantEmail']),
            ),
            Expanded(
              child: detailWidget(
                  true, owner['name'], owner['address'], owner['city'], owner['mobileNo'], owner['email']),
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.only(top: 1 * size),
          child: Container(
            height: 1.5 * size,
            width: 51 * size,
            color: grey300,
            padding: EdgeInsets.all(0.5 * size),
            child: Row(
              children: <Widget>[
                Expanded(flex: 3, child: Text('Payment ID', textAlign: TextAlign.left, style: TextStyle(color: grey600, fontWeight: FontWeight.bold))),
                Expanded(flex: 2, child: Text('Rent Period', textAlign: TextAlign.right, style: TextStyle(color: grey600, fontWeight: FontWeight.bold))),
                Expanded(flex: 2, child: Text('Payment Status', textAlign: TextAlign.center, style: TextStyle(color: grey600, fontWeight: FontWeight.bold))),
                Expanded(flex: 2, child: Text('Total', textAlign: TextAlign.right, style: TextStyle(color: grey600, fontWeight: FontWeight.bold))),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: 1 * size),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 0.5 * size),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: <Widget>[
                Expanded(flex: 3, child: Text(payment['paymentID'], textAlign: TextAlign.left, style: TextStyle(color: grey600))),
                Expanded(flex: 2, child: Text('${payment['startDate']}\nto\n${payment['lastDate']}', textAlign: TextAlign.center, style: TextStyle(color: grey600))),
                Expanded(flex: 2, child: Text('SUCCESS', textAlign: TextAlign.center, style: TextStyle(color: grey600))),
                Expanded(flex: 2, child: Text(payment['amount'].toString(), textAlign: TextAlign.right, style: TextStyle(color: grey600))),
              ],
            ),
          ),
        ),
        SizedBox(height: 1 * size),
        drawLine(0.05),
        SizedBox(height: 1 * size),
        drawLine(0.08),
        SizedBox(height: 0.5 * size),
        Align(
          child: Text('This is a computer generated invoice in return of your payment of rent',
              style: TextStyle(fontSize: 12, color: grey600)),
        ),
        Align(child: Text(' Home', style: TextStyle(fontSize: 14, color: grey800))),
      ],
    ),
  ));

  return pdf;
}
