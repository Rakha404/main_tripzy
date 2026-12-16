import 'package:flutter/material.dart';

class ChatBotFab extends StatefulWidget {
  final VoidCallback? onPressed;

  const ChatBotFab({super.key, this.onPressed});

  @override
  State<ChatBotFab> createState() => _ChatBotFabState();
}

class _ChatBotFabState extends State<ChatBotFab> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    const Color botColor = Color(0xFF00647B);

    return GestureDetector(
      behavior: HitTestBehavior.opaque, // 👈 Memastikan area lingkaran 100% responsif terhadap sentuhan
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        if (widget.onPressed != null) {
          widget.onPressed!();
        } else {
          Navigator.of(context).pushNamed('/chatbot');
        }
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: botColor,
            boxShadow: [
              BoxShadow(
                color: botColor.withOpacity(0.4),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.smart_toy_outlined,
                color: Colors.white,
                size: 26,
              ),
              Positioned(
                top: 8,
                right: 8,
                child: CircleAvatar(
                  radius: 4,
                  backgroundColor: Color(0xFF22C55E),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}