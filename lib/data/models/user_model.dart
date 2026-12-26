import 'package:flutter/foundation.dart';

@immutable
class UserModel {
  const UserModel({
    required this.name,
    required this.phone,
    required this.email,
    this.id = 'user-default',
    this.isGuest = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? 'user-default',
      name: json['name'] as String,
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      isGuest: json['is_guest'] as bool? ?? false,
    );
  }

  final String id;
  final String name;
  final String phone;
  final String email;
  final bool isGuest;

  static const UserModel guest = UserModel(
    id: 'guest',
    name: 'زائر',
    phone: '',
    email: '',
    isGuest: true,
  );

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'is_guest': isGuest,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    bool? isGuest,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      isGuest: isGuest ?? this.isGuest,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel &&
        other.id == id &&
        other.name == name &&
        other.phone == phone &&
        other.email == email &&
        other.isGuest == isGuest;
  }

  @override
  int get hashCode => Object.hash(id, name, phone, email, isGuest);
}
