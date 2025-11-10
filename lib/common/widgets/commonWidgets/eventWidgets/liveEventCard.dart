import 'package:b_t_b/utils/constants/size.dart';
import 'package:b_t_b/utils/device/deviceComponents.dart';
import 'package:flutter/material.dart';

class LiveEventCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final int viewers;
  final VoidCallback? onPressed1;
  final VoidCallback? onPressed2;
  final bool isLive;

  const LiveEventCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.viewers = 0,
    this.onPressed1,
    this.onPressed2,
    this.isLive = false,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isLandscape = screenSize.width > screenSize.height;

    return Container(
      width: double.infinity,
      height: isLandscape
          ? screenSize.height / 2.5
          : screenSize.height / 4.7,
      margin: const EdgeInsets.symmetric(vertical: kSizes.mediumPadding),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2196F3), Color(0xFF6DD5FA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return isLandscape
              ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium!
                            .copyWith(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 6),
                    Text(subtitle,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall!
                            .copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 20)),
                    const SizedBox(height: 6),
                    if (!isLive)
                      Text('$viewers watching',
                          style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
              Expanded(
                flex: 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: onPressed1,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                              kSizes.mediumBorderRadius),
                          color: const Color(0xff4A84C7),
                        ),
                        padding: EdgeInsets.all(kSizes.smallPadding),
                        child: Text(
                          isLive ? 'Watch now' : 'Join Event',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall!
                              .copyWith(
                              fontWeight: FontWeight.w300,
                              color: Colors.white,
                              fontSize: 15),
                        ),
                      ),
                    ),
                    if (isLive)
                      TextButton(
                        onPressed: onPressed2,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                                kSizes.mediumBorderRadius),
                            color: const Color(0xff4A84C7),
                          ),
                          padding: EdgeInsets.all(kSizes.smallPadding),
                          child: Text(
                            'Share',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall!
                                .copyWith(
                                fontWeight: FontWeight.w300,
                                color: Colors.white,
                                fontSize: 15),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          )
              : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium!
                          .copyWith(fontWeight: FontWeight.w500)),
                  if (!isLive)
                    Text('06:00',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium!
                            .copyWith(fontWeight: FontWeight.w600)),
                ],
              ),
              Text(subtitle,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall!
                      .copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: 20)),
              if (!isLive)
                Text('$viewers watching',
                    style: const TextStyle(color: Colors.white70)),
              Row(
                children: [
                  TextButton(
                    onPressed: onPressed1,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                            kSizes.mediumBorderRadius),
                        color: const Color(0xff4A84C7),
                      ),
                      padding: EdgeInsets.all(kSizes.smallPadding),
                      child: Text(
                        isLive ? 'Watch now' : 'Join Event',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall!
                            .copyWith(
                            fontWeight: FontWeight.w300,
                            color: Colors.white,
                            fontSize: 15),
                      ),
                    ),
                  ),
                  if (isLive)
                    TextButton(
                      onPressed: onPressed2,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                              kSizes.mediumBorderRadius),
                          color: const Color(0xff4A84C7),
                        ),
                        padding: EdgeInsets.all(kSizes.smallPadding),
                        child: Text(
                          'Share',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall!
                              .copyWith(
                              fontWeight: FontWeight.w300,
                              color: Colors.white,
                              fontSize: 15),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
