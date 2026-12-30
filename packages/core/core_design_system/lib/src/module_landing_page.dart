import 'package:core_theme/core_theme.dart';
import 'package:flutter/material.dart';

class ModuleLandingPage extends StatelessWidget {
  const ModuleLandingPage({
    required this.title,
    required this.description,
    super.key,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Card(
            color: colors.surfaceContainerLow,
            margin: const EdgeInsets.all(AppSpacing.page),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.card),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.element),
                  Text(description),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
