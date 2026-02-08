class LocalUser {
  final String firstName;
  final String lastName;
  final String city;
  final String mobileNo;
  final String email;
  final String profileImage;

  LocalUser({
    required this.firstName,
    required this.lastName,
    required this.city,
    required this.mobileNo,
    required this.email,
    this.profileImage = '',
  });
}
