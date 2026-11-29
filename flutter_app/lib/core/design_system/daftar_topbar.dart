import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants.dart';
import 'dynamic_animations.dart';

class DaftarTopBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onMenuPressed;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onNotificationsPressed;
  final VoidCallback? onStatsPressed;
  final VoidCallback? onProfilePressed;
  final int unreadNotificationsCount;
  final String userName;

  const DaftarTopBar({
    super.key,
    this.onMenuPressed,
    this.onRefresh,
    this.onNotificationsPressed,
    this.onStatsPressed,
    this.onProfilePressed,
    this.unreadNotificationsCount = 0,
    this.userName = 'دَوْلي',
  });

  @override
  Size get preferredSize => const Size.fromHeight(68.0);

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.only(
        top: topPadding + 4,
        bottom: 6,
        left: 18,
        right: 18,
      ),
      color: Colors.transparent,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // اليمين في RTL: البروفايل مع الصورة واسم المستخدم وسهم القائمة
          DynamicPressable(
            onTap: onProfilePressed,
            pressedScale: 0.95,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // الصورة الدائرية البنفسجية
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.brand,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.brand.withOpacity(0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // سهم القائمة
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF5C2999),
                  size: 20,
                ),
                const SizedBox(width: 4),
                // اسم المستخدم
                Text(
                  userName.isNotEmpty ? userName : 'دَوْلي',
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF261047),
                  ),
                ),
              ],
            ),
          ),

          // اليسار في RTL: أزرار التحكم الثلاثة الدائرية الكلايمورفيك
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. زر المخطط / الإحصائيات (3 أعمدة)
              _buildTopIconButton(
                icon: const Icon(
                  Icons.bar_chart_rounded,
                  color: Color(0xFF53248C),
                  size: 22,
                ),
                onTap: onStatsPressed ?? () => onRefresh?.call(),
              ),
              const SizedBox(width: 10),

              // 2. زر جرس الإشعارات مع النقطة الحمراء
              _buildTopIconButton(
                icon: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    const Icon(
                      Icons.notifications_none_rounded,
                      color: Color(0xFF53248C),
                      size: 21,
                    ),
                    if (unreadNotificationsCount > 0)
                      Positioned(
                        top: -3,
                        right: -3,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFF3B30),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
                onTap: onNotificationsPressed,
              ),
              const SizedBox(width: 10),

              // 3. زر القائمة الجانبية (☰)
              _buildTopIconButton(
                icon: const Icon(
                  Icons.menu_rounded,
                  color: Color(0xFF53248C),
                  size: 22,
                ),
                onTap: onMenuPressed,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTopIconButton({
    required Widget icon,
    required VoidCallback? onTap,
  }) {
    return DynamicPressable(
      onTap: onTap,
      pressedScale: 0.92,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Color(0xFFFAF6FE),
            ],
          ),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 1.5,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x144A149E),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: icon,
      ),
    );
  }
}
