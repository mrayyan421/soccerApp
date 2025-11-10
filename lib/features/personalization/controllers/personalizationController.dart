import 'package:b_t_b/features/personalization/screens/address/addressMain/addNewAddress.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PersonalizationController extends GetxController{
  static PersonalizationController get instance=> Get.find();
  final addController =PageController();
  var currentIndex=0.obs;

  void updatePageIndicator(int index) {//func to update index
    currentIndex.value = index;
  }
  void userAddAddressNavigation(){
    Get.to(const AddNewAddress(),transition: Transition.downToUp,duration: const Duration(milliseconds: 700),);
  }
  void returnPage(){//previous page navigation
    Get.back();
  }
}