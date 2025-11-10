import 'package:b_t_b/features/authentication/models/userModels/userModel.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class FootballerCard extends StatelessWidget {
  final UserModel footballer;
  final VoidCallback onTap;

  const FootballerCard({
    Key? key,
    required this.footballer,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                color: Colors.green[50],
              ),
              child: footballer.profilePic!.isNotEmpty
                  ? Icon(Icons.person, size: 60, color: Colors.grey[400])
                  : Image.network(
                footballer.profilePic??'assets/icons/acct.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(Icons.person, size: 60, color: Colors.grey[400]);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    footballer.lastName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.green[800],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    footballer.firstName + footballer.lastName,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  footballer.height != null
                      ? Text(
                    '${footballer.height} cm',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                    ),
                  )
                      : const SizedBox.shrink(),
              footballer.weight != null
                  ? Text(
                '${footballer.weight} kg',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[500],
                )):SizedBox.shrink()
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}