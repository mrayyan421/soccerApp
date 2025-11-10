/*import 'package:b_t_b/bindings/generalBindings.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/sportmonksAPIService.dart';
import 'package:b_t_b/utils/helpers/locationHelper.dart';
import 'package:b_t_b/utils/http/networkManager.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_storage/get_storage.dart';
import 'data/repositories/authenticationRepository/authenticationRepository.dart';
import 'features/authentication/controllers/initialScreenControllers.dart';
import 'firebase_options.dart';
import 'utils/theme/theme.dart';
import 'package:get/get.dart';

void main() async{
  await GetStorage.init();
  // await LocationHelper.init();
  await dotenv.load(fileName: '.env');
  Get.put(NetworkManager());
  Get.put(SportMonksApiService());

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ).then((FirebaseApp value)=>Get.put(AuthenticationRepository()));
  Get.put(AppLandingController());
  final userCtrl=Get.put(UserController());
  runApp(const Btb());}

class Btb extends StatelessWidget {
  const Btb({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      initialBinding: GeneralBindings(),
      themeMode: ThemeMode.system,
      theme: kAppTheme.lightTheme,
      // darkTheme: kAppTheme.darkTheme,
        home: const Scaffold(backgroundColor: kColorConstants.klAntiqueWhiteColor,body: Center(child: CircularProgressIndicator(color: kColorConstants.klSearchBarColor,),),),
    );
}}*/

import 'package:b_t_b/bindings/generalBindings.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/sportmonksAPIService.dart';
import 'package:b_t_b/utils/helpers/locationHelper.dart';
import 'package:b_t_b/utils/http/networkManager.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_storage/get_storage.dart';
import 'data/repositories/authenticationRepository/authenticationRepository.dart';
import 'features/authentication/controllers/initialScreenControllers.dart';
import 'firebase_options.dart';
import 'utils/theme/theme.dart';
import 'package:get/get.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await dotenv.load(fileName: '.env');

  Get.put(NetworkManager());
  Get.put(SportMonksApiService());

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ).then((FirebaseApp value) => Get.put(AuthenticationRepository()));

  Get.put(AppLandingController());
  final userCtrl = Get.put(UserController());
userCtrl.fetchUserRecord();

  runApp(const Btb());
}

class Btb extends StatelessWidget {
  const Btb({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialBinding: GeneralBindings(),
      themeMode: ThemeMode.system,
      theme: kAppTheme.lightTheme,
      // darkTheme: kAppTheme.darkTheme,

      /// 🟩 FIX: define a proper starting route instead of static Scaffold
      home: SplashOrInitScreen(),
    );
  }
}

/// Simple splash/initial widget — can navigate after setup is done
class SplashOrInitScreen extends StatefulWidget {
  const SplashOrInitScreen({super.key});

  @override
  State<SplashOrInitScreen> createState() => _SplashOrInitScreenState();
}

class _SplashOrInitScreenState extends State<SplashOrInitScreen> {
  @override
  void initState() {
    super.initState();

    /// Wait for GetMaterialApp to mount, then test overlay
    Future.delayed(const Duration(seconds: 2), () {
      Get.snackbar(
        "Overlay Ready",
        "Snackbars are now working 🎉",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        borderRadius: 8,
      );

      // TODO: Replace this with your actual navigation logic, e.g.:
      // Get.offAll(() => const HomeScreen());
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: kColorConstants.klAntiqueWhiteColor,
      body: Center(
        child: CircularProgressIndicator(color: kColorConstants.klSearchBarColor),
      ),
    );
  }
}

