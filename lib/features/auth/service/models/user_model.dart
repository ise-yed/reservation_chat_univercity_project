class UserModel {
  String? id;
  String? email;
  String? firstName;
  String? lastName;
  String? fullName;
  bool? isVerified;
  String? role;
  String? avatar;
  String? name;
  String? phoneNumber;
  String? address;
  String? firebaseToken;
  DateTime? createdAt;
  DateTime? updatedAt;

  UserModel({
    this.id,
    this.email,
    this.firstName,
    this.lastName,
    this.fullName,
    this.isVerified,
    this.role,
    this.avatar,
    this.name,
    this.phoneNumber,
    this.address,
    this.firebaseToken,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? json['_id']?.toString(),
      email: json['email']?.toString(),
      firstName: (json['first_name'] ?? json['firstName'])?.toString(),
      lastName: (json['last_name'] ?? json['lastName'])?.toString(),
      fullName: (json['full_name'] ?? json['fullName'])?.toString(),
      isVerified: (json['is_verified'] ?? json['isVerified']) as bool?,
      role: json['role']?.toString(),
      avatar: json['avatar']?.toString(),
      name: (json['full_name'] ?? json['name'])?.toString(),
      phoneNumber: (json['phone_number'] ?? json['phoneNumber'])?.toString(),
      address: json['address']?.toString(),
      firebaseToken: json['firebaseToken']?.toString(),
      createdAt: _parseDate(json['created_at'] ?? json['createdAt']),
      updatedAt: _parseDate(json['updated_at'] ?? json['updatedAt']),
    );
  }

  static DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    return DateTime.tryParse(raw.toString());
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'full_name': fullName,
      'is_verified': isVerified,
      'role': role,
      'avatar': avatar,
      'name': name,
      'phone_number': phoneNumber,
      'address': address,
      'firebaseToken': firebaseToken,
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? firstName,
    String? lastName,
    String? fullName,
    bool? isVerified,
    String? role,
    String? avatar,
    String? name,
    String? phoneNumber,
    String? address,
    String? firebaseToken,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      fullName: fullName ?? this.fullName,
      isVerified: isVerified ?? this.isVerified,
      role: role ?? this.role,
      avatar: avatar ?? this.avatar,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      firebaseToken: firebaseToken ?? this.firebaseToken,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
