class Address {
  String city;
  String houseNo;
  String locality;
  String society;
  String state;
  String pincode;

  Address({
    this.city = "",
    this.houseNo = "",
    this.locality = "",
    this.society = "",
    this.state = "",
    this.pincode = "",
  });

  factory Address.fromMap(Map<String, dynamic> map) {
    return Address(
      city: map['city'] ?? "",
      houseNo: map['houseNo'] ?? "",
      locality: map['locality'] ?? "",
      society: map['society'] ?? "",
      state: map['state'] ?? "",
      pincode: map['pincode'] ?? "",
    );
  }

  Map<String, dynamic> toMap() => {
        'city': city,
        'houseNo': houseNo,
        'locality': locality,
        'society': society,
        'state': state,
        'pincode': pincode,
      };
}
