import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class NavBarXIcon extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBack;
  final VoidCallback? onClose;

  const NavBarXIcon({
    super.key,
    required this.title,
    this.showBack = true,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      scrolledUnderElevation: 0,
      centerTitle: true,
      title: Text(
        title,
        style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
      ),
      leading: showBack
          ? IconButton(
              icon: const Icon(CupertinoIcons.clear, color: Colors.black, size: 20),
              onPressed: onClose ?? () => Navigator.of(context).pop(),
            )
          : null,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}