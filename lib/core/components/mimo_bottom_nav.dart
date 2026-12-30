/// Mimo — MimoBottomNav: alt navigasyon çubuğu.
/// 4 sekme + ortada "Çiz" floating buton.
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/features/authentication/auth_provider.dart';
import 'package:google_fonts/google_fonts.dart';

class MimoBottomNav extends StatelessWidget {
  const MimoBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const List<IconData> _icons = [
    CupertinoIcons.heart,
    CupertinoIcons.clock,
    CupertinoIcons.person_2,
    CupertinoIcons.person_crop_circle,
  ];

  static const List<IconData> _selectedIcons = [
    CupertinoIcons.heart_fill,
    CupertinoIcons.clock_fill,
    CupertinoIcons.person_2_fill,
    CupertinoIcons.person_crop_circle_fill,
  ];

  static const List<String> _labels = [
    'Bugün',
    'Geçmiş',
    'Bağlantılar',
    'Profil',
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final isNarrow = MediaQuery.sizeOf(context).width < 360;
    return Container(
      height: 68 + bottomInset,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.navBorder, width: 1)),
      ),
      child: SafeArea(
        top: false,
        // The outer container already includes the system inset in its height.
        // Keep SafeArea from consuming it a second time; reserve it in padding.
        bottom: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: bottomInset,
            left: AppDimens.spacingM,
            right: AppDimens.spacingM,
          ),
          child: Row(
            children: List.generate(
              4,
              (index) => Expanded(
                child: _buildNavItem(
                  context: context,
                  index: index,
                  isSelected: selectedIndex == index,
                  icon: selectedIndex == index
                      ? _selectedIcons[index]
                      : _icons[index],
                  label: _labels[index],
                  isNarrow: isNarrow,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required int index,
    required bool isSelected,
    required IconData icon,
    required String label,
    required bool isNarrow,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          final container = ProviderScope.containerOf(context);
          final auth = container.read(authNotifierProvider.notifier);
          if (!auth.isSignedIn && index != 0) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Lütfen önce giriş yapın')),
            );
            return;
          }
          onSelect(index);
        },
        borderRadius: BorderRadius.circular(AppDimens.radiusInput),
        child: SizedBox.expand(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: isNarrow
                      ? (isSelected ? 24 : 22)
                      : (isSelected ? 27 : 25),
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: GoogleFonts.lora(
                    fontSize: isNarrow ? 10 : 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Çiz" floating butonu — nav bar'ın dışında, ekranın ortasında altta konur.
class MimoCreateFab extends StatelessWidget {
  const MimoCreateFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppDimens.radiusFull),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.24),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDimens.radiusFull),
          onTap: onPressed,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.edit, color: Colors.white, size: 20),
                const SizedBox(width: 6),
                Text(
                  'Çiz',
                  style: GoogleFonts.lora(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
