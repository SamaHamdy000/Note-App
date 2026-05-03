import 'package:flutter/material.dart';
import 'package:flutter_application_2/note.dart';
import '../main.dart';
import 'package:get/get.dart';

class EditNoteScreen extends StatelessWidget {
  final Note note;

  EditNoteScreen({super.key, required this.note});

  final RxBool isLoading = false.obs;
  final TextEditingController contentController = TextEditingController();

  static const _pink = Color(0xFFE91E8C);
  static const _lightPink = Color(0xFFFFF0F5);
  static const _deepPink = Color(0xFF880E4F);

  @override
  Widget build(BuildContext context) {
    contentController.text = note.content;

    return Scaffold(
      backgroundColor: _lightPink,
      appBar: AppBar(
        backgroundColor: _pink,
        foregroundColor: Colors.white,
        title: const Text(
          "Edit Note",
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── TextField ──
            TextField(
              controller: contentController,
              maxLines: 6,
              decoration: InputDecoration(
                labelText: "Note content",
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

            const SizedBox(height: 24),

            Obx(
              () => isLoading.value
                  ? const Center(child: CircularProgressIndicator(color: _pink))
                  : SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _updateNote,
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

            const SizedBox(height: 14),

            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: _deleteNote,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFE53935),
                ),
                label: const Text(
                  "Delete Note",
                  style: TextStyle(
                    color: Color(0xFFE53935),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  side: const BorderSide(color: Color(0xFFE53935), width: 1.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateNote() async {
    if (contentController.text.trim().isEmpty) {
      Get.snackbar(
        "Warning",
        "Note content cannot be empty",
        backgroundColor: const Color.fromARGB(255, 248, 103, 103),
        colorText: Colors.white,
      );
      return;
    }
    isLoading.value = true;
    try {
      final updatedNote = Note(
        id: note.id,
        content: contentController.text.trim(),
        location: note.location,
      );
      await database.noteDao.updateNote(updatedNote);
      Get.back();
      Get.snackbar(
        "Updated 🌸",
        "Note updated successfully",
        backgroundColor: _pink,
        colorText: Colors.white,
        borderRadius: 14,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      Get.snackbar("Error", "Failed to update note: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _deleteNote() async {
    bool? confirm = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: const Color(0xFFFFF0F5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "🗑️ Delete Note",
          style: TextStyle(
            color: _deepPink,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
        content: Text(
          "Are you sure you want to delete this note?",
          style: TextStyle(
            color: const Color(0xFFAD1457).withOpacity(0.8),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text(
              "Cancel",
              style: TextStyle(color: _pink, fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              "Delete",
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    try {
      await database.noteDao.deleteNote(note);
      Get.back();
      Get.snackbar(
        "Deleted",
        "Note has been deleted",
        backgroundColor: const Color(0xFFAD1457),
        colorText: Colors.white,
        borderRadius: 14,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      Get.snackbar("Error", "Failed to delete note: $e");
    }
  }
}
