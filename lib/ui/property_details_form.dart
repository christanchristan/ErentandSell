import 'package:flutter/material.dart';
import 'package:home_rent/model/house.dart';
import 'package:home_rent/ui/page_add_house.dart';

class PropertyDetailsForm extends StatefulWidget {
  final HouseFormData houseData;
  final int videoPrice;
  final String transactionType;

  PropertyDetailsForm({Key? key, required this.houseData, required this.videoPrice, required this.transactionType}) : super(key: key);

  @override
  _PropertyDetailsFormState createState() => _PropertyDetailsFormState();
}

class _PropertyDetailsFormState extends State<PropertyDetailsForm> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  late final List<String> _fields;

  @override
  void initState() {
    super.initState();
      print('PropertyDetailsForm: transactionType = ${widget.transactionType}');

    final category = widget.houseData.propertyCategory.name.toLowerCase();

    switch (category) {
      case "realestate":
        _fields = [
          "Bedroom",
          "Bathroom",
          "Furnishing",
          "Built-up area",
           widget.transactionType == "Sell" ? "Price" : "Monthly Rent",
          "Deposit Amount",   
          "Description",
          "Preferred Type",
          "Property Type"
        ];
        break;
      case "vehicle":
        _fields = [
          "Brand",
          "Model year",
          "Fuel type",
          "Transmission",
          "Mileage",
          "Color",
          "Condition",
          "Price"
        ];
        break;
      case "equipment":
        _fields = [
          "Equipment Brand",
          "Equipment Model",
          "Power / Capacity",
          "Condition",
          "Delivery Available"
        ];
        break;
      case "event":
        _fields = ["Capacity", "Rental duration", "Delivery available"];
        break;
      default:
        _fields = [];
    }

    for (var field in _fields) {
      _controllers[field] = TextEditingController(text: _initialValue(field));
    }
  }

  String _initialValue(String field) {
    switch (field) {
      // Real Estate
      case "Bedroom":
        return widget.houseData.room?.toString() ?? "";
      case "Bathroom":
        return widget.houseData.bathroom?.toString() ?? "";
      case "Furnishing":
        return widget.houseData.furnishingStatus;
      case "Built-up area":
        return widget.houseData.builtUpArea.toString();


      case "Monthly Rent":
  return widget.transactionType == "Rent"
      ? widget.houseData.propertyPrice.toString()
      : "";
case "Price":
  return widget.transactionType == "Sell"
      ? widget.houseData.price.toString()
      : "";



      case "Description":
        return widget.houseData.description;
      case "Preferred Type":
        return widget.houseData.preferredType;
      case "Property Type":
        return widget.houseData.propertyType;

      // Vehicle
      case "Brand":
        return widget.houseData.brand;
      case "Model year":
        return widget.houseData.modelYear;
      case "Fuel type":
        return widget.houseData.fuelType;
      case "Transmission":
        return widget.houseData.transmission;
      case "Mileage":
        return widget.houseData.mileage;
      case "Color":
        return widget.houseData.color;
      case "Condition":
        return widget.houseData.condition ?? widget.houseData.equipmentCondition ?? "";
      case "Price":
        return widget.houseData.price.toString();

      // Equipment
      case "Equipment Brand":
        return widget.houseData.equipmentBrand;
      case "Equipment Model":
        return widget.houseData.equipmentModel;
      case "Power / Capacity":
        return widget.houseData.powerCapacity;
      case "Delivery Available":
        return widget.houseData.deliveryAvailable;

      // Event
      case "Capacity":
        return widget.houseData.capacity;
      case "Rental duration":
        return widget.houseData.rentalDuration;
      case "Delivery available":
        return widget.houseData.deliveryAvailableEvent;

      default:
        return "";
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final houseData = widget.houseData;

    for (var field in _fields) {
      final value = _controllers[field]!.text;

      switch (field) {
        // Real Estate
        case "Bedroom":
          houseData.room = int.tryParse(value);
          break;
        case "Bathroom":
          houseData.bathroom = int.tryParse(value);
          break;
        case "Furnishing":
          houseData.furnishingStatus = value;
          break;
        case "Built-up area":
          houseData.builtUpArea = int.tryParse(value) ?? 0;
          break;
        case "Deposit Amount":
          houseData.depositAmount = int.tryParse(value) ?? 0;
          break;
        case "Monthly Rent":
  houseData.propertyPrice = int.tryParse(value) ?? 0;
        case "Price":
  houseData.price = int.tryParse(value) ?? 0;
        case "Description":
          houseData.description = value;
          break;
        case "Preferred Type":
          houseData.preferredType = value;
          break;
        case "Property Type":
          houseData.propertyType = value;
          break;

        // Vehicle
        case "Brand":
          houseData.brand = value;
          break;
        case "Model year":
          houseData.modelYear = value;
          break;
        case "Fuel type":
          houseData.fuelType = value;
          break;
        case "Transmission":
          houseData.transmission = value;
          break;
        case "Mileage":
          houseData.mileage = value;
          break;
        case "Color":
          houseData.color = value;
          break;
        case "Condition":
          houseData.condition = value;
          houseData.equipmentCondition = value;
          break;
        case "Price":
          houseData.price = int.tryParse(value) ?? 0;
          break;

        // Equipment
        case "Equipment Brand":
          houseData.equipmentBrand = value;
          break;
        case "Equipment Model":
          houseData.equipmentModel = value;
          break;
        case "Power / Capacity":
          houseData.powerCapacity = value;
          break;
        case "Delivery Available":
          houseData.deliveryAvailable = value;
          break;

        // Event
        case "Capacity":
          houseData.capacity = value;
          break;
        case "Rental duration":
          houseData.rentalDuration = value;
          break;
        case "Delivery available":
          houseData.deliveryAvailableEvent = value;
          break;
      }
    }

    // Navigate to next page
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Secondpage(
          houseData: houseData,
          videoPrice: widget.videoPrice,
          transactionType: widget.transactionType,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Property Details"),
        backgroundColor: Colors.blue[700],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ..._fields.map((field) {
                // Furnishing dropdown
                if (field == "Furnishing") {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: DropdownButtonFormField<String>(
                      value: _controllers[field]!.text.isEmpty
                          ? null
                          : _controllers[field]!.text,
                      items: const [
                        DropdownMenuItem(
                            value: "Furnished", child: Text("Furnished")),
                        DropdownMenuItem(
                            value: "Semi-furnished",
                            child: Text("Semi-furnished")),
                        DropdownMenuItem(
                            value: "Unfurnished", child: Text("Unfurnished")),
                      ],
                      onChanged: (v) => _controllers[field]!.text = v ?? "",
                      decoration: InputDecoration(
                        labelText: field,
                        prefixIcon: const Icon(Icons.chair),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) =>
                          v == null || v.isEmpty ? "Required" : null,
                    ),
                  );
                }

                // Normal TextFormField
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: TextFormField(
                    controller: _controllers[field],
                    decoration: InputDecoration(
                      labelText: field,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      prefixIcon: (field == "Bedroom" ||
                              field == "Bathroom" ||
                              field == "Built-up area" ||
                              field == "Deposit Amount" ||
                              field == "Monthly Rent" ||
                              field == "Price")
                          ? const Icon(Icons.calculate)
                          : null,
                    ),
                    keyboardType: (field == "Bedroom" ||
                            field == "Bathroom" ||
                            field == "Built-up area" ||
                            field == "Deposit Amount" ||
                            field == "Monthly Rent" ||
                            field == "Price")
                        ? TextInputType.number
                        : TextInputType.text,
                    validator: (v) =>
                        v == null || v.isEmpty ? "Required" : null,
                  ),
                );
              }).toList(),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 15),
                  ),
                  child: const Text(
                    "Next",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
