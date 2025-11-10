import 'package:b_t_b/common/styles/styledElevatedButton.dart';
import 'package:b_t_b/common/widgets/customizedShapes/appBar.dart';
import 'package:b_t_b/features/authentication/screens/registration/registration3.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:country_picker_plus/country_picker_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common/widgets/loaders/basicLoaders.dart';
import '../../../../common/widgets/commonWidgets/loginWidgets/loginStatement.dart';
import '../../../personalization/controllers/addressController.dart';
import '../../../personalization/controllers/userController.dart';
import '../../controllers/initialScreenControllers.dart';

class RegistrationPage2 extends StatelessWidget {
  RegistrationPage2({Key? key}) : super(key: key);

  final addressCtrl = Get.put(AddressController());
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    addressCtrl.fetchUserAddress();
    // 🎨 field styling
    var fieldDecoration = CPPFDecoration(
      textStyle: Theme.of(context).textTheme.bodyLarge,
      labelStyle: Theme.of(context).textTheme.labelSmall,
      hintStyle: Theme.of(context).textTheme.displaySmall,
      margin: const EdgeInsets.symmetric(vertical: 10),
      innerColor: kColorConstants.klAntiqueWhiteColor,
      filled: true,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: kColorConstants.klElevatedGrdClr1),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: kColorConstants.klElevatedGrdClr2.withOpacity(0.2)),
      ),
    );

    final bottomSheetDecoration = CPPBSHDecoration(
      closeColor: kColorConstants.klElevatedGrdClr1,
      itemDecoration: BoxDecoration(
        color: Color.fromARGB(224, 32, 21, 129),
        borderRadius: BorderRadius.circular(8),
      ),
      itemsPadding: const EdgeInsets.all(8),
      itemsSpace: const EdgeInsets.symmetric(vertical: 4),
      itemTextStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey.withOpacity(0.1)),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
    );

    final searchDecoration = CPPSFDecoration(
      height: 45,
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 10),
      filled: true,
      margin: const EdgeInsets.symmetric(vertical: 8),
      hintStyle: Theme.of(context).textTheme.bodySmall,
      searchIconColor: Colors.white,
      textStyle: Theme.of(context).textTheme.bodySmall,
      innerColor: kColorConstants.klAntiqueWhiteColor,
      border: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(10),
      ),
    );

    return Scaffold(
      appBar: const CustomAppbar(
        gradientClr1: kColorConstants.klElevatedGrdClr1,
        gradientClr2: kColorConstants.klElevatedGrdClr2,
        isHome: false,
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              /// Profile avatar
              Hero(
                tag: 'LoginScreenTag',
                child: Obx(() {
                  final networkImg = UserController.instance.user.value.profilePic;
                  final img = networkImg!.isNotEmpty
                      ? NetworkImage(networkImg)
                      : const AssetImage('assets/icons/acct.png');
                  return CircleAvatar(
                    radius: kSizes.xxlargIcon,
                    backgroundImage: img as ImageProvider,
                  );
                }),
              ),
              const SizedBox(height: kSizes.largePadding),

              Text('Select where you reside',style: Theme.of(context).textTheme.displayMedium!.copyWith(color: Colors.black),),
              CountryPickerPlus(
                isRequired: true,
                countryLabel: 'Country',
                stateLabel: 'State',
                cityLabel: 'City',
                countryHintText: "Tap to Select Country",
                countrySearchHintText: "Search Country",
                bottomSheetDecoration: bottomSheetDecoration,
                decoration: fieldDecoration,
                searchDecoration: searchDecoration,
                // hideFields: true,
                onCountrySelected: (value) {
                  addressCtrl.selectedCountry.value = value;
                },
                onCountrySaved: (value) {
                  if (value != null) {
                    addressCtrl.selectedCountry.value = value;
                  }
                },
                  onStateSelected: (value){
                    addressCtrl.selectedState.value=value;
                  },
                onStateSaved: (value){
                  if (value != null)addressCtrl.selectedState.value=value;
                },
                onCitySelected: (value){
                  addressCtrl.selectedCity.value=value;
                },
                onCitySaved: (value){
                  if(value!=null)addressCtrl.selectedCity.value=value;
                },
              ),

              const SizedBox(height: 20),

              /// Continue button
              StyledElevatedButton(
                gradientClr1: kColorConstants.klElevatedGrdClr1,
                gradientClr2: kColorConstants.klElevatedGrdClr2,
                btnText: 'CONTINUE',
                onPressed: () {
                  if (_formKey.currentState?.validate() == true) {
                    _formKey.currentState?.save();
                    if (addressCtrl.selectedCountry.value.isNotEmpty) {
                      Get.to(() => RegistrationPage3(),
                          transition: Transition.leftToRightWithFade);
                    } else {
                      kLoaders.errorSnackBar(
                        title: 'Invalid Selection',
                        message: 'Select your country',
                      );
                    }
                  }
                },
              ),

              const SizedBox(height: 20),

              /// Login statement
              LoginStatetment(
                onTap: () => AppLandingController.instance.loginPageNavigation(),
                statement: 'Already have an account?',
                navVar: 'Login',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
