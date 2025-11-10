import 'package:b_t_b/common/widgets/loaders/basicLoaders.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/utils/local_storage/localStorage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../data/repositories/authenticationRepository/authenticationRepository.dart';
import '../../../utils/helpers/fullScreenLoader.dart';
import '../../../utils/http/networkManager.dart';

class LoginController extends GetxController {
  // Observable variables for UI state to only build the specific component for which used
  RxBool rememberMe = false.obs;
  // RxBool hidePassword = true.obs;

  // Controllers for text input fields
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  // Form key for validation
  GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();

  //local storage GetX instance
  kLocalStorage localStorage=kLocalStorage();
  final RxBool isLoading = false.obs;
  final userController=Get.put(UserController());

  @override
  void onInit() async {
    super.onInit();
    // Load remembered credentials if available
    final savedEmail = await localStorage.readData('REMEMBER_ME_EMAIL');
    final savedPassword = await localStorage.readData('REMEMBER_ME_PASSWORD');

    if (savedEmail != null && savedPassword != null) {
      emailController.text = savedEmail;
      passwordController.text = savedPassword;
      rememberMe.value = true; // Checkbox stays checked
    }
  }
  //dunc to login with email/pwd and authenticate email
  Future<void> emailAndPasswordSignIn() async {
    try {
      // ✅ Form Validation BEFORE loader
      if (!loginFormKey.currentState!.validate()) {
        // Show inline error messages if form fields are empty
        if (emailController.text.trim().isEmpty) {
          kLoaders.errorSnackBar(
            title: 'Email Required',
            message: 'Please enter your email address.',
          );
        } else if (passwordController.text.trim().isEmpty) {
          kLoaders.warningSnackBar(
            title: 'Password Required',
            message: 'Please enter your password.',
          );
        }
        return; // stop here
      }

      // ✅ Check Internet BEFORE loader
      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        kLoaders.errorSnackBar(
          title: 'No Internet',
          message: 'Please check your connection',
        );
        return;
      }

      // ✅ Now show loader only when ready to proceed
      FFullScreenLoader.openLoadingDialog(
        'Matching information and logging you in...',
        'assets/images/processing.gif',
      );

      // Save Data if "Remember Me" is selected
      if (rememberMe.value) {
        await localStorage.saveData(
          'REMEMBER_ME_EMAIL',
          emailController.text.trim(),
        );
        await localStorage.saveData(
          'REMEMBER_ME_PASSWORD',
          passwordController.text.trim(),
        );
      } else {
        await localStorage.removeData('REMEMBER_ME_EMAIL');
        await localStorage.removeData('REMEMBER_ME_PASSWORD');
      }

      // Authenticate user
      final userCredentials = await AuthenticationRepository.instance
          .loginWithEmailAndPassword(
        emailController.text.trim(),
        passwordController.text.trim(),
      );

      // Stop loader
      FFullScreenLoader.hideLoading();

      // Redirect after login
      AuthenticationRepository.instance.screenRedirect();
    } catch (e) {
      // Handle Errors and Stop Loader
      FFullScreenLoader.hideLoading();
      kLoaders.errorSnackBar(
        title: 'Login Failed',
        message: e.toString(),
      );
    }
  }

  /*Future<void> emailAndPasswordSignIn() async {
    try {
      // Start Loading
      FFullScreenLoader.openLoadingDialog(
          'Matching information and logging you in...', 'assets/images/processing.gif');

      // Check Internet Connectivity
      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        FFullScreenLoader.hideLoading();
        return;
      }

      // Form Validation
      if (!loginFormKey.currentState!.validate()) {
        FFullScreenLoader.hideLoading();
        return;
      }

      // Save Data if "Remember Me" is selected
      // Save or clear credentials depending on "Remember Me"
      if (rememberMe.value) {
        await localStorage.saveData(
            'REMEMBER_ME_EMAIL', emailController.text.trim());
        await localStorage.saveData(
            'REMEMBER_ME_PASSWORD', passwordController.text.trim());
      } else {
        await localStorage.removeData('REMEMBER_ME_EMAIL');
        await localStorage.removeData('REMEMBER_ME_PASSWORD');
      }

      // Authenticate user
      final userCredentials = await AuthenticationRepository.instance
          .loginWithEmailAndPassword(
          emailController.text.trim(), passwordController.text.trim());

      // Stop loader
      FFullScreenLoader.hideLoading();

      // Redirect
      AuthenticationRepository.instance.screenRedirect();
    } catch (e) {
      // Handle Errors and Stop Loader
      FFullScreenLoader.hideLoading();
      kLoaders.errorSnackBar(title: 'Login Failed',message: 'Invalid Credentials ;-(');
    }
  }*/
  //func for google signin authentication
Future<void>googleSignIn()async{
    try{
      FFullScreenLoader.openLoadingDialog('Just a minute, Verifying to Log you in', 'assets/images/processing.gif');
      final isConnected=await NetworkManager.instance.isConnected();
      if(!isConnected){
        FFullScreenLoader.hideLoading();
        return;
      }
      final userCredentials=await AuthenticationRepository.instance.loginWithGoogle(emailController.text.trim(), passwordController.text.trim());
      await userController.saveUserRecord(userCredentials);
      FFullScreenLoader.hideLoading();
      AuthenticationRepository.instance.screenRedirect();
    }catch(e){
      kLoaders.errorSnackBar(title: 'Dang it',message: e.toString());
    }
}
///TODO: implement Twitter login,Note: You need an approved business for this method...
  /*Future<void> twitterSignIn() async {
    try {
      // isLoading(true);
      FFullScreenLoader.openLoadingDialog('Just a minute, Verifying to Log you in', 'assets/images/processing.gif');
      final isConnected=await NetworkManager.instance.isConnected();

      if(!isConnected){
        FFullScreenLoader.hideLoading();
        return;
      }
      final userCredential = await AuthenticationRepository.instance.loginWithTwitter();

      // Handle successful login
      await userController.saveUserRecord(userCredential);
      FFullScreenLoader.hideLoading();
      AuthenticationRepository.instance.screenRedirect();
    } catch (e) {
      print(e);
      kLoaders.errorSnackBar(
        title: 'Twitter Login Failed',
        message: e.toString(),
      );
    }
  }*/
}
class kLocalStorage {
  final _storage = GetStorage();

  Future<void> saveData(String key, String value) async {
    await _storage.write(key, value);
  }

  Future<String?> readData(String key) async {
    return _storage.read<String>(key);
  }

  Future<void> removeData(String key) async {
    await _storage.remove(key);
  }
}
