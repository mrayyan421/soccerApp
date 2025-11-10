import 'package:flutter/material.dart';

class ToggleArrowIcon extends StatefulWidget {
  const ToggleArrowIcon({super.key});

  @override
  State<ToggleArrowIcon> createState() => _ToggleArrowIconState();
}

class _ToggleArrowIconState extends State<ToggleArrowIcon> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          isExpanded = !isExpanded;
        });
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (Widget child, Animation<double> animation) {
          return RotationTransition(
            turns: child.key == const ValueKey('up')
                ? Tween(begin: 0.5, end: 1.0).animate(animation)
                : Tween(begin: 1.0, end: 0.5).animate(animation),
            child: child,
          );
        },
        child: Icon(
          isExpanded ? Icons.arrow_drop_down : Icons.arrow_drop_down,
          key: ValueKey(isExpanded ? 'up' : 'down'),
          color: Colors.grey[600],
          size: 24,
        ),
      ),
    );
  }
}