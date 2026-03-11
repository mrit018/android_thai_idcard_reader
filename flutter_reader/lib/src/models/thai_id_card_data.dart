class ThaiIdCardData {
  const ThaiIdCardData({
    required this.citizenId,
    required this.titleTh,
    required this.firstNameTh,
    required this.lastNameTh,
    required this.firstNameEn,
    required this.lastNameEn,
    required this.dateOfBirth,
    required this.gender,
    required this.address,
    required this.issuer,
    required this.issueDate,
    required this.expiryDate,
    this.photoBase64,
  });

  final String citizenId;
  final String titleTh;
  final String firstNameTh;
  final String lastNameTh;
  final String firstNameEn;
  final String lastNameEn;
  final String dateOfBirth;
  final String gender;
  final String address;
  final String issuer;
  final String issueDate;
  final String expiryDate;
  final String? photoBase64;

  factory ThaiIdCardData.fromMap(Map<Object?, Object?> map) {
    String read(String key) => (map[key] ?? '').toString().trim();

    return ThaiIdCardData(
      citizenId: read('citizenId'),
      titleTh: read('titleTh'),
      firstNameTh: read('firstNameTh'),
      lastNameTh: read('lastNameTh'),
      firstNameEn: read('firstNameEn'),
      lastNameEn: read('lastNameEn'),
      dateOfBirth: read('dateOfBirth'),
      gender: read('gender'),
      address: read('address'),
      issuer: read('issuer'),
      issueDate: read('issueDate'),
      expiryDate: read('expiryDate'),
      photoBase64: map['photoBase64']?.toString(),
    );
  }
}
