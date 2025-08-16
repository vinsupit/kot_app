import 'package:flutter/material.dart';
import '../../../Tables/table_verify/Data/PostTableOrderData.dart';
import '../Data/GetItemResponseData1.dart';
import 'item.dart';

// import '../verify_table/data/PostTableOrderData.dart';
// import 'data/GetItemResponseData1.dart';
// import 'items.dart';

class ItemMenuWidget extends StatefulWidget {
  final String rupees;
  final String pName;
  final ItemData data;

  const ItemMenuWidget({
    super.key,
    required this.rupees,
    required this.pName,
    required this.data,
  });
  void addItem(String itemName, int itemCount) {
    // String commandText = ItemOrderWidget.commandController.text ?? '';
    if (ChairItemList.selectedItemsMap[itemName] == null) {
      ChairItemList.selectedItemsMap[itemName] = Submition(
        itemId: data.id.toString(),
        itemName: data.itemName,
        itemPrice: data.price,
      );
    }
    ChairItemList.selectedItemsMap[itemName]?.itemQuantity = itemCount;
    // else{
    //   ItemList.selectedItemsMap[itemName]?.quantity = itemCount;
    // }
    debugPrint('${ChairItemList.selectedItemsMap[itemName]?.itemQuantity}');
  }
  void removeItem(String itemName) {
    ChairItemList.selectedItemsMap.remove(itemName);
  }

  @override
  State<ItemMenuWidget> createState() => _ItemMenuWidgetState();
}

//ItemMenuWidget (Stateful) used to transform to  ItemMenuMetaWidget(when count is 0)
// ItemOrderWidget(when count >0)
class _ItemMenuWidgetState extends State<ItemMenuWidget> {
  bool isOrder = false;
  num count = 0;
  @override
  void initState() {
    // TODO: implement initState
    count = ChairItemList.selectedItemsMap[widget.pName]?.itemQuantity ?? 0;
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return InkWell(
      child: count != 0
          ? ItemOrderWidget(
        pName: widget.pName,
        count: count,
        onTapReduce: () {
          setState(() {
            count--;
            if (count == 0) {
              widget.removeItem(widget.pName);
            }
          });
        },
      )
          : ItemMenuMetaWidget(rupees: widget.rupees, pName: widget.pName),
      onTap: () {
        setState(() {
          count++;
          widget.addItem(widget.pName, count.toInt());
        });
      },
    );
  }
}

class ItemMenuMetaWidget extends StatelessWidget {
  final String rupees;
  final String pName;
  const ItemMenuMetaWidget(
      {super.key, required this.rupees, required this.pName});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      width: 90,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: Colors.white,
          border: Border.all(color: Colors.black)),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 40.0, right: 10, left: 10.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Text(rupees,
                      style: const TextStyle(
                          fontFamily: 'RobotoSlab',
                          fontSize: 18.0,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Text(
                pName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.black,
                    fontFamily: 'RobotoSlab',
                    fontSize: 16,
                    fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ItemOrderWidget extends StatelessWidget {
  static TextEditingController commandController = TextEditingController();
  final String pName;
  final num count;
  final VoidCallback onTapReduce;
  ItemOrderWidget(
      {super.key,
        required this.pName,
        required this.count,
        required this.onTapReduce});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: Colors.white,
          border: Border.all(color: Colors.black, width: 1.3)),
      child: Padding(
        padding: const EdgeInsets.only(
          left: 0,
          top: 0,
          right: 0,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 5.0),
                    child: Text(
                      pName,
                      style: const TextStyle(
                          fontFamily: 'RobotoSlab',
                          fontSize: 18,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 50),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(14.0),
                        // topLeft: Radius.circular(20.0),
                        bottomLeft: Radius.circular(20.0),
                        // bottomRight: Radius.circular(1.0)
                      ),
                    ),
                    width: 30,
                    height: 30,
                    child: Center(
                      child: Text(count.toString(),
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          )),
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: <Widget>[
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      onTapReduce();
                    },
                    child: Container(
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        border: Border.all(color: Colors.red),
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(10.0),
                          // bottomRight: Radius.circular(10.0),
                        ),
                      ),
                      child: const Icon(
                        Icons.remove,
                        color: Colors.white,
                        // color: _icon ? Colors.white : Colors.deepOrange,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            titlePadding: const EdgeInsets.all(0),
                            // contentPadding: EdgeInsets.zero,
                            title: Container(
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                // Set the background color of the header
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(10.0),
                                    topRight: Radius.circular(10.0),
                                  ),
                                  gradient: LinearGradient(
                                      colors: [
                                        const Color(0xFFe7333c),
                                        Colors.red.shade300
                                      ],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight)),
                              height: 60,
                              width: 50,
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.edit,
                                    color: Colors.white,
                                  ),
                                  Text(
                                    ' Add Notes',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontFamily: 'RobotoSlab'),
                                  ),
                                ],
                              ),
                            ),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextFormField(
                                  controller: ItemOrderWidget.commandController,
                                  style: const TextStyle(fontSize: 18),
                                  maxLines: 4,
                                  keyboardType: TextInputType.multiline,
                                  decoration: InputDecoration(
                                    labelText: 'Notes',
                                    labelStyle: TextStyle(
                                        fontSize: 20,
                                        fontFamily: 'RobotoSlab',
                                        fontWeight: FontWeight.w700,
                                        color: Colors.red.shade900),
                                  ),
                                ),
                                const SizedBox(
                                  height: 5,
                                ),
                                Row(
                                  //mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.grey[400]),
                                        onPressed: () {
                                          // Handle cancel logic here
                                          Navigator.of(context)
                                              .pop(); // Close the dialog
                                          // _showCancelDialog();
                                        },
                                        child: const Text('Cancel',
                                            style: TextStyle(
                                                color: Colors.black,
                                                fontFamily: 'RobotoSlab',
                                                fontSize: 14)),
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 4,
                                    ),
                                    Expanded(
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                          side: BorderSide(
                                              width: 3,
                                              color: Colors.red.shade500),
                                        ),
                                        onPressed: () {
                                          ChairItemList.selectedItemsMap[pName]
                                              ?.command =
                                              ItemOrderWidget
                                                  .commandController.text;
                                          Navigator.of(context).pop();
                                          ItemOrderWidget.commandController
                                              .clear();
                                        },
                                        child: const Text(
                                          'Submit',
                                          style: TextStyle(
                                              fontFamily: 'RobotoSlab',
                                              color: Colors.white,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                    child: Container(
                      height: 30,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.red),
                        borderRadius: const BorderRadius.only(
                          bottomRight: Radius.circular(10.0),
                        ),
                      ),
                      child: const Icon(
                        Icons.more_horiz,
                        color: Colors.red,
                        // color: _icon ? Colors.white : Colors.deepOrange,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class InkWellBox extends StatelessWidget {
  String rupees;
  String pName;

  InkWellBox({super.key, required this.rupees, required this.pName});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      child: Card(
        child: Container(
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: Colors.white,
              border: Border.all(color: Colors.black),),
          child: Padding(
            padding: const EdgeInsets.only(
                bottom: 55.0, right: 10, top: 5.0, left: 10.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: Text(rupees,
                          style: const TextStyle(
                              fontSize: 12.0, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                Text(
                  pName,
                  style: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w700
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
