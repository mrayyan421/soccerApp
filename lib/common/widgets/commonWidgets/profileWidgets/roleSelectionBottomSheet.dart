import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../../../features/authentication/models/userModels/userModel.dart';
import '../../../../features/personalization/controllers/userController.dart';
import '../../../../utils/constants/colorConstants.dart';


class RoleSelectionBottomSheet extends StatelessWidget {
  RoleSelectionBottomSheet({super.key});

  final userController = Get.put(UserController());

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        left: 16,
        right: 16,
        top: 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Select Your Role',
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: kColorConstants.klAntiqueWhiteColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            // Role Selection List - Using GetBuilder for reactivity
            GetBuilder<UserController>(
              id: 'role-selection', // Specific ID for targeted updates
              builder: (controller) {
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: UserModel.allRoles.length,
                  itemBuilder: (context, index) {
                    final role = UserModel.allRoles[index];
                    final isSelected = controller.user.value.role == role;

                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      child: Card(
                        elevation: 2,
                        color: isSelected ? Colors.blue[50] : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isSelected ? Colors.blue : Colors.grey[300]!,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: Icon(
                            _getRoleIcon(role),
                            color: isSelected ? Colors.blue : Colors.grey[600],
                            size: 28,
                          ),
                          title: Text(
                            role,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? Colors.blue : Colors.grey[800],
                            ),
                          ),
                          trailing: isSelected
                              ? Icon(Icons.check_circle, color: Colors.blue, size: 28)
                              : null,
                          onTap: () async {
                            await controller.updateUserRole(role);
                            // Force update the GetBuilder with specific ID
                            controller.update(['role-selection']);
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Current selection will be saved automatically',
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: kColorConstants.klGreyColor1,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // Helper method to get icons for different roles
  IconData _getRoleIcon(String role) {
    switch (role) {
      case UserModel.roleHighSchoolPlayer:
        return Icons.school;
      case UserModel.roleMiddleSchoolPlayer:
        return Icons.school_outlined;
      case UserModel.semiProPlayer:
        return Icons.sports_soccer;
      case UserModel.youthAcademyPlayer:
        return Icons.emoji_events_outlined;
      case UserModel.roleFan:
        return Icons.favorite;
      case UserModel.roleCoach:
        return Icons.sports;
      case UserModel.roleTrainer:
        return Icons.fitness_center;
      case UserModel.roleOther:
        return Icons.person;
      default:
        return Icons.person;
    }
  }
}