import 'package:b_t_b/common/widgets/customizedShapes/appBar.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:flutter/material.dart';

import '../../../../common/widgets/commonWidgets/eventWidgets/eventNearCard.dart';
import '../../../../common/widgets/commonWidgets/eventWidgets/liveEventCard.dart';
import '../../../../common/widgets/commonWidgets/eventWidgets/quickActionButton.dart';
import '../../../../common/widgets/commonWidgets/eventWidgets/statsCard.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: CustomAppbar(gradientClr1: kColorConstants.klElevatedGrdClr1, gradientClr2: kColorConstants.klElevatedGrdClr2),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔍 Search Bar
            //todo:make it reusable
            TextField(
              decoration: InputDecoration(
                hintText: 'Find players, games, events...',
                hintStyle: Theme.of(context).textTheme.displaySmall!.copyWith(color: Colors.blueGrey),
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),

            // 📊 Stats Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              ///todo: add onpressed
              children: const [
                Expanded(
                    child: StatCard(
                        title: 'Recommendations',
                        value: '2.4k',
                        color1: kColorConstants.klElevatedGrdClr1,
                        color2: kColorConstants.klElevatedGrdClr2,
                        icon: Icons.thumb_up)),
                SizedBox(width: 10),
                Expanded(
                    child: StatCard(
                        title: 'Live Now',
                        value: '156',
                        color1: kColorConstants.klElevatedGrdClr1,
                        color2: kColorConstants.klElevatedGrdClr2,
                        icon: Icons.play_circle_fill)),
                SizedBox(width: 10),
                Expanded(
                    child: StatCard(
                        title: 'Events Today',
                        value: '89',
                        color1: kColorConstants.klElevatedGrdClr1,
                        color2: kColorConstants.klElevatedGrdClr2,
                        icon: Icons.event)),
              ],
            ),
            SizedBox(height: kSizes.smallPadding),

            Text('LIVE NOW 🔴',
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold,color: Colors.black,fontSize: 14)),
            // 🔴 Live Event
            LiveEventCard(
              title: 'Mike Elvis vs Egypt',
              subtitle: 'Cup Finals',
              viewers: 837,
              isLive: false,
              onPressed1: (){
                ///todo: add controller method here
              },
            ),
            Text('Events Near You 📍',
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold,color: Colors.black,fontSize: 14)),

            // 📍 Event Near You
            LiveEventCard(isLive:true,title: 'Events Near You', subtitle: 'IMBap Mental Health Awareness Workshop',),
            /*const EventNearCard(
              title: 'IMBap Mental Health Awareness Workshop',
              time: 'Today, 8:00 PM',
              location: 'Zen Hub - Los Altos',
            ),*/

            SizedBox(height: kSizes.mediumPadding),

            // 🧭 Quick Actions (like “Go Live”, “Global Text”, etc.)
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                QuickActionButton(isStats:true,label: "Go Live", icon: Icons.live_tv,onTap: (){
                  ///todo:add controller method
                  print('object');
                },),
                QuickActionButton(isStats:true,label: 'Globul Text', icon: Icons.language,onTap: (){
                  ///todo:add controller method
                  print('object');
                },),
                QuickActionButton(isStats:true,label: 'My Goals', icon: Icons.sports_soccer_outlined,onTap: (){
                  ///todo:add controller method
                  print('object');
                },),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


