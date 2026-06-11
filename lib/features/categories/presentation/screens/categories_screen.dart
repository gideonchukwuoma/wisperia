import 'package:flutter/material.dart';

import '../../../../app/constants/app_radius.dart';
import '../../../../app/constants/app_spacing.dart';
import '../../../../core/widgets/platform/platform_scaffold.dart';
import '../../data/local_categories.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  static const routeName = 'categories';
  static const routePath = '/categories';

  @override
  Widget build(BuildContext context) {
    final categories = LocalCategories.all;

    return PlatformScaffold(
      appBarTitle: 'Categories',
      body: GridView.builder(
        padding: const EdgeInsets.all(AppSpacing.xl),
        itemCount: categories.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: AppSpacing.lg,
          crossAxisSpacing: AppSpacing.lg,
          childAspectRatio: 2.1,
        ),
        itemBuilder: (context, index) {
          final category = categories[index];
          return Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Text(
              category.name,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          );
        },
      ),
    );
  }
}
