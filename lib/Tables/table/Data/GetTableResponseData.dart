/// table : [{"id":1,"table_no":"A","type":"1","members":"4","status":"1","active":0,"description":"none","created_at":"2023-11-14T06:15:45.000000Z","updated_at":"2023-12-23T05:11:39.000000Z"},{"id":2,"table_no":"B","type":"1","members":"4","status":"1","active":1,"description":"none","created_at":"2023-11-14T07:33:20.000000Z","updated_at":"2023-12-22T09:41:33.000000Z"},{"id":3,"table_no":"C","type":"2","members":"2","status":"1","active":1,"description":"none","created_at":"2023-11-14T07:33:59.000000Z","updated_at":"2023-12-19T16:39:48.000000Z"},{"id":4,"table_no":"D","type":"1","members":"4","status":"1","active":0,"description":"none","created_at":"2023-11-14T07:34:21.000000Z","updated_at":"2023-12-23T05:20:33.000000Z"},{"id":8,"table_no":"E","type":"1","members":"4","status":"1","active":1,"description":"none","created_at":"2023-12-17T06:00:50.000000Z","updated_at":"2023-12-22T12:21:16.000000Z"},{"id":9,"table_no":"F","type":"1","members":"4","status":"1","active":1,"description":"4 pepoles","created_at":"2023-12-17T06:01:04.000000Z","updated_at":"2023-12-23T04:45:26.000000Z"}]

class GetTableResponseData {
  GetTableResponseData({
    this.table,});

  GetTableResponseData.fromJson(dynamic json) {
    if (json['table'] != null) {
      table = [];
      json['table'].forEach((v) {
        table?.add(Table.fromJson(v));
      });
    }
  }
  List<Table>? table;
  GetTableResponseData copyWith({  List<Table>? table,
  }) => GetTableResponseData(  table: table ?? this.table,
  );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (table != null) {
      map['table'] = table?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// id : 1
/// table_no : "A"
/// type : "1"
/// members : "4"
/// status : "1"
/// active : 0
/// description : "none"
/// created_at : "2023-11-14T06:15:45.000000Z"
/// updated_at : "2023-12-23T05:11:39.000000Z"

class Table {
  Table({
    this.id,
    this.tableNo,
    this.type,
    this.members,
    this.status,
    this.active,
    this.description,
    this.createdAt,
    this.updatedAt,});

  Table.fromJson(dynamic json) {
    id = json['id'];
    tableNo = json['table_no'];
    type = json['type'];
    members = json['members'];
    status = json['status'];
    active = json['active'];
    description = json['description'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
  num? id;
  String? tableNo;
  String? type;
  String? members;
  String? status;
  num? active;
  String? description;
  String? createdAt;
  String? updatedAt;
  Table copyWith({  num? id,
    String? tableNo,
    String? type,
    String? members,
    String? status,
    num? active,
    String? description,
    String? createdAt,
    String? updatedAt,
  }) => Table(  id: id ?? this.id,
    tableNo: tableNo ?? this.tableNo,
    type: type ?? this.type,
    members: members ?? this.members,
    status: status ?? this.status,
    active: active ?? this.active,
    description: description ?? this.description,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['table_no'] = tableNo;
    map['type'] = type;
    map['members'] = members;
    map['status'] = status;
    map['active'] = active;
    map['description'] = description;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    return map;
  }

}