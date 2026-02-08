import 'dart:convert';
import 'package:home_rent/model/models.dart';
import 'package:home_rent/services/services.dart';
import 'package:home_rent/LocalBindings.dart';
import 'package:home_rent/model/house.dart';
class LocalWebServices {
  final ApiListener mApiListener;
  

  LocalWebServices(this.mApiListener);

  // ---------------- CALLBACKS ----------------
  void _onSuccessResponse(Object data) {
    mApiListener.onApiSuccess(data);
  }

  void _onFailureResponse(Exception e) {
    mApiListener.onApiFailure(e);
  }

  void _onNoInternetConnection() {
    mApiListener.onNoInternetConnection();
  }

  // ================= SAVE HOUSES LOCALLY =================
  Future<void> saveHousesLocally(List<HouseFormData> houses) async {
    for (final house in houses) {
      if (house.id == null || house.id!.isEmpty) continue;

      await LocalStorage.sharedInstance.setUserRef(
        key: house.id!,
        value: json.encode(house.toMap()),
      );
    }
  }

  // ================= FETCH HOUSES LOCALLY =================
  Future<void> getHousesLocally() async {
    try {
      final Map<String, String> storedData =
          await LocalStorage.sharedInstance.readAll();

      if (storedData.isEmpty) {
        _onSuccessResponse(<HouseFormData>[]);
        return;
      }

      final List<HouseFormData> houses = storedData.entries.map((entry) {
        final Map<String, dynamic> map =
            json.decode(entry.value) as Map<String, dynamic>;

        return HouseFormData.fromMap(map, docId: entry.key);
      }).toList();

      _onSuccessResponse(houses);
    } catch (e) {
      _onFailureResponse(Exception(e.toString()));
    }
  }

  // ================= CLEAR LOCAL CACHE =================
 
}
