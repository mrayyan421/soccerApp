import 'dart:async';
import 'package:b_t_b/common/widgets/loaders/basicLoaders.dart';
import 'package:b_t_b/common/widgets/successScreen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class VerifyEmailController extends GetxController {
  static VerifyEmailController get instance => Get.find();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  Timer? _verificationTimer;
  bool _emailSent = false;

  @override
  void onInit() {
    super.onInit();
    sendEmailIfNeeded();
    _startAutoRedirect();
  }

  @override
  void onClose() {
    _verificationTimer?.cancel();
    super.onClose();
  }

  /// 🔹 Sends email verification only if not already sent recently
  Future<void> sendEmailIfNeeded() async {
    final user = _auth.currentUser;

    if (user == null) {
      kLoaders.errorSnackBar(
        title: "No user found",
        message: "Please log in again.",
      );
      return;
    }

    if (_emailSent) return; // prevent duplicate sends on rebuilds

    try {
      await user.sendEmailVerification();
      _emailSent = true;
      kLoaders.successSnackBar(
        title: "Verification Email Sent",
        message: "Please check your inbox (and spam folder).",
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'too-many-requests') {
        kLoaders.errorSnackBar(
          title: "Too Many Requests",
          message:
          "You’ve sent too many verification requests. Please wait a few minutes before trying again.",
        );
      } else {
        kLoaders.errorSnackBar(
          title: "Email Send Failed",
          message: e.message ?? "An unknown error occurred.",
        );
      }
    } catch (e) {
      kLoaders.errorSnackBar(
        title: "Unexpected Error",
        message: e.toString(),
      );
    }
  }

  /// 🔹 Periodically checks if the user has verified their email
  void _startAutoRedirect() {
    _verificationTimer =
        Timer.periodic(const Duration(seconds: 3), (timer) async {
          await _auth.currentUser?.reload();
          final user = _auth.currentUser;

          if (user?.emailVerified ?? false) {
            timer.cancel();
            Get.offAll(
              const SuccessScreen(
                subTitle: 'Congratulations! Your email has been verified.',
                btnText: 'Get Started with Globul...',
              ),
            );
          }
        });
  }

  /// 🔹 Manual check button (if you add one in UI)
  Future<void> manuallyCheckVerifiedEmail() async {
    await _auth.currentUser?.reload();
    final currentUser = _auth.currentUser;
    if (currentUser != null && currentUser.emailVerified) {
      Get.offAll(
        const SuccessScreen(
          subTitle: 'Congratulations! Email Verified.',
          btnText: 'Continue to Login',
        ),
      );
    } else {
      kLoaders.errorSnackBar(
        title: "Still Pending",
        message: "Your email is not verified yet. Please check your inbox.",
      );
    }
  }
}
