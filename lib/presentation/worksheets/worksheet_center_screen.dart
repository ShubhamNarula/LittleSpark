import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../data/models/worksheet_model.dart';
import '../../data/datasources/worksheets_data.dart';
import '../../services/audio_service.dart';
import '../../services/profile_service.dart';
import '../../services/worksheet_pdf_service.dart';
import 'interactive_worksheet_screen.dart';

class WorksheetCenterScreen extends StatefulWidget {
  const WorksheetCenterScreen({Key? key}) : super(key: key);

  @override
  State<WorksheetCenterScreen> createState() => _WorksheetCenterScreenState();
}

class _WorksheetCenterScreenState extends State<WorksheetCenterScreen> {
  void _openDigitalTraceWorksheet(WorksheetModel ws) {
    HapticUtil.medium();
    AudioService.to.playButtonTap();
    Get.to(
      () => InteractiveWorksheetScreen(initialCategory: ws.category),
      transition: Transition.fadeIn,
    );
  }

  @override
  Widget build(BuildContext context) {
    final worksheets = WorksheetsData.allWorksheets;
    final childName = ProfileService.to.activeProfile?.name ?? 'Explorer';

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
          "Worksheet Center 📝",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top Quick Play Banner: Digital Worksheet Trace & Color
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: GestureDetector(
                onTap: () {
                  HapticUtil.medium();
                  Get.to(() => const InteractiveWorksheetScreen(initialCategory: 'Shapes'));
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.purplePrimary, Color(0xFF6366F1)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.purplePrimary.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(child: Text("✏️", style: TextStyle(fontSize: 26))),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Digital Trace & Color 🎨",
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            SizedBox(height: 2),
                            Text(
                              "Trace shapes, letters & numbers with 8 interactive sheets!",
                              style: TextStyle(color: Colors.white70, fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 18),
                    ],
                  ),
                ),
              ),
            ),

            // Worksheets List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                physics: const BouncingScrollPhysics(),
                itemCount: worksheets.length,
                itemBuilder: (context, index) {
                  final ws = worksheets[index];

                  return GestureDetector(
                    onTap: () => _openDigitalTraceWorksheet(ws),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.bgMid,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppColors.borderLight),
                        boxShadow: const [
                          BoxShadow(color: Color(0x06000000), blurRadius: 8, offset: Offset(0, 3)),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: AppColors.purplePrimary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Center(
                              child: Text(ws.emoji, style: const TextStyle(fontSize: 28)),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.purplePrimary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    ws.category,
                                    style: const TextStyle(color: AppColors.purplePrimary, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  ws.title,
                                  style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary, fontSize: 15),
                                ),
                                Text(
                                  "Trace & Color • 8 Digital Sheets • PDF Ready",
                                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.print_rounded, color: AppColors.purplePrimary),
                            onPressed: () {
                              HapticUtil.selection();
                              WorksheetPdfService.generateAndPrintWorksheet(ws, childName: childName);
                            },
                            tooltip: 'Print PDF',
                          ),
                          const SizedBox(width: 4),
                          ElevatedButton(
                            onPressed: () => _openDigitalTraceWorksheet(ws),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.purplePrimary,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            ),
                            child: const Text("Trace ✏️", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
