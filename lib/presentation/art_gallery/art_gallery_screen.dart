import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_routes.dart';
import '../../core/utils/haptic_util.dart';
import '../../data/models/artwork_model.dart';
import '../../services/audio_service.dart';
import '../../services/profile_service.dart';

class ArtGalleryScreen extends StatefulWidget {
  const ArtGalleryScreen({Key? key}) : super(key: key);

  @override
  State<ArtGalleryScreen> createState() => _ArtGalleryScreenState();
}

class _ArtGalleryScreenState extends State<ArtGalleryScreen> {
  late Box _box;
  List<ArtworkModel> _artworks = [];
  String _profileId = 'default';

  @override
  void initState() {
    super.initState();
    _box = Hive.box('art_gallery');
    _loadArtworks();
  }

  void _loadArtworks() {
    _profileId = ProfileService.to.activeProfile?.id ?? 'default';
    final List raw = _box.get('gallery_$_profileId', defaultValue: <dynamic>[]) as List;

    setState(() {
      _artworks = raw.map((item) {
        if (item is Map) return ArtworkModel.fromJson(item);
        return null;
      }).whereType<ArtworkModel>().toList();
    });
  }

  Future<void> _deleteArtwork(int index) async {
    HapticUtil.heavy();
    setState(() {
      _artworks.removeAt(index);
    });
    final list = _artworks.map((a) => a.toJson()).toList();
    await _box.put('gallery_$_profileId', list);

    Get.rawSnackbar(
      message: "Artwork removed from gallery.",
      backgroundColor: AppColors.coral,
      duration: const Duration(seconds: 2),
    );
  }

  void _renameArtwork(int index) {
    final artwork = _artworks[index];
    final controller = TextEditingController(text: artwork.title);

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Rename Artwork ✏️", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.bgDark,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: () => Get.back(), child: const Text("Cancel", style: TextStyle(color: Colors.white60))),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () async {
                      Get.back();
                      final newTitle = controller.text.trim();
                      if (newTitle.isNotEmpty) {
                        setState(() {
                          _artworks[index] = ArtworkModel(
                            id: artwork.id,
                            profileId: artwork.profileId,
                            title: newTitle,
                            strokesJson: artwork.strokesJson,
                            createdAt: artwork.createdAt,
                          );
                        });
                        final list = _artworks.map((a) => a.toJson()).toList();
                        await _box.put('gallery_$_profileId', list);
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.buttonGreen),
                    child: const Text("Save"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final childName = ProfileService.to.activeProfile?.name ?? 'My';

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () => Get.back(),
        ),
        title: Text(
          "$childName's Art Gallery 🖼️",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.brush_rounded, color: AppColors.coral),
            onPressed: () => Get.toNamed(AppRoutes.artStudio)?.then((_) => _loadArtworks()),
            tooltip: 'Draw New',
          ),
        ],
      ),
      body: SafeArea(
        child: _artworks.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("🎨", style: TextStyle(fontSize: 64)),
                    const SizedBox(height: 16),
                    Text(
                      "No artwork saved yet!",
                      style: AppTextStyles.titleMedium.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Head to Art Studio and create your first masterpiece!",
                      style: TextStyle(color: Colors.white38, fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => Get.toNamed(AppRoutes.artStudio)?.then((_) => _loadArtworks()),
                      icon: const Icon(Icons.brush, color: Colors.white),
                      label: const Text("Open Art Studio 🖌️", style: TextStyle(fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.purplePrimary,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ],
                ),
              )
            : GridView.builder(
                padding: const EdgeInsets.all(16),
                physics: const BouncingScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.9,
                ),
                itemCount: _artworks.length,
                itemBuilder: (context, index) {
                  final artwork = _artworks[index];

                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.bgMid,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.lavender.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white10,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Center(
                              child: Text("🖼️", style: TextStyle(fontSize: 44)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          artwork.title,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () => _renameArtwork(index),
                              child: const Icon(Icons.edit_rounded, color: AppColors.gold, size: 18),
                            ),
                            GestureDetector(
                              onTap: () => _deleteArtwork(index),
                              child: const Icon(Icons.delete_outline_rounded, color: AppColors.coral, size: 18),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
