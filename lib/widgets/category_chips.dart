import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Chips de filtro por categoría (estilo Crypto/Stock/... del Diseño 3).
class CategoryChips extends StatelessWidget {
  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelected;

  const CategoryChips({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final cat = categories[i];
          final isSel = cat == selected;
          return GestureDetector(
            onTap: () => onSelected(cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: isSel ? AppColors.accentGradient : null,
                color: isSel
                    ? null
                    : (isDark
                        ? Colors.white.withOpacity(0.06)
                        : Colors.white.withOpacity(0.5)),
                border: Border.all(
                  color: isSel
                      ? Colors.transparent
                      : (isDark
                          ? Colors.white.withOpacity(0.12)
                          : Colors.white.withOpacity(0.8)),
                ),
              ),
              child: Text(
                cat,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: isSel
                      ? Colors.white
                      : Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
