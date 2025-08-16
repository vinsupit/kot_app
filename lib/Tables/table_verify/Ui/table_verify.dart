import 'package:flutter/material.dart';
import 'package:table_chair/Tables/table_verify/Ui/printer_page.dart';
import '../../../Chairs/chair/Ui/chairs_page.dart';
import '../../table/Ui/all_tables_page.dart';
import '../../table_items/Ui/item.dart';
import '../Data/PostTableOrderData.dart';

class VerifyTables extends StatefulWidget {
  const VerifyTables({
    super.key,
  });

  @override
  State<VerifyTables> createState() => _VerifyTablesState();
}

class _VerifyTablesState extends State<VerifyTables> {
  TextEditingController tableController = TextEditingController();
  bool isSubmitting = false;
  bool _isLoading = false;
  @override
  void initState() {
    // TODO: implement initState
    setState(() {
      tableController = TextEditingController(text: FirstTables.tableNo);
    });
    super.initState();
  }

  int _counter = 0;
  final int _minValue = -10;
  final int _maxValue = 10;

  void _incrementCounter() {
    setState(() {
      if (_counter < _maxValue) {
        _counter++;
      }
    });
  }

  void _decrementCounter() {
    setState(() {
      if (_counter > _minValue) {
        _counter--;
      }
    });
  }

  Future<void> _confirmKOT() async {
    setState(() {
      _isLoading = true;
    });
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _isLoading = false;
    });
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => KotOrderPrintPage()),
    );
  }
  bool printKOT = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        key: _scaffoldKey,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 5.0,
          toolbarHeight: 90,
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.white,
                size: 30.0,
              ),
              onPressed: () {Navigator.of(context).pop();}
            ),
          ),
          title: Text(
            'Items (Table No : ${FirstTables.tableNo})',
            style: const TextStyle(
                fontSize: 20.0, fontFamily: 'RobotoSlab', color: Colors.white),
          ),
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: <Color>[Color(0xFFe7333c), Colors.red.shade300],
              ),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(30.0),
              ),
            ),
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SelectedItemsListWidget(
                  selectedItemsMap: ItemList.selectedItemsMap),
            ],
          ),
        ),
        bottomNavigationBar: Material(
          color: Colors.red,
          child: InkWell(
            onTap: () {
              _confirmKOT();
            },
            child: const SizedBox(
              height: kToolbarHeight,
              width: double.infinity,
              child: Center(
                child: Text(
                  'Confirm   KOT',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'RobotoSlab',
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SelectedItemsListWidget extends StatefulWidget {
  final Map<String, Submition> selectedItemsMap;

  const SelectedItemsListWidget({super.key, required this.selectedItemsMap});

  @override
  State<SelectedItemsListWidget> createState() =>
      _SelectedItemsListWidgetState();
}

class _SelectedItemsListWidgetState extends State<SelectedItemsListWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 550,
      margin: const EdgeInsets.all(14.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '   Total items : ${widget.selectedItemsMap.length}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                fontFamily: 'RobotoSlab',
              ),
            ),
            const SizedBox(height: 8.0),
            ListView.builder(
              physics: const ScrollPhysics(),
              shrinkWrap: true,
              itemCount: widget.selectedItemsMap.length,
              itemBuilder: (context, index) {
                final itemName = widget.selectedItemsMap.keys.toList()[index];
                final itemCount =
                    widget.selectedItemsMap[itemName]?.itemQuantity;
                // final itemCount = _counters[itemName] ?? 0;
                return ListTile(
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          itemName,
                          style: const TextStyle(
                            fontSize: 18.0, fontFamily: 'RobotoSlab',
                            // fontWeight: FontWeight.w600
                          ),
                        ),
                      ),
                      const SizedBox(
                        width: 20.0,
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Container(
                            width: 120.0,
                            height: 48.0,
                            // padding: EdgeInsets.all(4.0),
                            decoration: BoxDecoration(
                                border:
                                    Border.all(color: const Color(0xFFe6dddc)),
                                // width: 2.0,
                                borderRadius: BorderRadius.circular(4.0),
                                color: Colors.grey[300]),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove),
                                  onPressed: () {
                                    setState(() {
                                      final currentCount = widget
                                              .selectedItemsMap[itemName]
                                              ?.itemQuantity ??
                                          0;
                                      if (currentCount > 0) {
                                        widget.selectedItemsMap[itemName]
                                            ?.itemQuantity = currentCount - 1;
                                      }
                                      if (widget.selectedItemsMap[itemName]
                                              ?.itemQuantity ==
                                          0) {
                                        widget.selectedItemsMap
                                            .remove(itemName);
                                      }
                                    });
                                    debugPrint(
                                        'Decremented count: ${itemCount ?? 0}');
                                  },
                                  iconSize: 18.0),
                                Text(
                                  '$itemCount',
                                  style: const TextStyle(fontSize: 18.0),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add),
                                  onPressed: () {
                                    setState(() {
                                      widget.selectedItemsMap[itemName]
                                          ?.itemQuantity = (widget
                                                  .selectedItemsMap[itemName]
                                                  ?.itemQuantity ??
                                              0) +
                                          1;
                                    });
                                    print(
                                        'Incremented count: ${itemCount ?? 0}');
                                  },
                                  iconSize:
                                      18.0, // Adjust the icon size as needed
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
