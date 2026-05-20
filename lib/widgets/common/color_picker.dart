import 'package:flutter/material.dart';

class ColorPicker extends StatelessWidget {
  final int selectedColor;
  final ValueChanged<int> onColorSelected;

  static const List<int> presetColors = [
    0xFF4285F4, // Blue
    0xFF34A853, // Green
    0xFFFBBC05, // Yellow
    0xFFEA4335, // Red
    0xFF9C27B0, // Purple
    0xFF00BCD4, // Cyan
    0xFFFF9800, // Orange
    0xFF795548, // Brown
    0xFF607D8B, // Blue Grey
    0xFFE91E63, // Pink
  ];

  const ColorPicker({
    super.key,
    required this.selectedColor,
    required this.onColorSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: presetColors.map((color) {
        final isSelected = color == selectedColor;
        return GestureDetector(
          onTap: () => onColorSelected(color),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Color(color),
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(
                      color: Theme.of(context).colorScheme.onSurface,
                      width: 3,
                    )
                  : null,
            ),
            child: isSelected
                ? Icon(
                    Icons.check,
                    color: ThemeData.estimateBrightnessForColor(Color(color)) ==
                            Brightness.dark
                        ? Colors.white
                        : Colors.black,
                    size: 20,
                  )
                : null,
          ),
        );
      }).toList(),
    );
  }
}
