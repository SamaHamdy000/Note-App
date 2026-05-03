import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../note.dart';

class AddNoteScreen extends StatelessWidget {
  AddNoteScreen({super.key});

  final RxBool useLocation = false.obs;
  final RxBool isLoadingLocation = false.obs;
  final TextEditingController contentController = TextEditingController();
  String? currentLocation;

  static const _pink = Color(0xFFE91E8C);
  static const _lightPink = Color(0xFFFFF0F5);
  static const _deepPink = Color(0xFF880E4F);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _lightPink,
      appBar: AppBar(
        backgroundColor: _pink,
        foregroundColor: Colors.white,
        title: const Text(
          "Add Note",
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: contentController,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: "Write your note...",
                labelStyle: TextStyle(color: _pink.withOpacity(0.8)),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: _pink.withOpacity(0.3)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: _pink.withOpacity(0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: _pink, width: 2),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Checkbox ──
            Obx(
              () => Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _pink.withOpacity(0.2)),
                ),
                child: CheckboxListTile(
                  title: const Text(
                    "Use my current location",
                    style: TextStyle(
                      color: _deepPink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  value: useLocation.value,
                  activeColor: _pink,
                  checkColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  onChanged: (value) async {
                    useLocation.value = value ?? false;
                    if (useLocation.value) {
                      try {
                        currentLocation = await _getSafeAddress();
                      } catch (e) {
                        Get.snackbar(
                          "Location Error",
                          "Could not get location",
                          backgroundColor: Colors.orange[800],
                          colorText: Colors.white,
                        );
                      }
                    } else {
                      currentLocation = null;
                    }
                  },
                ),
              ),
            ),

            const SizedBox(height: 24),

            Obx(
              () => isLoadingLocation.value
                  ? const CircularProgressIndicator(color: _pink)
                  : SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _saveNote,
                        icon: const Icon(Icons.save_rounded),
                        label: const Text(
                          "Save Note",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _pink,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 3,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveNote() async {
    final note = Note(
      content: contentController.text.trim(),
      location: useLocation.value ? currentLocation : null,
    );
    try {
      await database.noteDao.insertNote(note);
      Get.back();
      Get.snackbar(
        "Success 🌸",
        "Note saved!",
        backgroundColor: _pink,
        colorText: Colors.white,
        borderRadius: 14,
        margin: const EdgeInsets.all(12),
      );
      contentController.clear();
    } catch (e) {
      Get.snackbar("Error", "Failed to save note: $e");
    }
  }

  Future<String> _getSafeAddress() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return "Location service disabled";
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return "Location permission denied";
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return "Location permission permanently denied";
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );

      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        ).timeout(const Duration(seconds: 8));

        if (placemarks.isNotEmpty) {
          return _formatPlacemark(placemarks.first);
        }
      } catch (_) {}

      return "${position.latitude.toStringAsFixed(5)}, "
          "${position.longitude.toStringAsFixed(5)}";
    } catch (e) {
      return "Unable to determine location";
    }
  }

  String _formatPlacemark(Placemark p) {
    final parts = [
      p.street,
      p.subLocality,
      p.locality,
      p.administrativeArea,
      p.country,
    ].where((e) => e != null && e.trim().isNotEmpty).toList();
    return parts.isNotEmpty ? parts.join(', ') : 'No location details';
  }
}
