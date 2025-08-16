/// table_id : 2
/// chair : ["1","2","3"]
/// items : [{"item_id":"1","item_quantity":"6","command":"test","item_price":"10"},{"item_id":"2","item_quantity":"8","command":"test","item_price":"10"}]

class PostKotOrderData {
  PostKotOrderData({
      this.tableId,
      this.chair,
      this.items,});

  PostKotOrderData.fromJson(dynamic json) {
    tableId = json['table_id'];
    chair = json['chair'] != null ? json['chair'].cast<String>() : [];
    if (json['items'] != null) {
      items = [];
      json['items'].forEach((v) {
        items?.add(Items.fromJson(v));
      });
    }
  }
  num? tableId;
  List<String>? chair;
  List<Items>? items;
PostKotOrderData copyWith({  num? tableId,
  List<String>? chair,
  List<Items>? items,
}) => PostKotOrderData(  tableId: tableId ?? this.tableId,
  chair: chair ?? this.chair,
  items: items ?? this.items,
);
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['table_id'] = tableId;
    map['chair'] = chair;
    if (items != null) {
      map['items'] = items?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// item_id : "1"
/// item_quantity : "6"
/// command : "test"
/// item_price : "10"

class Items {
  Items({
      this.itemId,
      this.itemQuantity,
      this.command,
      this.itemPrice,});

  Items.fromJson(dynamic json) {
    itemId = json['item_id'];
    itemQuantity = json['item_quantity'];
    command = json['command'];
    itemPrice = json['item_price'];
  }
  String? itemId;
  String? itemQuantity;
  String? command;
  String? itemPrice;
Items copyWith({  String? itemId,
  String? itemQuantity,
  String? command,
  String? itemPrice,
}) => Items(  itemId: itemId ?? this.itemId,
  itemQuantity: itemQuantity ?? this.itemQuantity,
  command: command ?? this.command,
  itemPrice: itemPrice ?? this.itemPrice,
);
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['item_id'] = itemId;
    map['item_quantity'] = itemQuantity;
    map['command'] = command;
    map['item_price'] = itemPrice;
    return map;
  }

}