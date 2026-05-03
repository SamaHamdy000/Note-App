import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shake/shake.dart';
import '../main.dart';
import '../note.dart';

class NotesController extends GetxController {
  RxList<Note> notes = <Note>[].obs;
  late ShakeDetector _detector;
  bool _isDialogOpen = false;

  @override
  void onInit() {
    super.onInit();
    loadNotes();

    _detector = ShakeDetector.autoStart(
      shakeThresholdGravity: 2.7,
      minimumShakeCount: 1,
      shakeSlopTimeMS: 500,
      onPhoneShake: (event) {
        if (!_isDialogOpen) handleShake();
      },
    );
  }

  Future<void> loadNotes() async {
    final allNotes = await database.noteDao.getAllNotes();
    notes.assignAll(allNotes);
  }

  Future<void> handleShake() async {
    _isDialogOpen = true;

    bool? confirm = await Get.defaultDialog<bool>(
      title: "🗑️ Delete All Notes",
      titleStyle: const TextStyle(
        color: Color(0xFF880E4F),
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
      middleText:
          "Are you sure you want to delete all the notes? You cannot undo this decision.",
      middleTextStyle: TextStyle(
        color: const Color(0xFFAD1457).withOpacity(0.8),
        fontSize: 14,
        height: 1.5,
      ),
      backgroundColor: const Color(0xFFFFF0F5),
      radius: 20,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      textCancel: "Cancel",
      cancelTextColor: const Color(0xFFE91E8C),
      buttonColor: const Color(0xFFE91E8C),
      textConfirm: "Delete All",
      confirmTextColor: Colors.white,
      onConfirm: () => Get.back(result: true),
      onCancel: () => Get.back(result: false),
    );

    if (confirm == true) {
      for (var note in List.from(notes)) {
        await database.noteDao.deleteNote(note);
      }
      await loadNotes();
      Get.snackbar(
        "Success 🌸",
        "All Notes Deleted",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE91E8C),
        colorText: Colors.white,
        borderRadius: 16,
        margin: const EdgeInsets.all(12),
        icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
      );
    }

    _isDialogOpen = false;
  }

  @override
  void onClose() {
    _detector.stopListening();
    super.onClose();
  }
}
