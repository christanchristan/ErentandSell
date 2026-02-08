import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdf;
import 'package:printing/printing.dart';
import 'package:home_rent/ui/page_home.dart';
import 'invoice_viewer.dart';
import 'document.dart';
import 'package:home_rent/utils/utils.dart';

class Invoice extends StatefulWidget {
  final dynamic payment;
  final dynamic owner;

  const Invoice(this.payment, this.owner, {super.key});

  @override
  InvoiceState createState() => InvoiceState(payment, owner);
}

class InvoiceState extends State<Invoice> {
  final GlobalKey<State<StatefulWidget>> shareWidget = GlobalKey();
  final GlobalKey<State<StatefulWidget>> pickWidget = GlobalKey();
  final GlobalKey<State<StatefulWidget>> previewContainer = GlobalKey();
  late File file;

  final String _filename = "invoice_pay_DQ7WtrNcx5WK58";

  final dynamic payment;
  final dynamic owner;

  InvoiceState(this.payment, this.owner);

  Future<void> _printPdf() async {
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async =>
          (await generateDocument(format, payment, owner)).save(),
    );
    Fluttertoast.showToast(msg: 'Invoice Downloaded Successfully');
  }

  Future<void> _saveAsFile() async {
    final Directory appDocDir = await getApplicationDocumentsDirectory();
    final String appDocPath = appDocDir.path;
    file = File('$appDocPath/$_filename.pdf');

    final pdf.Document document = await generateDocument(PdfPageFormat.a4, payment, owner);
    await file.writeAsBytes(await document.save());

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PdfViewer(file: file)),
    );
    Fluttertoast.showToast(msg: 'Invoice Downloaded Successfully');
  }

  Future<void> _sharePdf() async {
    print('Share ...');
    final pdf.Document document = await generateDocument(PdfPageFormat.a4, payment, owner);

    final RenderBox referenceBox =
        shareWidget.currentContext!.findRenderObject() as RenderBox;

    final Offset topLeft = referenceBox.localToGlobal(referenceBox.paintBounds.topLeft);
    final Offset bottomRight = referenceBox.localToGlobal(referenceBox.paintBounds.bottomRight);
    final Rect bounds = Rect.fromPoints(topLeft, bottomRight);

    // Uncomment to share PDF
    // await Printing.sharePdf(bytes: await document.save(), filename: '$_filename.pdf', bounds: bounds);
  }

  @override
  Widget build(BuildContext context) {
    Screen size = Screen(MediaQuery.of(context).size);

    return RepaintBoundary(
      key: previewContainer,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Your Invoice'),
          backgroundColor: colorCurve,
          leading: IconButton(
            icon: Icon(Icons.close),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => SearchPage()));
            },
          ),
        ),
        body: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(40),
          child: Center(
            child: ListView(
              children: <Widget>[
                SizedBox(height: size.hp(12)),
                SizedBox(
                  width: size.wp(70),
                  height: size.wp(70),
                  child: Image.asset(
                    'assets/icons/success.png',
                  ),
                ),
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    'Payment Successful',
                    style: TextStyle(
                      fontFamily: 'Ex02',
                      fontSize: 24,
                      color: Colors.green[800],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: size.hp(2)),
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    'Your invoice for the same is generated',
                    style: TextStyle(
                      fontFamily: 'Ex02',
                      fontSize: 16,
                      color: Colors.black45.withOpacity(0.7),
                    ),
                  ),
                ),
                SizedBox(height: size.hp(3)),
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 67),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green[800]),
                        onPressed: _printPdf,
                        child: Row(
                          children: const [
                            Icon(Icons.file_download, color: Colors.white),
                            SizedBox(width: 10),
                            Text('Print Document'),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 67),
                      child: ElevatedButton(
                        key: shareWidget,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green[800]),
                        onPressed: _sharePdf,
                        child: Row(
                          children: const [
                            Icon(Icons.share, color: Colors.white),
                            SizedBox(width: 10),
                            Text('Share Document'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: size.hp(18)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
