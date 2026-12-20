// ignore_for_file: prefer_const_constructors, prefer_const_constructors_in_immutables, use_key_in_widget_constructors
import 'package:flutter/material.dart';

class CustomResponsiveAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final int selectedIndex;
  final Function(int)? onTap;

  CustomResponsiveAppBar({
    required this.selectedIndex,
    this.onTap,
  });

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final showWordmark = MediaQuery.sizeOf(context).width >= 420;

    var isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/logo.jpg',
                width: 24,
                height: 24,
                semanticLabel: showWordmark ? null : 'BookHive',
              ),
              if (showWordmark) ...[
                SizedBox(width: 8),
                Text(
                  'BOOK HIVE',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
          if (isLandscape)
            Row(
              children: [
                if (selectedIndex != 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: TextButton(
                      onPressed: () {
                        if (onTap != null) onTap!(0);
                      },
                      child: Text('Home'),
                    ),
                  ),
                if (selectedIndex != 3)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: TextButton(
                      onPressed: () {
                        if (onTap != null) onTap!(3);
                      },
                      child: Text('About'),
                    ),
                  ),
              ],
            ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: showWordmark ? 16 : 8),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search',
                  prefixIcon: Icon(Icons.search, color: colors.onSurfaceVariant),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: colors.surfaceContainer,
                  contentPadding: EdgeInsets.symmetric(vertical: 0),
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        if (!isLandscape) 
          Builder(builder: (context) {
            return IconButton(
              icon: Icon(Icons.menu, color: colors.primary),
              onPressed: () {
                Scaffold.of(context).openDrawer(); 
              },
            );
          }),
        if (selectedIndex != 1) 
          IconButton(
            icon: Icon(Icons.person, color: colors.primary),
            onPressed: () {
              if (onTap != null) onTap!(1); 
            },
          ),
        if (selectedIndex != 2) 
          IconButton(
            icon: Icon(Icons.shopping_cart, color: colors.primary),
            onPressed: () {
              if (onTap != null) onTap!(2); 
            },
          ),
      ],
    );
  }
}
