import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';

// ---------------- GLOBAL VARIABLES ----------------
List<String> _filters = [];
List<String> imageDataPath = [];

String? _locality, _city, _state, _address, _pincod, _hono;
String? _buildup, _monthly, _deposit;
String? _detail, _beds, _bath;
String? _farnistatus;
String _preferedType = "Anyone";
String? _propert;

int _value = 0;

// ---------------- SEARCH PAGE ----------------
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  Map<String, dynamic>? userData = {
    'name': 'Demo User',
    'email': 'waliample.com',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Search / Add House"),
        backgroundColor: Colors.blue[700],
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddHouse(userData: userData),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[700],
          ),
          child: const Text("Add New House"),
        ),
      ),
    );
  }
}

// ---------------- ADD HOUSE PAGE ----------------
class AddHouse extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const AddHouse({this.userData, super.key});

  @override
  State<AddHouse> createState() => AddHouseState();
}

class AddHouseState extends State<AddHouse> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.blue[700],
        title: const Text('Post Your Rental Home'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: const Wall(),
    );
  }
}

// ---------------- WALL FORM (ADDRESS) ----------------
class Wall extends StatefulWidget {
  const Wall({super.key});

  @override
  State<StatefulWidget> createState() => _WallState();
}

class _WallState extends State<Wall> {
  final _formKey = GlobalKey<FormState>();

  bool validateAndSave() {
    final form = _formKey.currentState!;
    if (form.validate()) {
      form.save();
      Navigator.push(
          context, MaterialPageRoute(builder: (context) => const SecondPage()));
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Center(
        child: Container(
          color: Colors.grey[300],
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          child: Card(
            margin: const EdgeInsets.all(15),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    'ADDRESS',
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Locality'),
                    onSaved: (value) => _locality = value,
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Required' : null,
                  ),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'City'),
                    onSaved: (value) => _city = value,
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Required' : null,
                  ),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'State'),
                    onSaved: (value) => _state = value,
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Required' : null,
                  ),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'House No.'),
                    onSaved: (value) => _hono = value,
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Required' : null,
                  ),
                  TextFormField(
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Society Name'),
                    onSaved: (value) => _address = value,
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Required' : null,
                  ),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Pin-Code'),
                    keyboardType: TextInputType.number,
                    onSaved: (value) => _pincod = value,
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: validateAndSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                      ),
                      child: const Text('Next'),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- SECOND PAGE (DETAILS) ----------------
class SecondPage extends StatefulWidget {
  const SecondPage({super.key});

  @override
  _SecondPageState createState() => _SecondPageState();
}

class _SecondPageState extends State<SecondPage> {
  final _formKey1 = GlobalKey<FormState>();

  bool validateAndSave() {
    final form = _formKey1.currentState!;
    if (form.validate()) {
      form.save();
      Navigator.push(
          context, MaterialPageRoute(builder: (_) => const ThirdPage()));
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Post Your Rental Properties"),
        backgroundColor: Colors.blue[700],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey1,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text(
                'PROPERTY DETAILS',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const MyPropertyOptions(),
              const SizedBox(height: 10),
              const FacilitiesFilter(),
              const SizedBox(height: 10),
              TextFormField(
                decoration:
                    const InputDecoration(hintText: 'Build Up Area in SQ.Ft'),
                onSaved: (value) => _buildup = value,
                validator: (value) =>
                    value == null || value.isEmpty ? 'Required' : null,
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                decoration:
                    const InputDecoration(hintText: 'Monthly Rent in INR'),
                onSaved: (value) => _monthly = value,
                validator: (value) =>
                    value == null || value.isEmpty ? 'Required' : null,
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                decoration:
                    const InputDecoration(hintText: 'Deposit Amount in INR'),
                onSaved: (value) => _deposit = value,
                validator: (value) =>
                    value == null || value.isEmpty ? 'Required' : null,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: validateAndSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text('Next'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- PROPERTY OPTIONS ----------------
class MyPropertyOptions extends StatefulWidget {
  const MyPropertyOptions({super.key});

  @override
  _MyPropertyOptionsState createState() => _MyPropertyOptionsState();
}

class _MyPropertyOptionsState extends State<MyPropertyOptions> {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      children: [
        choiceChip(' House',1),
        choiceChip('PG', 2),
        choiceChip('Apartment', 3),
        choiceChip('Hostel', 4),
      ],
    );
  }

  Widget choiceChip(String label, int val) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      child: ChoiceChip(
        pressElevation: 0.0,
        label: Text(label),
        selected: _value == val,
        onSelected: (bool selected) {
          setState(() {
            _value = val;
            _propert = label;
          });
        },
      ),
    );
  }
}

// ---------------- FACILITIES ----------------
class ActorFilterEntry {
  const ActorFilterEntry(this.name, this.initials);
  final String name;
  final String initials;
}

class FacilitiesFilter extends StatefulWidget {
  const FacilitiesFilter({super.key});

  @override
  State<FacilitiesFilter> createState() => FacilitiesFilterState();
}

class FacilitiesFilterState extends State<FacilitiesFilter> {
  final List<ActorFilterEntry> _cast = const [
    ActorFilterEntry('Air Conditioner', 'AC'),
    ActorFilterEntry('Washing Machine', 'WM'),
    ActorFilterEntry('Car Parking', 'CP'),
    ActorFilterEntry('Wi-Fi', 'WF'),
    ActorFilterEntry('Tiffin Facility', 'TF'),
    ActorFilterEntry('24x7 Water Supply', 'WF'),
    ActorFilterEntry('Garden', 'GR'),
    ActorFilterEntry('Lift', 'LF'),
    ActorFilterEntry('24x7 CCTV', 'CC'),
    ActorFilterEntry('Swimming Pool', 'SP'),
    ActorFilterEntry('Security', 'SC'),
    ActorFilterEntry('Children Park', 'CP'),
    ActorFilterEntry('Gym', 'GY'),
    ActorFilterEntry('HouseKeeping', 'HK'),
    ActorFilterEntry('Fire Safety', 'FS'),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      children: _cast.map((actor) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2.0),
          child: FilterChip(
            label: Text(actor.name, style: const TextStyle(fontSize: 11)),
            selected: _filters.contains(actor.name),
            onSelected: (bool selected) {
              setState(() {
                if (selected) {
                  _filters.add(actor.name);
                } else {
                  _filters.remove(actor.name);
                }
              });
            },
          ),
        );
      }).toList(),
    );
  }
}

// ---------------- THIRD PAGE (DESCRIPTION) ----------------
class ThirdPage extends StatefulWidget {
  const ThirdPage({super.key});
  @override
  State<ThirdPage> createState() => _ThirdPageState();
}

class _ThirdPageState extends State<ThirdPage> {
  final _formKey2 = GlobalKey<FormState>();

  bool validateAndSave() {
    final form = _formKey2.currentState!;
    if (form.validate()) {
      form.save();
      Navigator.push(
          context, MaterialPageRoute(builder: (_) => const AddImagesPage()));
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey2,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('ABOUT PROPERTY',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextFormField(
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Describe your property',
              ),
              onSaved: (value) => _detail = value,
              validator: (value) =>
                  value == null || value.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: validateAndSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text('Next'),
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ---------------- IMAGE UPLOAD PAGE (Using image_picker) ----------------
class AddImagesPage extends StatefulWidget {
  const AddImagesPage({super.key});

  @override
  State<AddImagesPage> createState() => _AddImagesPageState();
}

class _AddImagesPageState extends State<AddImagesPage> {
  final ImagePicker _picker = ImagePicker();
  List<XFile> images = [];
  bool _uploading = false;

  Future<void> loadAssets() async {
    try {
      final List<XFile>? pickedImages = await _picker.pickMultiImage();
      if (pickedImages != null && pickedImages.isNotEmpty) {
        setState(() {
          images = pickedImages;
        });
      }
    } catch (e) {
      debugPrint('Error picking images: $e');
    }
  }

  Future<void> uploadImages() async {
    setState(() => _uploading = true);
    imageDataPath.clear();
    for (var file in images) {
      final bytes = await File(file.path).readAsBytes();
      final base64Image = base64Encode(bytes);
      imageDataPath.add(base64Image);
    }
    setState(() => _uploading = false);
    Fluttertoast.showToast(msg: 'Images saved locally (Base64)');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add House Images'),
        backgroundColor: Colors.blue[700],
        actions: [
          if (images.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _uploading ? null : uploadImages,
            )
        ],
      ),
      body: _uploading
          ? const Center(child: CircularProgressIndicator())
          : images.isEmpty
              ? const Center(child: Text('No images selected'))
              : GridView.count(
                  crossAxisCount: 3,
                  children: images
                      .map(
                        (file) => Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: Image.file(
                            File(file.path),
                            fit: BoxFit.cover,
                          ),
                        ),
                      )
                      .toList(),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: loadAssets,
        backgroundColor: Colors.blue[700],
        child: const Icon(Icons.add_a_photo),
      ),
    );
  }
}
