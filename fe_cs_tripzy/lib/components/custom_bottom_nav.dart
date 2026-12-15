import 'package:flutter/material.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;

  const CustomBottomNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    const Color activeColor = Color(0xFFFF6B00);
    const Color primaryColor = Color(0xFF00647B);
    const Color inactiveColor = Colors.grey;

    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      clipBehavior: Clip.antiAlias,
      elevation: 10,
      color: Colors.white,
      child: SizedBox(
        height: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              context: context,
              icon: Icons.explore_outlined,
              label: 'Eksplorasi',
              isSelected: currentIndex == 0,
              route: '/dashboard',
              color: primaryColor,
            ),
            _buildNavItem(
              context: context,
              icon: Icons.tune,
              label: 'Jelajah',
              isSelected: currentIndex == 1,
              route: '/jelajah',
              color: primaryColor,
            ),
            Expanded(
              child: InkWell(
                onTap: () => Navigator.pushReplacementNamed(context, '/lens'),
                child: Padding(
                  padding: const EdgeInsets.only(top: 28),
                  child: Text(
                    'Lens',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: currentIndex == 2 ? FontWeight.bold : FontWeight.w500,
                      color: currentIndex == 2 ? activeColor : inactiveColor,
                    ),
                  ),
                ),
              ),
            ),
            _buildNavItem(
              context: context,
              icon: Icons.confirmation_num_outlined,
              label: 'Pesanan',
              isSelected: currentIndex == 3,
              route: '/my_trip',
              color: primaryColor,
            ),
            _buildNavItem(
              context: context,
              icon: Icons.person_outline,
              label: 'Profil',
              isSelected: currentIndex == 4,
              route: '/profile',
              color: primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required bool isSelected,
    required String route,
    required Color color,
  }) {
    return Expanded(
      child: InkWell(
        onTap: () {
          if (!isSelected) {
            Navigator.pushReplacementNamed(context, route);
          }
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? color : Colors.grey,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? color : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// WIDGET TOMBOL LENS MELAYANG (CustomLensFab)
// ==========================================
class CustomLensFab extends StatefulWidget {
  final bool isSelected;
  const CustomLensFab({super.key, this.isSelected = false});

  @override
  State<CustomLensFab> createState() => _CustomLensFabState();
}

class _CustomLensFabState extends State<CustomLensFab> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    const Color fabColor = Color(0xFFFF6B00);

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        Navigator.pushReplacementNamed(context, '/lens');
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _isPressed ? const Color(0xFFE05E00) : fabColor,
            boxShadow: [
              BoxShadow(
                color: fabColor.withOpacity(_isPressed ? 0.6 : 0.35),
                blurRadius: _isPressed ? 12 : 8,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: const Icon(
            Icons.center_focus_strong,
            color: Colors.white,
            size: 28,
          ),
        ),
      ),
    );
  }
}