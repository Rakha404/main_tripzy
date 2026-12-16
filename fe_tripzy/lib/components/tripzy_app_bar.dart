import 'package:flutter/material.dart';

class TripzyAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showBackButton;
  final String? titleText;
  final VoidCallback? onBackPressed;
  final VoidCallback? onSettingsPressed;
  final VoidCallback? onNotificationPressed;
  final VoidCallback? onProfilePressed;
  final bool showNotificationBadge;

  const TripzyAppBar({
    super.key,
    this.showBackButton = true,
    this.titleText,
    this.onBackPressed,
    this.onSettingsPressed,
    this.onNotificationPressed,
    this.onProfilePressed,
    this.showNotificationBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFF00647B);

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: showBackButton ? 0 : 16,
      leading: showBackButton
          ? IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black87),
              onPressed: onBackPressed ?? () => Navigator.maybePop(context),
            )
          : null,
      title: titleText != null
          ? Text(
              titleText!,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            )
          : _buildLogoTitle(),
      actions: [
        // 1. Icon Gear / Pengaturan (BARU DITAMBAHKAN)
        IconButton(
          onPressed: onSettingsPressed ??
              () {
                // Rute default ke pengaturn jika ada
                Navigator.pushNamed(context, '/settings');
              },
          icon: const Icon(
            Icons.settings_outlined,
            color: Colors.black87,
            size: 22,
          ),
        ),

        // 2. Icon Notifikasi (Lonceng)
        IconButton(
          onPressed: onNotificationPressed ??
              () => Navigator.pushNamed(context, '/notifikasi'),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.notifications_none_outlined,
                color: Colors.black87,
                size: 22,
              ),
              if (showNotificationBadge)
                Positioned(
                  right: 2,
                  top: 2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),

        // 3. Avatar / Profil
        Padding(
          padding: const EdgeInsets.only(right: 16.0, left: 4.0),
          child: GestureDetector(
            onTap: onProfilePressed ??
                () => Navigator.pushNamed(context, '/profil'),
            child: CircleAvatar(
              radius: 15,
              backgroundColor: primaryColor,
              child: const Icon(
                Icons.person,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Widget Logo Tripzy INDONESIA
  Widget _buildLogoTitle() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            color: Color(0xFF00647B),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.flight_takeoff,
            color: Colors.white,
            size: 16,
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text(
              'Tripzy',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00647B),
                height: 1.0,
              ),
            ),
            SizedBox(height: 1),
            Text(
              'INDONESIA',
              style: TextStyle(
                fontSize: 7.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFFB45309),
                letterSpacing: 1.2,
                height: 1.0,
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}