import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
//import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart' show ByteData, Uint8List, rootBundle;
import '../../../Tables/table_verify/Data/PostKotOrderData.dart';
import '../../../Tables/table_verify/Data/PostTableOrderData.dart';
import '../../../constants.dart';
import '../../table/Ui/all_tables_page.dart';
import '../../table_items/Ui/item.dart';

class KotOrderPrintPage extends StatefulWidget {
  const KotOrderPrintPage({super.key});


  @override
  _KotOrderPrintPageState createState() => _KotOrderPrintPageState();
}

class _KotOrderPrintPageState extends State<KotOrderPrintPage> {
  Dio dio = Dio();
  String status = "1";

  Future<void> getOrderAndGeneratePDF() async {
    List<Items> itemsList = ItemList.selectedItemsMap.values
        .map((submition) => Items(
              itemId: submition.itemId,
              itemPrice: submition.itemPrice,
              itemQuantity: submition.itemQuantity.toString(),
              command: submition.command,
            ))
        .toList();
    PostKotOrderData postKotOrderData = PostKotOrderData(
      tableId: FirstTables.tableId,
      chair: [],
      items: itemsList,
    );
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('authToken') ?? "";
      dio.options.headers['content-Type'] = 'application/json';
      dio.options.headers['Authorization'] = 'Bearer $token';
      var response = await dio.post(
        "$baseUrl/kot_data",
        data: postKotOrderData.toJson(),
      );
      if (response.statusCode == 200) {
        // await generateAndSaveFullPDF();
        showPrintDialog(context);
        ItemList.selectedItemsMap.clear();
        debugPrint('Success');
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (e, stack) {
      print(e.toString());
      debugPrint(stack.toString());
    }
  }

  Future<void> generateAndSaveFullPDF() async {
    final pdf = pw.Document();
    final ByteData data = await rootBundle.load('images/vinsup logo.png');
    final Uint8List bytes = data.buffer.asUint8List();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Image(pw.MemoryImage(bytes), width: 100),
            ),
            pw.Header(
              level: 1,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Table No: ${FirstTables.tableNo.toString()}',
                      style: pw.TextStyle(
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                      )),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Date: ${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().year}',
                        style: const pw.TextStyle(fontSize: 12),
                      ),
                      pw.Text(
                        'Time: ${DateTime.now().hour}:${DateTime.now().minute}:${DateTime.now().second}',
                        style: const pw.TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Total Items: ${ItemList.selectedItemsMap.length}'),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.Paragraph(
              text: 'Order Details:',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 10),
            pw.Table.fromTextArray(
              context: context,
              cellAlignment: pw.Alignment.centerLeft,
              headerAlignment: pw.Alignment.centerLeft,
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.grey300,
              ),
              cellHeight: 30,
              cellAlignments: {0: pw.Alignment.centerLeft},
              headerHeight: 40,
              headers: ['S.No', 'Item Name', 'Quantity', 'Command'],
              data: List<List<String>>.generate(
                ItemList.selectedItemsMap.length,
                (index) => [
                  '${index + 1}',
                  ItemList.selectedItemsMap.keys.elementAt(index),
                  '${ItemList.selectedItemsMap.values.elementAt(index).itemQuantity}',
                  '${ItemList.selectedItemsMap.values.elementAt(index).command}',
                ],
              ),
            ),
            pw.Divider(),
            pw.SizedBox(height: 20),
          ];
        },
      ),
    );

    final directory = await getExternalStorageDirectory();
    final path = '${directory!.path}/kot_bill.pdf';
    final file = File(path);
    await file.writeAsBytes(await pdf.save());
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('PDF Downloaded')),
    );
    //OpenFile.open(path);
  }

  @override
  Widget build(BuildContext context) {
    DateTime now = DateTime.now();
    String formattedDate = "${now.day}-${now.month}-${now.year}";
    String formattedTime = "${now.hour}:${now.minute}:${now.second}";

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('KOT Order Print'),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'TableNo: ${FirstTables.tableNo.toString()}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'RobotoSlab',
                      ),
                    ),
                    const SizedBox(width: 30),
                    IconButton(
                      onPressed: generateAndSaveFullPDF,
                      icon: const Icon(Icons.download),
                    )
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      ' Date: $formattedDate',
                      style: const TextStyle(
                        fontSize: 15,
                        fontFamily: 'RobotoSlab',
                      ),
                    ),
                    const SizedBox(width: 50),
                    Text(
                      'Time: $formattedTime',
                      style: const TextStyle(
                        fontSize: 16,
                        fontFamily: 'RobotoSlab',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Orders:',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'RobotoSlab'),
                ),
                const SizedBox(height: 10),
                Center(
                  child: SelectedItemsDataTable(
                    selectedItemsMap: ItemList.selectedItemsMap,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      getOrderAndGeneratePDF();
                    },
                    style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(0),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10))),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [Colors.grey, Colors.black12]),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Container(
                        width: 100,
                        height: 40,
                        alignment: Alignment.center,
                        child: const Text(
                          'Print KOT',
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SelectedItemsDataTable extends StatelessWidget {
  final Map<String, Submition> selectedItemsMap;

  const SelectedItemsDataTable({
    Key? key,
    required this.selectedItemsMap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DataTable(
      columnSpacing: 15,
      columns: const [
        DataColumn(label: Text('S.No')),
        DataColumn(label: Text('ItemName')),
        DataColumn(label: Text('Quantity')),
        DataColumn(label: Text('Command')),
      ],
      rows: List.generate(
        selectedItemsMap.length,
        (index) => DataRow(
          cells: [
            DataCell(Text('${index + 1}')),
            DataCell(Text(selectedItemsMap.keys.elementAt(index))),
            DataCell(Text(
                '${selectedItemsMap.values.elementAt(index).itemQuantity}')),
            DataCell(
                Text('${selectedItemsMap.values.elementAt(index).command}')),
          ],
        ),
      ),
    );
  }
}

void showPrintDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        elevation: 0.0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.0),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.asset('assets/tablebooked.json'),
              const Text(
                'Success!',
                style: TextStyle(
                  fontSize: 24,
                  fontFamily: 'RobotoSlab',
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Your KOT is saved successfully.',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'RobotoSlab',
                  color: Colors.black54,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (c, a1, a2) => const FirstTables(),
                      transitionsBuilder: (c, anim, a2, child) =>
                          FadeTransition(opacity: anim, child: child),
                      transitionDuration: const Duration(milliseconds: 1000),
                    ),
                  );
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Text(
                    'Got It',
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'RobotoSlab',
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
