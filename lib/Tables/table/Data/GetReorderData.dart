/// name : "chicken rice"
/// chair_name : null
/// id : 9
/// qty : 5
/// command : null
/// price : 180
/// total_price : 900
/// status : 1

class GetReorderData {
  GetReorderData({
    this.name,
    this.chairName,
    this.id,
    this.qty,
    this.command,
    this.price,
    this.totalPrice,
    this.status,
  });

  GetReorderData.fromJson(dynamic json) {
    name = json['name'];
    chairName = json['chair_name'];
    id = json['id'];
    qty = json['qty'];
    command = json['command'];
    price = json['price'];
    totalPrice = json['total_price'];
    status = json['status'];
  }
  String? name;
  dynamic chairName;
  num? id;
  int? qty;
  dynamic command;
  num? price;
  num? totalPrice;
  num? status;
  GetReorderData copyWith({
    String? name,
    dynamic chairName,
    num? id,
    int? qty,
    dynamic command,
    num? price,
    num? totalPrice,
    num? status,
  }) =>
      GetReorderData(
        name: name ?? this.name,
        chairName: chairName ?? this.chairName,
        id: id ?? this.id,
        qty: qty ?? this.qty,
        command: command ?? this.command,
        price: price ?? this.price,
        totalPrice: totalPrice ?? this.totalPrice,
        status: status ?? this.status,
      );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['name'] = name;
    map['chair_name'] = chairName;
    map['id'] = id;
    map['qty'] = qty;
    map['command'] = command;
    map['price'] = price;
    map['total_price'] = totalPrice;
    map['status'] = status;
    return map;
  }
}