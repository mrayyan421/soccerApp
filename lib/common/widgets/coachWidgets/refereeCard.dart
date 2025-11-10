import 'package:b_t_b/features/news/models/refereeModel.dart';
import 'package:flutter/material.dart';

import '../../../features/news/models/coachModel.dart';

class RefereeCard extends StatelessWidget {
  final Referee referee;
  final VoidCallback onTap;

  const RefereeCard({
    Key? key,
    required this.referee,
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
          mainAxisSize: MainAxisSize.min, // ✅ Let content define height
          children: [
            Container(
              height: 120, // ✅ Fixed height for image section
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                color: Colors.blue[50],
              ),
              child: referee.imagePath.isEmpty
                  ? Icon(Icons.person, size: 60, color: Colors.grey[400])
                  : Image.network(
                referee.imagePath,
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
                    referee.commonName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.blue[800],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    referee.fullName,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  referee.age!=null?Text(
                    'Age: ${referee.age}',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                    ),
                  ):const SizedBox.shrink(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}