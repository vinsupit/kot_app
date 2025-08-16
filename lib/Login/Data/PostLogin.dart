/// token : "1619|EZphluGT4h6A6U8j3j9DiKrpKjQuMdmXLcg2HF4e67e78a56"
/// name : "prabhucas"
/// email : "prabhu99@gmail.com"

class PostLogin {
  PostLogin({
    this.token,
    this.name,
    this.email,
  });

  PostLogin.fromJson(dynamic json) {
    token = json['token'];
    name = json['name'];
    email = json['email'];
  }
  String? token;
  String? name;
  String? email;
  PostLogin copyWith({
    String? token,
    String? name,
    String? email,
  }) =>
      PostLogin(
        token: token ?? this.token,
        name: name ?? this.name,
        email: email ?? this.email,
      );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['token'] = token;
    map['name'] = name;
    map['email'] = email;
    return map;
  }
}