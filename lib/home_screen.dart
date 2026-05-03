import 'package:flutter/material.dart';
import 'package:flutter_application_2/add_note_screen.dart';
import 'package:flutter_application_2/edit_note_screen.dart';
import 'package:flutter_application_2/notes_controller.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  final NotesController controller = Get.put(NotesController());


  static const _bg = Color(0xFFFFF0F5); 
  static const _card = Color(0xFFFFFFFF);
  static const _primary = Color(0xFFE91E8C); 
  static const _secondary = Color(0xFFF48FB1); 
  static const _accent = Color(0xFFFF80AB); 
  static const _deep = Color(0xFF880E4F); 
  static const _gradient1 = Color(0xFFFF4081);
  static const _gradient2 = Color(0xFFFF80AB);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            backgroundColor: _primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_gradient1, _gradient2],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: -30,
                      right: -30,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.08),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -20,
                      left: -20,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                    ),
                    // title content
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 24,
                        bottom: 24,
                        top: 60,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.auto_awesome,
                                color: Colors.white,
                                size: 28,
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'My Notes',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Obx(
                            () => Text(
                              '${controller.notes.length} notes',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          //Notes List
          Obx(
            () => controller.notes.isEmpty
                ? SliverFillRemaining(child: _EmptyState())
                : SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final note = controller.notes[index];
                        return _NoteCard(
                          note: note,
                          index: index,
                          onTap: () async {
                            await Get.to(() => EditNoteScreen(note: note));
                            controller.loadNotes();
                          },
                        );
                      }, childCount: controller.notes.length),
                    ),
                  ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        elevation: 6,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'New Note',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.5),
        ),
        onPressed: () async {
          await Get.to(() => AddNoteScreen());
          controller.loadNotes();
        },
      ),
    );
  }
}


class _NoteCard extends StatelessWidget {
  final dynamic note;
  final int index;
  final VoidCallback onTap;

  const _NoteCard({
    required this.note,
    required this.index,
    required this.onTap,
  });

  static const _cardColors = [
    Color(0xFFFCE4EC),
    Color(0xFFF8BBD9),
    Color(0xFFFFCDD2),
    Color(0xFFF3E5F5),
    Color(0xFFFFE0F0),
  ];

  static const _iconColors = [
    Color(0xFFE91E8C),
    Color(0xFFAD1457),
    Color(0xFFE53935),
    Color(0xFF8E24AA),
    Color(0xFFD81B60),
  ];

  @override
  Widget build(BuildContext context) {
    final color = _cardColors[index % _cardColors.length];
    final iconColor = _iconColors[index % _iconColors.length];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: iconColor.withOpacity(0.18),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: iconColor.withOpacity(0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.sticky_note_2_rounded,
                    color: iconColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                // text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF4A0030),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 13,
                            color: iconColor.withOpacity(0.8),
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              note.location ?? 'No Location',
                              style: TextStyle(
                                fontSize: 12,
                                color: iconColor.withOpacity(0.85),
                                fontWeight: FontWeight.w400,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: iconColor.withOpacity(0.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF80AB), Color(0xFFE91E8C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE91E8C).withOpacity(0.3),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.note_add_rounded,
              color: Colors.white,
              size: 48,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No notes yet!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF880E4F),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the button below to add\nyour first note 🌸',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: const Color(0xFFAD1457).withOpacity(0.7),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
