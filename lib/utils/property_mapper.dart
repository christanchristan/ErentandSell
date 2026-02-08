import 'package:flutter/material.dart';

import '../model/property_category.dart';

PropertyCategory getCategoryFromType(String propertyType) {
  if ([
    'House',
    'Apartment Flat',
    'Room',
    'Studio',
    'Villa',
    'RealEstate',
    'Shop',
    'Office',
    'Commercial shops offices',
    'Warehouses',
  ].contains(propertyType)) {
    return PropertyCategory.realEstate;
  }

  if ([
    'Car',
    'Motorbike',
    'Bicycles',
    'Trucks Vans',
    'Boats Yachts',
  ].contains(propertyType)) {
    return PropertyCategory.vehicle;
  }
  



  if ([
    'Excavators',
    'Generators',
    'Water pumps',
    'Cameras video equipment',
    'Sound systems / lighting',
  ].contains(propertyType)) {
    return PropertyCategory.equipment;
  }

  return PropertyCategory.event;
}
