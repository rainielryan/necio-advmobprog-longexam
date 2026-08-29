class User {
  final int id;
  final String firstName;
  final String lastName;
  final String username;
  final String email;
  final String password;
  final String image;
  final String gender;
  final int age;
  final String phone;
  final String university;
  final String birthDate;
  final String accessToken;
  final String refreshToken;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.email,
    required this.password,
    required this.image,
    required this.gender,
    required this.age,
    required this.phone,
    required this.university,
    required this.birthDate,
    this.accessToken = '',
    this.refreshToken = '',
  });

  String get fullName => '$firstName $lastName'.trim();

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      firstName: json['firstName'] ?? json['first_name'] ?? '',
      lastName: json['lastName'] ?? json['last_name'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      image: json['image'] ?? '',
      gender: json['gender'] ?? '',
      age: json['age'] ?? 0,
      phone: json['phone'] ?? '',
      university: json['university'] ?? '',
      birthDate: json['birthDate'] ?? json['birth_date'] ?? '',
      accessToken: json['accessToken'] ?? json['token'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'username': username,
      'email': email,
      'password': password,
      'image': image,
      'gender': gender,
      'age': age,
      'phone': phone,
      'university': university,
      'birthDate': birthDate,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }
}
