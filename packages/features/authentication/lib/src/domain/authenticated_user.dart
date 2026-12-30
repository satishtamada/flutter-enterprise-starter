class AuthenticatedUser {
  const AuthenticatedUser({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.imageUrl,
  });

  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String gender;
  final String imageUrl;

  String get fullName => '$firstName $lastName'.trim();
}
