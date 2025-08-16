/// id : 9
/// item_id : 13
/// qty : 1
/// status : 1
/// created_at : "2024-01-27T09:44:05.000000Z"
/// updated_at : "2024-01-27T09:44:05.000000Z"
/// table_id : 1
/// command : null
/// price : 100
/// total_price : 100
/// chair_id : "1, 2"
/// item_name : "long size"

class PostReorderDataResponse {
  PostReorderDataResponse({
    this.id,
    this.itemId,
    this.qty,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.tableId,
    this.command,
    this.price,
    this.totalPrice,
    this.chairId,
    this.itemName,
  });

  PostReorderDataResponse.fromJson(dynamic json) {
    id = json['id'];
    itemId = json['item_id'];
    qty = json['qty'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    tableId = json['table_id'];
    command = json['command'];
    price = json['price'];
    totalPrice = json['total_price'];
    chairId = json['chair_id'];
    itemName = json['item_name'];
  }
  num? id;
  num? itemId;
  int? qty;
  num? status;
  String? createdAt;
  String? updatedAt;
  num? tableId;
  dynamic command;
  num? price;
  num? totalPrice;
  String? chairId;
  String? itemName;
  PostReorderDataResponse copyWith({
    num? id,
    num? itemId,
    int? qty,
    num? status,
    String? createdAt,
    String? updatedAt,
    num? tableId,
    dynamic command,
    num? price,
    num? totalPrice,
    String? chairId,
    String? itemName,
  }) =>
      PostReorderDataResponse(
        id: id ?? this.id,
        itemId: itemId ?? this.itemId,
        qty: qty ?? this.qty,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        tableId: tableId ?? this.tableId,
        command: command ?? this.command,
        price: price ?? this.price,
        totalPrice: totalPrice ?? this.totalPrice,
        chairId: chairId ?? this.chairId,
        itemName: itemName ?? this.itemName,
      );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['item_id'] = itemId;
    map['qty'] = qty;
    map['status'] = status;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    map['table_id'] = tableId;
    map['command'] = command;
    map['price'] = price;
    map['total_price'] = totalPrice;
    map['chair_id'] = chairId;
    map['item_name'] = itemName;
    return map;
  }
}