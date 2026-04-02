import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CategoryList extends StatefulWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const CategoryList({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  State<CategoryList> createState() => _CategoryListState();
}

class _CategoryListState extends State<CategoryList> {
  final List<String> categories = const [
    "Explore",
    "Shirt",
    "Pant",
    "Shoes",
    "Accessories",
  ];

  late int selectedIndex;

  @override
  void initState() {
    super.initState();
    selectedIndex = categories.indexOf(widget.selected);
    if (selectedIndex < 0) selectedIndex = 0;
  }

  @override
  void didUpdateWidget(covariant CategoryList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) {
      final idx = categories.indexOf(widget.selected);
      setState(() => selectedIndex = idx < 0 ? 0 : idx);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final isSelected = selectedIndex == index;

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {
                setState(() => selectedIndex = index);
                widget.onChanged(categories[index]);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primaryColor
                      : AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  categories[index],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? const Color.fromARGB(255, 255, 255, 255)
                        : const Color.fromARGB(255, 255, 255, 255),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
