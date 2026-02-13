import 'package:flutter/material.dart';
import '../brand.dart';              // holds const kBrand = 'Teamwork Capital'

class TeamworkAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TeamworkAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            const SizedBox(width: 8),
            Image.asset('assets/images/teamwork_logo.png', height: 28),
            const SizedBox(width: 8),
            Text(
              kBrand,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
}
