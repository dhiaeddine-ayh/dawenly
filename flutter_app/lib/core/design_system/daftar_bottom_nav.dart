import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../widgets/dw_bottom_nav.dart';
import 'dynamic_animations.dart';
import 'dawenly_vector_shapes.dart';

/// =========================================================================
/// شريط التنقل السفلي السحابي المنحوت بمتجهات رياضية دقيقة (Cloud Bottom Nav)
/// مرسوم بلغة دارت البرمجية 100% عبر CustomPainter
/// =========================================================================
class DaftarBottomNav extends StatelessWidget {
  final DwTab currentTab;
  final ValueChanged<DwTab> onTabSelected;
  final VoidCallback onMorePressed;

  const DaftarBottomNav({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
    required this.onMorePressed,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final double barHeight = 72.0;
    final double totalHeight = barHeight + (bottomPadding > 0 ? bottomPadding : 4.0);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        height: totalHeight,
        margin: EdgeInsets.zero,
        alignment: Alignment.bottomCenter,
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            // 1. هيكل الغيمة البيضاء الكلايمورفيكية المنحوتة بالمتجهات
            Positioned(
              left: 0,
              right: 0,
              bottom: bottomPadding > 0 ? bottomPadding * 0.3 : 0,
              height: barHeight,
              child: const CustomPaint(
                painter: CloudNavExactPainter(),
              ),
            ),

            // 2. عناصر التنقل والأزرار التفاعلية
            Positioned(
              left: 0,
              right: 0,
              bottom: bottomPadding > 0 ? bottomPadding * 0.3 : 0,
              height: barHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 1. الرئيسية (اليمين في RTL)
                  Expanded(
                    child: _buildNavItem(
                      tab: DwTab.overview,
                      icon: Icons.home_rounded,
                      label: 'الرئيسية',
                      isSelected: currentTab == DwTab.overview,
                      onTap: () => onTabSelected(DwTab.overview),
                    ),
                  ),

                  // 2. الصحة (بدلاً من العادات بناءً على طلب المستخدم)
                  Expanded(
                    child: _buildNavItem(
                      tab: DwTab.health,
                      icon: Icons.favorite_rounded,
                      label: 'الصحة',
                      isSelected: currentTab == DwTab.health,
                      onTap: () => onTabSelected(DwTab.health),
                    ),
                  ),

                  // مسافة مخصصة للزر الأوسط المرتفع (+)
                  const SizedBox(width: 58),

                  // 3. المهام
                  Expanded(
                    child: _buildNavItem(
                      tab: DwTab.tasks,
                      icon: Icons.calendar_today_rounded,
                      label: 'المهام',
                      isSelected: currentTab == DwTab.tasks,
                      onTap: () => onTabSelected(DwTab.tasks),
                    ),
                  ),

                  // 4. المزيد (اليسار في RTL)
                  Expanded(
                    child: DynamicPressable(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onMorePressed();
                      },
                      pressedScale: 0.90,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.more_horiz_rounded,
                            size: 24,
                            color: Color(0xFF6B45A8),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'المزيد',
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF6B45A8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 3. الزر الأوسط المرتفع الدائري (+) بتأثير 3D وإطار ذهبي
            Positioned(
              top: -12,
              child: DynamicPressable(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  onTabSelected(DwTab.tasks);
                },
                pressedScale: 0.88,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF6E28E0),
                        Color(0xFF4A149E),
                      ],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFFFC42E),
                      width: 2.2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x454A149E),
                        blurRadius: 16,
                        offset: Offset(0, 7),
                      ),
                      BoxShadow(
                        color: Color(0x30FFC42E),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required DwTab tab,
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final activeColor = const Color(0xFF4B1896);
    final inactiveColor = const Color(0xFF7551B0);

    return DynamicPressable(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      pressedScale: 0.90,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 23,
            color: isSelected ? activeColor : inactiveColor,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? activeColor : inactiveColor,
            ),
          ),
          if (isSelected) ...[
            const SizedBox(height: 2),
            Container(
              width: 16,
              height: 2.5,
              decoration: BoxDecoration(
                color: activeColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ] else ...[
            const SizedBox(height: 4.5),
          ],
        ],
      ),
    );
  }
}
