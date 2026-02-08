// house_form_data.dart
import 'media.dart'; // <-- your existing media model
import 'address.dart'; // nested address model
import 'package:cloud_firestore/cloud_firestore.dart';


int _safeInt(dynamic v) {
  if (v == null) return 0;
  if (v is int) return v;
  if (v is double) return v.toInt();
  if (v is String) return int.tryParse(v) ?? 0;
  return 0;
}
/// ---------------- PROPERTY CATEGORY ENUM ----------------
enum PropertyCategory {
  realEstate,
  vehicle,
  equipment,
  event,
}

/// ---------------- HELPER: Map propertyType to category ----------------
PropertyCategory mapTypeToCategory(String type) {
  const realEstateTypes = [
    'House', 'Apartment', 'Room', 'Studio', 'Villa','RealEstate',
    'Shop', 'Office', 'Commercial shops', 'Warehouses'
  ];

  const vehicleTypes = [
    'Car', 'Motorbike', 'Bicycles', 'Trucks / Vans', 'Boats / Yachts'
  ];

  const equipmentTypes = [
    'Excavators', 'Generators', 'Water pumps',
    'Cameras video equipment', 'Sound systems / lighting'
  ];

  const eventTypes = [
    'Wedding accessories'
  ];

  if (realEstateTypes.contains(type)) return PropertyCategory.realEstate;
  if (vehicleTypes.contains(type)) return PropertyCategory.vehicle;
  if (equipmentTypes.contains(type)) return PropertyCategory.equipment;
  if (eventTypes.contains(type)) return PropertyCategory.event;

  return PropertyCategory.realEstate; // fallback
}

/// ---------------- HOUSE FORM DATA ----------------
class HouseFormData {
  String? id;

  // ---------------- NESTED ADDRESS ----------------
  Address address;

  // ---------------- PROPERTY ----------------
  String propertyName;
  String propertyType;
  String propertyDesc;
  String propertyCity;
  String furnishingStatus;
  String preferredType;
  bool available;
  String status;

  // ---------------- CATEGORY ----------------
  PropertyCategory propertyCategory;

// ---------------- Vehicle ----------------
String brand;
String modelYear;
String fuelType;
String transmission;
String mileage;
String color;
String condition;
int price;
final String transactionType;

// ---------------- Equipment ----------------
String powerCapacity;
String deliveryAvailable;
String equipmentBrand;
String equipmentModel;
String equipmentCondition;

// ---------------- Event ----------------
String capacity;
String rentalDuration;
String deliveryAvailableEvent;




  // ---------------- PRICING / SIZE ----------------
  int builtUpArea;
  int propertyPrice;
  int depositAmount;
  int? room;
  int? bathroom;

  // ---------------- DESCRIPTION ----------------
  String description;
  String propertyLocation;

  // ---------------- META ----------------
  String ownerId;
  bool isFeatured;
  bool isTrending;
  int favourite;
  String imageUrl;

  DateTime? createdAt;
  DateTime? updatedAt;

  // ---------------- FACILITIES ----------------
  List<String> facilities;

  // ---------------- MEDIA ----------------
  List<String> houseImages;
  List<String> houseVideos;

  // ---------------- CONSTRUCTOR ----------------
  HouseFormData({
    this.id,
    Address? address,
    this.propertyName = "",
    this.propertyType = "",
    this.propertyDesc = "",
    this.propertyCity = "",
    this.furnishingStatus = "",
    this.preferredType = "",
    this.available = true,
    this.status = "Available",
    this.propertyCategory = PropertyCategory.realEstate, // new field
    this.builtUpArea = 0,
    required this.transactionType, 
    
    // --- Vehicle ---
this.brand = "",
this.modelYear = "",
this.fuelType = "",
this.transmission = "",
this.mileage = "",
this.color = "",
this.condition = "",
this.price = 0,

// --- Equipment ---
this.powerCapacity = "",
this.deliveryAvailable = "",
this.equipmentBrand = "",
this.equipmentModel = "",
this.equipmentCondition = "",

// --- Event ---
this.capacity = "",
this.rentalDuration = "",
this.deliveryAvailableEvent = "",

    this.propertyPrice = 0,
    this.depositAmount = 0,
    this.room = 0,
    this.bathroom = 0,
    this.description = "",
    this.propertyLocation = "",
    this.ownerId = "",
    this.isFeatured = false,
    this.isTrending = false,
    this.favourite = 0,
    this.imageUrl = "",
    this.createdAt,
    this.updatedAt,
    List<String>? facilities,
    List<String>? houseImages,
    List<String>? houseVideos,
  })  : address = address ?? Address(),
        facilities = facilities ?? [],
        houseImages = houseImages ?? [],
        houseVideos = houseVideos ?? [];

  // ================= FROM MAP =================
  factory HouseFormData.fromMap(Map<String, dynamic> map,
      {String? docId}) {
    final overview = map['overview'] ?? {};
    final media = map['media'] ?? {};
    final addr = map['address'] as Map<String, dynamic>? ?? {};

    final propertyTypeFromMap = overview['propertyType'] ?? "";

  return HouseFormData(
  id: docId,
  address: Address.fromMap(addr),
  propertyName: map['propertyName'] ?? "",
  propertyDesc: map['propertyDesc'] ?? "",
  propertyCity: map['propertyCity'] ?? "",
  propertyLocation: map['propertyLocation'] ?? "",
  propertyType: propertyTypeFromMap,
  propertyCategory: mapTypeToCategory(propertyTypeFromMap),
  furnishingStatus: overview['farnistatus'] ?? "",
  preferredType: overview['preferredType'] ?? "",
  available: map['available'] ?? true,
  status: map['status'] ?? "Available",
  builtUpArea: (overview['builtUpArea'] ?? 0).toInt(),
  propertyPrice: (map['propertyPrice'] ?? 0).toInt(),
  depositAmount: (overview['depositAmount'] ?? 0).toInt(),
  transactionType: map['transactionType'] ?? "Rent",
   room: _safeInt(overview['room']),
   bathroom: _safeInt(overview['bathroom']),
  description: overview['description'] ?? "",
  
  // --- Vehicle ---
  brand: overview['Brand'] ?? "",
  modelYear: overview['Model Year'] ?? "",
  fuelType: overview['Fuel Type'] ?? "",
  transmission: overview['Transmission'] ?? "",
  mileage: overview['Mileage'] ?? "",
  color: overview['Color'] ?? "",
  condition: overview['Condition'] ?? "",
  price: (overview['Price'] ?? 0).toInt(),

  // --- Equipment ---
  powerCapacity: overview['Capacity'] ?? "",
  deliveryAvailable: overview['Delivery Available'] ?? "",
  equipmentBrand: overview['Equipment Brand'] ?? "",
  equipmentModel: overview['Equipment Model'] ?? "",
  equipmentCondition: overview['Equipment Condition'] ?? "",

  // --- Event ---
  capacity: overview['Capacity'] ?? "",
  rentalDuration: overview['Rental Duration'] ?? "",
  deliveryAvailableEvent: overview['Delivery Available Event'] ?? "",

  ownerId: map['ownerId'] ?? "",
  isFeatured: map['isFeatured'] ?? false,
  isTrending: map['isTrending'] ?? false,
  favourite: (map['favourite'] ?? 0).toInt(),
  imageUrl: map['imageUrl'] ?? "",
  createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
  updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
  facilities: List<String>.from(map['facilities'] ?? []),
  houseImages: ((media['houseImages'] as List?) ?? [])
      .map((e) => (e as Map<String, dynamic>)['url'] as String)
      .toList(),
  houseVideos: ((media['houseVideos'] as List?) ?? [])
      .map((e) => (e as Map<String, dynamic>)['url'] as String)
      .toList(),
);

 
  }

  // ================= TO MAP =================
  Map<String, dynamic> toMap() {
    return {
      'address': address.toMap(),
      'propertyName': propertyName,
      'propertyDesc': propertyDesc,
      'propertyCity': propertyCity,
      'propertyLocation': propertyLocation,
      'propertyPrice': propertyPrice,
      'available': available,
      'status': status,
      'facilities': facilities,
      'imageUrl': imageUrl,
      'propertyCategory': propertyCategory.name, // ✅ store category
      'overview': {
  // --- Real Estate ---
  'room': room,
  'bathroom': bathroom,
  'builtUpArea': builtUpArea,
  'depositAmount': depositAmount,
  'description': description,
  'farnistatus': furnishingStatus,
  'preferredType': preferredType,
  'propertyType': propertyType,
  
  // --- Vehicle ---
  'Brand': brand,
  'Model Year': modelYear,
  'Fuel Type': fuelType,
  'Transmission': transmission,
  'Mileage': mileage,
  'Color': color,
  'Condition': condition,
  'Price': price,
  
  // --- Equipment ---
  'Power / Capacity': powerCapacity,
  'Delivery Available': deliveryAvailable,
  'Equipment Brand': equipmentBrand,
  'Equipment Model': equipmentModel,
  'Equipment Condition': equipmentCondition,
  
  // --- Event ---
  'Capacity': capacity,
  'Rental Duration': rentalDuration,
  'Delivery Available Event': deliveryAvailableEvent,
},


      'media': {
        'houseImages':
            houseImages.map((url) => {'url': url, 'type': 'image'}).toList(),
        'houseVideos':
            houseVideos.map((url) => {'url': url, 'type': 'video'}).toList(),
      },
      'ownerId': ownerId,
      'isFeatured': isFeatured,
      'isTrending': isTrending,
      'favourite': favourite,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

Map<String, dynamic> get overviewMap {
  // Start with all fields empty or 0
  Map<String, dynamic> map = {
    // --- Real Estate ---
    'room':0,
    'bathroom': 0,
    'builtUpArea': 0,
    'depositAmount': 0,
    'description': '',
    'farnistatus': '',
    'preferredType': '',
    'propertyType': '',

    // --- Vehicle ---
    'Brand': '',
    'Model Year': '',
    'Fuel Type': '',
    'Transmission': '',
    'Mileage': '',
    'Color': '',
    'Condition': '',
    'Price': 0,

    // --- Equipment ---
    'Power / Capacity': '',
    'Delivery Available': '',
    'Equipment Brand': '',
    'Equipment Model': '',
    'Equipment Condition': '',

    // --- Event ---
    'Capacity': '',
    'Rental Duration': '',
    'Delivery Available Event': '',
  };

  // Fill only the fields that apply for this property
  switch (propertyCategory) {
    case PropertyCategory.realEstate:
      map['room'] = room;
      map['bathroom'] = bathroom;
      map['builtUpArea'] = builtUpArea;
      map['depositAmount'] = depositAmount;
      map['description'] = description;
      map['farnistatus'] = furnishingStatus;
      map['preferredType'] = preferredType;
      map['propertyType'] = propertyType;
      break;

    case PropertyCategory.vehicle:
      map['Brand'] = brand;
      map['Model Year'] = modelYear;
      map['Fuel Type'] = fuelType;
      map['Transmission'] = transmission;
      map['Mileage'] = mileage;
      map['Color'] = color;
      map['Condition'] = condition;
      map['Price'] = price;
      break;

    case PropertyCategory.equipment:
      map['Power / Capacity'] = powerCapacity;
      map['Delivery Available'] = deliveryAvailable;
      map['Equipment Brand'] = equipmentBrand;
      map['Equipment Model'] = equipmentModel;
      map['Equipment Condition'] = equipmentCondition;
      break;

    case PropertyCategory.event:
      map['Capacity'] = capacity;
      map['Rental Duration'] = rentalDuration;
      map['Delivery Available Event'] = deliveryAvailableEvent;
      break;
  }

  return map;
}


  

  // ================= MEDIA GETTERS =================
  List<PhotoResponse> get photoResponses =>
      houseImages.map((url) => PhotoResponse(url: url)).toList();

  List<VideoResponse> get videoResponses =>
      houseVideos.map((url) => VideoResponse(url: url)).toList();
}
