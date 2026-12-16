import 'package:flutter/material.dart';

/// Temporary screen for tabs that later phases will build.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({
    required this.title,
    required this.icon,
    required this.comingIn,
    super.key,
  });

  final String title;
  final IconData icon;
  final String comingIn;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: colors.primary),
            const SizedBox(height: 16),
            Text(comingIn, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}
