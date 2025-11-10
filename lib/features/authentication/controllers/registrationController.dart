import 'dart:convert';
import 'dart:io';

import 'package:b_t_b/common/widgets/loaders/basicLoaders.dart';
import 'package:b_t_b/data/repositories/authenticationRepository/authenticationRepository.dart';
import 'package:b_t_b/data/repositories/userRepository/userRepository.dart';
import 'package:b_t_b/features/authentication/models/userModels/userModel.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/utils/helpers/fullScreenLoader.dart';
import 'package:b_t_b/utils/http/networkManager.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../bottomNavBar.dart';
import '../../../common/widgets/successScreen.dart';
import '../../../data/repositories/userRepository/eventRepository.dart';
import '../screens/privacyPolicy.dart';

class RegistrationController extends GetxController {
 static RegistrationController get instance => Get.find();

 // RegistrationController vars
 final firstName = TextEditingController();
 final lastName = TextEditingController();
 final RxString gender = 'Male'.obs; // Make it observable
 final Rx<DateTime> dob = DateTime.now().obs; // Make it observable
 final TextEditingController dayController = TextEditingController();
 final TextEditingController monthController = TextEditingController();
 final TextEditingController yearController = TextEditingController();

 final email = TextEditingController();
 final password = TextEditingController();
 final confirmPassword = TextEditingController();
 final phoneNumber = TextEditingController();
 GlobalKey<FormState> registrationFormKey = GlobalKey<FormState>();
 var userType = Rxn<String>();
 var isTermsAccepted = false.obs;

 final ImagePicker _picker = ImagePicker();
 final Rx<File?> selectedImage = Rx<File?>(null);

 // Method to set gender
 void setGender(String selectedGender) {
  gender.value = selectedGender;
 }

 // Method to set date of birth
 void setDateOfBirth(DateTime date) {
  dob.value = date;
 }

 // Method to parse date from text controllers
 DateTime? parseDateOfBirth() {
  try {
   final day = int.tryParse(dayController.text);
   final month = int.tryParse(monthController.text);
   final year = int.tryParse(yearController.text);

   if (day != null && month != null && year != null) {
    return DateTime(year, month, day);
   }
   return null;
  } catch (e) {
   return null;
  }
 }

 // func to check matching passwords
 bool isPasswordMatching() {
  if (password.text != confirmPassword.text) {
   kLoaders.errorSnackBar(
    title: 'Password Mismatch',
    message: 'Passwords do not match. Please try again.',
   );
   return false;
  }
  return true;
 }

 // Function to check if the checkbox is checked
 bool isCheckboxChecked() {
  if (!isTermsAccepted.value) {
   kLoaders.errorSnackBar(
    title: 'Terms & Conditions',
    message: 'You must accept the Terms & Conditions to proceed.',
   );
   return false;
  }
  return true;
 }

 void privacyPolicyPageNav() {
  Get.to(
   const TermsAndConditionsPage(),
   transition: Transition.rightToLeftWithFade,
  );
 }

 /// Pick image locally — no upload yet
 Future<void> pickImage() async {
  final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
  if (pickedFile != null) {
   selectedImage.value = File(pickedFile.path);
   update();
  }
 }

 /// Convert selected image to Base64 string
 Future<String?> convertImageToBase64() async {
  if (selectedImage.value == null) return null;
  try {
   final bytes = await selectedImage.value!.readAsBytes();
   return base64Encode(bytes);
  } catch (e) {
   print("Image conversion failed: $e");
   return null;
  }
 }

 // Main Registration method
 Future<void> register() async {
  try {
   // Show loader
   FFullScreenLoader.openLoadingDialog(
    'Processing your information...',
    'assets/images/processing.gif',
   );

   // ✅ Check Internet
   final isConnected = await NetworkManager.instance.isConnected();
   if (!isConnected) {
    FFullScreenLoader.hideLoading();
    kLoaders.errorSnackBar(
     title: 'No Internet',
     message: 'Please check your connection.',
    );
    return;
   }

   // ✅ Validate form
   if (!registrationFormKey.currentState!.validate()) {
    FFullScreenLoader.hideLoading();
    kLoaders.errorSnackBar(
     title: 'Form Error',
     message: 'Please fill all required fields.',
    );
    return;
   }

   // ✅ Password check
   if (!isPasswordMatching()) {
    FFullScreenLoader.hideLoading();
    return;
   }

   // ✅ Checkbox check
   if (!isCheckboxChecked()) {
    FFullScreenLoader.hideLoading();
    return;
   }

   // ✅ Parse and validate date of birth
   final parsedDob = parseDateOfBirth();
   if (parsedDob == null) {
    FFullScreenLoader.hideLoading();
    kLoaders.errorSnackBar(
     title: 'Invalid Date',
     message: 'Please enter a valid date of birth.',
    );
    return;
   }

   // ✅ Validate gender is selected
   if (gender.value.isEmpty) {
    FFullScreenLoader.hideLoading();
    kLoaders.errorSnackBar(
     title: 'Gender Required',
     message: 'Please select your gender.',
    );
    return;
   }

   // ✅ Register user
   final userCredentials = await AuthenticationRepository()
       .registerWithEmailAndPassword(
    email.text.trim(),
    password.text.trim(),
   );

   final firebaseUser = userCredentials.user!;
   final uid = firebaseUser.uid;

   // ✅ Send verification email
   await firebaseUser.sendEmailVerification();

   // ✅ Convert image to Base64 (if selected)
   String? base64Image;
   if (selectedImage.value != null) {
    final bytes = await selectedImage.value!.readAsBytes();
    base64Image = base64Encode(bytes);
   }

   // ✅ Create user model with ALL fields including DOB and gender
   final user = UserModel(
    uid: uid,
    firstName: firstName.text.trim(),
    lastName: lastName.text.trim(),
    email: email.text.trim(),
    dob: parsedDob, // Use the parsed DOB
    gender: gender.value, // Use the selected gender
    role: userType.value ?? '', // Default to Customer if not selected
    phoneNumber: phoneNumber.text.trim(),
    profilePic: base64Image ?? '',
    createdAt: DateTime.now(),
    favoriteProductIds: [],
    orderIds: [],
    ordersPlaced: [],
    shopName: userType.value == 'Seller' ? 'Globul' : '', // Set shopName for sellers
   );

   // ✅ Save to Firestore
   final userRepository = Get.put(UserRepository());
   await userRepository.saveUserRecord(user);

   // await _initializeUserEvents(firebaseUser.uid);
   // ✅ Hide loader
   FFullScreenLoader.hideLoading();

   // ✅ Check both: image uploaded & email verified
   await firebaseUser.reload(); // Refresh verification status
   final isEmailVerified = firebaseUser.emailVerified;

   if (base64Image != null && base64Image.isNotEmpty && isEmailVerified) {
    // Both conditions satisfied → go to NavigationMenu
    Get.offAll(() => const NavigationMenu());
   } else {
    // Go to success screen to prompt verification
    Get.offAll(() => SuccessScreen(
     subTitle: base64Image == null
         ? 'Please verify your email and upload a profile picture to continue.'
         : 'Please verify your email to continue.',
     btnText: 'Continue',
    ));
   }
  } catch (e) {
   FFullScreenLoader.hideLoading();
   kLoaders.errorSnackBar(
    title: 'Error',
    message: e.toString(),
   );

   // Cleanup partially created user (optional)
   final currentUser = FirebaseAuth.instance.currentUser;
   if (currentUser != null) {
    try {
     await UserRepository.instance.deleteUser(currentUser.uid);
    } catch (_) {
     kLoaders.errorSnackBar(
      title: 'Cleanup Error',
      message: 'Failed to remove partial data. Please contact support.',
     );
    }
   }
  }
 }


/*import 'dart:convert';
import 'dart:io';

import 'package:b_t_b/common/widgets/loaders/basicLoaders.dart';
import 'package:b_t_b/data/repositories/authenticationRepository/authenticationRepository.dart';
import 'package:b_t_b/data/repositories/userRepository/userRepository.dart';
import 'package:b_t_b/features/authentication/models/userModels/userModel.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/utils/helpers/fullScreenLoader.dart';
import 'package:b_t_b/utils/http/networkManager.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../bottomNavBar.dart';
import '../../../common/widgets/successScreen.dart';
import '../screens/privacyPolicy.dart';

class RegistrationController extends GetxController {
 static RegistrationController get instance => Get.find();
 // RegistrationController vars
 final firstName = TextEditingController();
 final lastName = TextEditingController();
 String gender = "Male";
 final DateTime dob=DateTime.now();
 final TextEditingController dayController = TextEditingController();
 final TextEditingController monthController = TextEditingController();
 final TextEditingController yearController = TextEditingController();

 final email = TextEditingController(); // For email input
 final password = TextEditingController(); // For password input
 final confirmPassword = TextEditingController(); // For confirm password input
 final phoneNumber = TextEditingController(); // For phone number input
 GlobalKey<FormState> registrationFormKey = GlobalKey<FormState>(); // Form validation key
 var userType = Rxn<String>(); //default=null,true=customer,false=seller
 var genderStr = Rxn<String>();
 var isTermsAccepted = false.obs; // Observable to track checkbox value

 final ImagePicker _picker = ImagePicker();
 final Rx<File?> selectedImage = Rx<File?>(null);

 // func to check matching passwords
 bool isPasswordMatching() {
  if (password.text != confirmPassword.text) {
   kLoaders.errorSnackBar(
    title: 'Password Mismatch',
    message: 'Passwords do not match. Please try again.',
   );
   return false; // Return false if passwords don't match
  }
  return true; // Return true if passwords match
 }
 // Function to check if the checkbox is checked
 bool isCheckboxChecked() {
  if (!isTermsAccepted.value) {
   kLoaders.errorSnackBar(
    title: 'Terms & Conditions',
    message: 'You must accept the Terms & Conditions to proceed.',
   );
   return false; // Return false if checkbox is not checked
  }
  return true; // Return true if checkbox is checked
 }

 void privacyPolicyPageNav(){
  Get.to(
   const TermsAndConditionsPage(),
   transition: Transition.rightToLeftWithFade,
  );
 }
 /// Pick image locally — no upload yet
 Future<void> pickImage() async {
  final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
  if (pickedFile != null) {
   selectedImage.value = File(pickedFile.path);
   update(); // if using GetBuilder or setState in widget
  }
 }

 /// Convert selected image to Base64 string
 Future<String?> convertImageToBase64() async {
  if (selectedImage == null) return null;
  try {
   final bytes = await selectedImage.value!.readAsBytes();
   return base64Encode(bytes);
  } catch (e) {
   print("Image conversion failed: $e");
   return null;
  }
 }
 // Registration method
 Future<void> register() async {
  try {
   // Show loader
   FFullScreenLoader.openLoadingDialog(
    'Processing your information...',
    'assets/images/processing.gif',
   );

   // ✅ Check Internet
   final isConnected = await NetworkManager.instance.isConnected();
   if (!isConnected) {
    FFullScreenLoader.hideLoading();
    kLoaders.errorSnackBar(
     title: 'No Internet',
     message: 'Please check your connection.',
    );
    return;
   }

   // ✅ Validate form
   if (!registrationFormKey.currentState!.validate()) {
    FFullScreenLoader.hideLoading();
    kLoaders.errorSnackBar(
     title: 'Form Error',
     message: 'Please fill all required fields.',
    );
    return;
   }

   // ✅ Password check
   if (!isPasswordMatching()) {
    FFullScreenLoader.hideLoading();
    return;
   }

   // ✅ Checkbox check
   if (!isCheckboxChecked()) {
    FFullScreenLoader.hideLoading();
    return;
   }

   // ✅ Register user
   final userCredentials = await AuthenticationRepository()
       .registerWithEmailAndPassword(
    email.text.trim(),
    password.text.trim(),
   );

   final firebaseUser = userCredentials.user!;
   final uid = firebaseUser.uid;

   // ✅ Send verification email
   await firebaseUser.sendEmailVerification();

   // ✅ Convert image to Base64 (if selected)
   String? base64Image;
   if (selectedImage.value != null) {
    final bytes = await selectedImage.value!.readAsBytes();
    base64Image = base64Encode(bytes);
   }

   // ✅ Create user model
   final user = UserModel(
    uid: uid,
    firstName: firstName.text.trim(),
    lastName: lastName.text.trim(),
    email: email.text.trim(),
    dob: dob,
    role: userType.string ?? '',
    gender: genderStr.string ?? '',
    createdAt: DateTime.now(),
    profilePic: base64Image ?? '',
   );

   // ✅ Save to Firestore (or local storage)
   final userRepository = Get.put(UserRepository());
   await userRepository.saveUserRecord(user);

   // ✅ Hide loader
   FFullScreenLoader.hideLoading();

   // ✅ Check both: image uploaded & email verified
   await firebaseUser.reload(); // Refresh verification status
   final isEmailVerified = firebaseUser.emailVerified;

   if (base64Image != null &&
       base64Image.isNotEmpty &&
       isEmailVerified) {
    // Both conditions satisfied → go to NavigationMenu
    Get.offAll(() => const NavigationMenu());
   } else {
    // Go to success screen to prompt verification
    Get.offAll(() => const SuccessScreen(
     subTitle:
     'Please verify your email and upload a profile picture to continue.',
     btnText: 'Continue',
    ));
   }
  } catch (e) {
   FFullScreenLoader.hideLoading();
   kLoaders.errorSnackBar(
    title: 'Error',
    message: e.toString(),
   );

   // Cleanup partially created user (optional)
   final currentUser = FirebaseAuth.instance.currentUser;
   if (currentUser != null) {
    try {
     await UserRepository.instance.deleteUser(currentUser.uid);
    } catch (_) {
     kLoaders.errorSnackBar(
      title: 'Cleanup Error',
      message: 'Failed to remove partial data. Please contact support.',
     );
    }
   }
  }
  final userCredentials=await AuthenticationRepository().registerWithEmailAndPassword(email.text.trim(), password.text.trim());
  final user=UserModel(uid:userCredentials.user!.uid,firstName: firstName.text.trim(),gender: genderStr.string, email: email.text.trim(),lastName: lastName.text.trim(), role: userType.string, createdAt: DateTime.now());
  final userRepository=Get.put(UserRepository());
  await userRepository.saveUserRecord(user);
 }*/

 /*Future<void> register() async {
  bool isFormSubmitted = false; // Flag to track successful submission

  try {
   FFullScreenLoader.openLoadingDialog('Processing your information', 'assets/images/processing.gif');

   // Check internet connectivity
   final isConnected = await NetworkManager.instance.isConnected();
   if (!isConnected) {
    kLoaders.errorSnackBar(
     title: 'No Internet',
     message: 'Please check your connection.',
    );
   // Check if any user button is selected
   /*if (userType.value == null) {
    kLoaders.errorSnackBar(
     title: 'User Type Error',
     message: 'Please select whether you are registering as a Customer or a Seller.',
    );
    return; // Stop execution if no button is selected
   }*/

   // Validate form fields
   if (!registrationFormKey.currentState!.validate()) {
    kLoaders.errorSnackBar(
     title: 'Form Error',
     message: 'Please fill all required fields.',
    );
    return;
   }


   // Check if passwords match
   if (!isPasswordMatching()) return; // Stop execution if mismatch

   // Check if the checkbox is checked
   if (!isCheckboxChecked()) return; // Stop execution if not checked

    return;
   }

   // Show loading dialog
   FFullScreenLoader.openLoadingDialog(
    'Processing details',
    'assets/images/processing.gif',
   );

   isFormSubmitted = true;

   // Register user with email and password
   final userCredentials = await AuthenticationRepository().registerWithEmailAndPassword(email.text.trim(), password.text.trim());
   print("Current Firebase user after registration: ${FirebaseAuth.instance.currentUser?.email}");
   // Create user model
   final user = UserModel(
    uid: userCredentials.user!.uid,
    firstName:firstName.text.trim(),
    lastName:lastName.text.trim(),
    email: email.text.trim(),
    dob: dob,
    role: userType.string,
    gender: genderStr.string,
    createdAt: DateTime.now(),
    profilePic: UserController.instance.user.value.profilePic!.isNotEmpty?selectedImage.value!.path:'assets/icons/acct.png'
   );

   // Save user record
   final userRepository = Get.put(UserRepository());
   await userRepository.saveUserRecord(user);

   // Hide the loading dialog
   FFullScreenLoader.hideLoading();

   // Hide the loading dialog
   FFullScreenLoader.hideLoading();

// Check if profile picture is uploaded
   if (selectedImage.value != null && selectedImage.value!.path.isNotEmpty) {
    // Navigate to NavigationMenu
    Get.off(() => const ());
   } else {
    // Navigate to SuccessScreen if profilePic is not uploaded
    Get.off(() => const SuccessScreen(
     subTitle: 'A verification email has been sent to your email address. Please verify your email to continue.',
     btnText: 'Continue',
    ));
   }
   // Navigate to the SuccessScreen
   Get.off(() => const SuccessScreen(
    subTitle: 'A verification email has been sent to your email address. Please verify your email to continue.',
    btnText: 'Continue',
   ));

  } catch (e) {
   kLoaders.errorSnackBar(
    title: 'Error',
    message: e.toString(),
   );
   FFullScreenLoader.hideLoading();
   final currentUser=FirebaseAuth.instance.currentUser;
   if(currentUser!=null){
   try{
    await UserRepository.instance.deleteUser(currentUser.uid);//delete user acct if registration fails
   }catch(e){
    kLoaders.errorSnackBar(title: 'Error',message: 'Failed to clear data. Kindly Contact Support');
   }
  }
   final userCredentials=await AuthenticationRepository().registerWithEmailAndPassword(email.text.trim(), password.text.trim());
   final user=UserModel(uid:userCredentials.user!.uid,firstName: firstName.text.trim(),gender: genderStr.string, email: email.text.trim(),lastName: lastName.text.trim(), role: userType.string, createdAt: DateTime.now());
   final userRepository=Get.put(UserRepository());
   await userRepository.saveUserRecord(user);
  }
 }*/
}
