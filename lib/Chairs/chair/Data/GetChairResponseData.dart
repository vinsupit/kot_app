/// table_id : 1
/// table_name : "A"
/// chair_details : [{"table_id":1,"id":3,"name":"A3","created_at":"2024-01-20T05:40:44.000000Z","updated_at":"2024-01-20T05:40:44.000000Z","status":0,"table_name":"A"},{"table_id":1,"id":4,"name":"A4","created_at":"2024-01-20T05:40:44.000000Z","updated_at":"2024-01-20T05:40:44.000000Z","status":0,"table_name":"A"}]

class TableData {
  TableData({
    this.tableId,
    this.tableName,
    this.chairDetails,
  });

  TableData.fromJson(dynamic json) {
    tableId = json['table_id'];
    tableName = json['table_name'];
    if (json['chair_details'] != null) {
      chairDetails = [];
      json['chair_details'].forEach((v) {
        chairDetails?.add(ChairDetails.fromJson(v));
      });
    }
  }
  num? tableId;
  String? tableName;
  List<ChairDetails>? chairDetails;
  TableData copyWith({
    num? tableId,
    String? tableName,
    List<ChairDetails>? chairDetails,
  }) =>
      TableData(
        tableId: tableId ?? this.tableId,
        tableName: tableName ?? this.tableName,
        chairDetails: chairDetails ?? this.chairDetails,
      );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['table_id'] = tableId;
    map['table_name'] = tableName;
    if (chairDetails != null) {
      map['chair_details'] = chairDetails?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

/// table_id : 1
/// id : 3
/// name : "A3"
/// created_at : "2024-01-20T05:40:44.000000Z"
/// updated_at : "2024-01-20T05:40:44.000000Z"
/// status : 0
/// table_name : "A"

class ChairDetails {
  ChairDetails({
    this.tableId,
    this.id,
    this.name,
    this.createdAt,
    this.updatedAt,
    this.status,
    this.tableName,
  });

  ChairDetails.fromJson(dynamic json) {
    tableId = json['table_id'];
    id = json['id'];
    name = json['name'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    status = json['status'];
    tableName = json['table_name'];
  }
  num? tableId;
  num? id;
  String? name;
  String? createdAt;
  String? updatedAt;
  num? status;
  String? tableName;
  ChairDetails copyWith({
    num? tableId,
    num? id,
    String? name,
    String? createdAt,
    String? updatedAt,
    num? status,
    String? tableName,
  }) =>
      ChairDetails(
        tableId: tableId ?? this.tableId,
        id: id ?? this.id,
        name: name ?? this.name,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        status: status ?? this.status,
        tableName: tableName ?? this.tableName,
      );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['table_id'] = tableId;
    map['id'] = id;
    map['name'] = name;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    map['status'] = status;
    map['table_name'] = tableName;
    return map;
  }
}
