import 'package:flutter/material.dart';

class EventIndicator extends StatelessWidget {
  final List<Color> colors;

  const EventIndicator({super.key, required this.colors});

  @override
  Widget build(BuildContext context) {
    if (colors.isEmpty) return const SizedBox.shrink();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: colors
          .take(4)
          .map((color) => Container(
                width: 5,
                height: 5,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ))
          .toList(),
    );
  }
}
