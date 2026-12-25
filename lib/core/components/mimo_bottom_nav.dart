/// Mimo — MimoBottomNav: alt navigasyon çubuğu.
/// 4 sekme + ortada "Çiz" floating buton.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/features/authentication/auth_provider.dart';
import 'package:go_router/go_router.dart';

class MimoBottomNav extends StatefulWidget {
  const MimoBottomNav({super.key});

  @override
  State<MimoBottomNav> createState() => _MimoBottomNavState();
}

class _MimoBottomNavState extends State<MimoBottomNav> {
  int _selectedIndex = 0;

  final List<String> _routes = [
    AppRoutes.home,
    AppRoutes.memories,
    AppRoutes.connectFriend,
    AppRoutes.profile,
  ];

  final List<IconData> _icons = [
    Icons.favorite,
    Icons.access_time,
    Icons.edit,
    Icons.person,
  ];

  final List<String> _labels = [
    'Bugün',
    'Geçmiş',
    'Bağlantılar',
    'Profil',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppDimens.buttonHeight + MediaQuery.of(context).padding.bottom,
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(
          top: BorderSide(
            color: AppColors.navBorder,
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        bottom: true,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).padding.bottom,
            left: AppDimens.spacingM,
            right: AppDimens.spacingM,
            top: AppDimens.spacingS,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(4, (index) {
              final isSelected = _selectedIndex == index;
              return _buildNavItem(
                context: context,
                index: index,
                isSelected: isSelected,
                icon: _icons[index],
                label: _labels[index],
              );
            }),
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
  }) {
    return GestureDetector(
      onTap: () {
        final container = ProviderScope.containerOf(context);
        final auth = container.read(authNotifierProvider.notifier);
        if (!auth.isSignedIn && index != 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Lütfen önce giriş yapın')),
          );
          return;
        }
        setState(() => _selectedIndex = index);
        context.go(_routes[index]);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 20,
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ],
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
      width: 72,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppDimens.radiusFull),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.4),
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
          child: const Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.edit, color: AppColors.textPrimary, size: 20),
                SizedBox(width: 6),
                Text(
                  'Çiz',
                  style: TextStyle(
                    color: AppColors.textPrimary,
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
