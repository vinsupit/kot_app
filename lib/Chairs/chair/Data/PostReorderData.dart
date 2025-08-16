/// chair : [1,2,3]

class PostReorderData {
  PostReorderData({
    this.chair,
  });

  PostReorderData.fromJson(dynamic json) {
    chair = json['chair'] != null ? json['chair'].cast<num>() : [];
  }
  List<num>? chair;
  PostReorderData copyWith({
    List<num>? chair,
  }) =>
      PostReorderData(
        chair: chair ?? this.chair,
      );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['chair'] = chair;
    return map;
  }
}