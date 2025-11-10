import 'package:b_t_b/features/personalization/controllers/addressController.dart';
import 'package:b_t_b/utils/device/deviceComponents.dart';
import 'package:country_picker_plus/country_picker_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../utils/constants/colorConstants.dart';

class CustomTextField extends StatefulWidget {
  final String hintText;
  final IconData prefixIcon;
  final bool isPassword;
  final bool isCountryField;
  final TextEditingController? controller;
  final Function(String)? onCountrySelected;
  final Function(String)? onStateSelected;
  final Function(String)? onCitySelected;

  const CustomTextField({
    super.key,
    required this.hintText,
    required this.prefixIcon,
    this.isPassword = false,
    this.isCountryField = false,
    this.controller,
    this.onCountrySelected,
    this.onStateSelected,
    this.onCitySelected,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool isExpanded = true;
  String selectedCountry = '';
  String selectedState = '';
  String selectedCity = '';

  final addressCtrl = Get.put(AddressController());

  void toggleIcon() {
    setState(() {
      isExpanded = !isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    // If it's a country field, show the country picker
    if (widget.isCountryField) {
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

      return CountryPickerPlus(
        isRequired: true,
        countryLabel: 'Country',
        stateLabel: 'State',
        cityLabel: 'City',
        countryHintText: widget.hintText,
        countrySearchHintText: "Search Country",
        bottomSheetDecoration: bottomSheetDecoration,
        decoration: fieldDecoration,
        searchDecoration: searchDecoration,
        onCountrySelected: (value) {
          addressCtrl.selectedCountry.value = value;
          widget.onCountrySelected?.call(value);
        },
        onCountrySaved: (value) {
          if (value != null) {
            addressCtrl.selectedCountry.value = value;
            widget.onCountrySelected?.call(value);
          }
        },
        onStateSelected: (value) {
          addressCtrl.selectedState.value = value;
          widget.onStateSelected?.call(value);
        },
        onStateSaved: (value) {
          if (value != null) {
            addressCtrl.selectedState.value = value;
            widget.onStateSelected?.call(value);
          }
        },
        onCitySelected: (value) {
          addressCtrl.selectedCity.value = value;
          widget.onCitySelected?.call(value);
        },
        onCitySaved: (value) {
          if (value != null) {
            addressCtrl.selectedCity.value = value;
            widget.onCitySelected?.call(value);
          }
        },
      );
    }

    // Regular text field for non-country fields
    return Container(
      width: kDeviceComponents.screenWidth(context) * 0.5,
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey[300]!,
          width: 1,
        ),
      ),
      child: TextField(
        controller: widget.controller,
        obscureText: widget.isPassword,
        style: const TextStyle(
          fontSize: 16,
          color: Colors.black87,
        ),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: TextStyle(
            color: Colors.grey[500],
            fontSize: 16,
          ),
          prefixIcon: Icon(
            widget.prefixIcon,
            color: Colors.grey[600],
            size: 20,
          ),
          suffixIcon: widget.isPassword
              ? IconButton(
            icon: Icon(
              Icons.visibility_outlined,
              color: Colors.grey[600],
              size: 20,
            ),
            onPressed: () {
              // Handle visibility toggle
            },
          )
              : GestureDetector(
            onTap: toggleIcon,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return RotationTransition(
                  turns: child.key == const ValueKey('up')
                      ? Tween(begin: 0.5, end: 1.0).animate(animation)
                      : Tween(begin: 1.0, end: 0.5).animate(animation),
                  child: child,
                );
              },
              child: Icon(
                isExpanded
                    ? Icons.arrow_drop_down_circle_outlined
                    : Icons.arrow_drop_down_circle_outlined,
                key: ValueKey(isExpanded ? 'up' : 'down'),
                color: Colors.grey[600],
                size: 20,
              ),
            ),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}