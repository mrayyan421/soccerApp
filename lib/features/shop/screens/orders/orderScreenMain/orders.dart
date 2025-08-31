import 'package:b_t_b/common/widgets/customizedShapes/appBar.dart';
import 'package:b_t_b/features/shop/screens/orders/ordersList.dart';
import 'package:flutter/material.dart';
import 'package:b_t_b/utils/constants/size.dart';

class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppbar(),
      body: Padding(
        padding: const EdgeInsets.all(kSizes.mediumPadding),
        // -- Orders
        child: SingleChildScrollView(child: Column(
          children: [
            Text('Order History',style: Theme.of(context).textTheme.headlineLarge),
            OrderslistItems(),
          ],
        )),
      ), // Padding
    ); // Scaffold
  }
}
