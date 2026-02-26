class UserModel {
  final String id;
  final String email;
  final String token;
  final String name;

  UserModel({
    required this.id,
    required this.email,
    required this.token,
    required this.name,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      token: json['token'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'email': email, 'token': token, 'name': name};
  }
}
