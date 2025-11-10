import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AvatarWidget extends StatelessWidget {
  final String? imageUrl;
  final double radius;
  final String fallbackAsset;

  const AvatarWidget({
    Key? key,
    this.imageUrl,
    this.radius = 24,
    this.fallbackAsset = 'assets/icons/acct.png',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return CircleAvatar(radius: radius, backgroundImage: AssetImage(fallbackAsset));
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.grey[200],
      child: ClipOval(
        child: CachedNetworkImage(
          imageUrl: imageUrl!,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          placeholder: (c, s) => Container(color: Colors.grey[300]),
          errorWidget: (c, s, e) => Image.asset(fallbackAsset, fit: BoxFit.cover),
        ),
      ),
    );
  }
}
