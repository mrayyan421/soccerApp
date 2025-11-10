import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:b_t_b/utils/device/deviceComponents.dart';
import 'package:flutter/material.dart';

class RoleSelectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  // final String icon;
  final bool isSelected;
  final VoidCallback onTap;

  const RoleSelectionCard({
    Key? key,
    required this.title,
    this.subtitle,
    // required this.icon,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    final double paddingValue = isLandscape
        ? kDeviceComponents.getResponsiveValue(
        context,
        small: 8.0,    // Reduced for landscape
        medium: 10.0,
        large: 12.0
    )
        : kDeviceComponents.getResponsiveValue(
        context,
        small: 10.0,
        medium: 14.0,
        large: 16.0
    );

    final double iconSize = isLandscape
        ? kDeviceComponents.getResponsiveValue(
        context,
        small: 18.0,   // Slightly smaller in landscape
        medium: 20.0,
        large: 22.0
    )
        : kDeviceComponents.getResponsiveValue(
        context,
        small: 20.0,
        medium: 24.0,
        large: 28.0
    );

    final double fontSize = isLandscape
        ? kDeviceComponents.getResponsiveValue(
        context,
        small: 12.0,   // Smaller font in landscape
        medium: 13.0,
        large: 14.0
    )
        : kDeviceComponents.getResponsiveValue(
        context,
        small: 14.0,
        medium: 16.0,
        large: 18.0
    );

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            constraints: const BoxConstraints(
              minHeight: double.infinity,
            ),
            padding: EdgeInsets.all(paddingValue),
            decoration: BoxDecoration(
              gradient: isSelected?LinearGradient(colors: [
                kColorConstants.klElevatedGrdClr1,
                kColorConstants.klElevatedGrdClr2
              ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,):null,
              borderRadius: BorderRadius.circular(kSizes.mediumBorderRadius),
              border: Border.all(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.shade400,
                width: isSelected ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 220, 0.1),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                /*ImageIcon(
                  AssetImage(icon),
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey.shade600,
                  size: iconSize,
                ),*/
                // SizedBox(width: isLandscape ? paddingValue / 2 : paddingValue), // Reduced spacing in landscape
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title with flexible text wrapping
                      Center(
                        child: Text(
                          title,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: fontSize,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.black,
                          ),
                          maxLines: isLandscape ? 3 : 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (subtitle != null) ...[
                        SizedBox(height: isLandscape ? paddingValue / 4 : paddingValue / 3), // Reduced spacing in landscape
                        /*Text(
                          subtitle!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: isLandscape ? fontSize - 1 : fontSize - 2, // Smaller subtitle in landscape
                            color: Colors.grey.shade600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),*/
                      ],
                    ],
                  ),
                ),
                if (!isSelected) SizedBox(width: iconSize, height: iconSize),
              ],
            ),
          ),
          if (isSelected)
            Positioned(
              top: isLandscape ? paddingValue / 3 : paddingValue / 2, // Closer to edge in landscape
              right: isLandscape ? paddingValue / 3 : paddingValue / 2, // Closer to edge in landscape
              child: ImageIcon(
                const AssetImage('assets/icons/check.png'),
                color: Theme.of(context).colorScheme.primary,
                size: isLandscape ? iconSize - 3 : iconSize - 4, // Slightly smaller check in landscape
              ),
            ),
        ],
      ),
    );
  }
}