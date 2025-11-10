// Updated VenuesScreen using extracted widgets
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../../common/widgets/coachWidgets/reusableCoachWidgets.dart';
import '../../../common/widgets/commonWidgets/venueWidgets/venueCard.dart';
import '../../../common/widgets/commonWidgets/venueWidgets/venueDetailsSheet.dart';
import '../../../common/widgets/commonWidgets/venueWidgets/venueEmptySearch.dart';
import '../../../common/widgets/commonWidgets/venueWidgets/venueError.dart';
import '../../../common/widgets/commonWidgets/venueWidgets/venueShimmerLoader.dart';
import '../../../common/widgets/customizedShapes/appBar.dart';
import '../../../utils/constants/colorConstants.dart';
import '../controllers/venueController.dart';
import '../models/venueModel.dart';

class VenuesScreen extends StatelessWidget {
  VenuesScreen({Key? key}) : super(key: key);

  final venueController = Get.put(VenueController());
  final RefreshController _refreshController = RefreshController();
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: const CustomAppbar(
        gradientClr1: kColorConstants.klElevatedGrdClr1,
        gradientClr2: kColorConstants.klElevatedGrdClr2,
      ),
      body: Column(
        children: [
          // Search Bar
          Obx(() => _buildSearchBar()),

          // Statistics
          StatisticsWidget(
            icon1: Icons.map,
            icon2: Icons.location_city,
            icon3: Icons.people,
            title1: 'Venue',
            title2: 'City',
            title3: 'Capacity',
            onTap1: () { /*FOR FETCHING LOCATION*/ },
            onTap2: () { /*FOR FETCHING CITY*/ },
            onTap3: () { /*FOR FETCHING PEOPLE IN AREA*/ }, icon4: null, onTap4: () {  }, title4: '',
          ),

          // Venues List
          Expanded(
            child: _buildVenuesList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search venues, cities...',
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          suffixIcon: venueController.searchQuery.value.isNotEmpty
              ? IconButton(
            icon: const Icon(Icons.clear, color: Colors.grey),
            onPressed: () {
              _searchController.clear();
              venueController.clearSearch();
            },
          )
              : null,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 12),
        ),
        onChanged: venueController.searchVenues,
      ),
    );
  }

  Widget _buildVenuesList() {
    return Obx(() {
      if (venueController.isLoading.value && venueController.venues.isEmpty) {
        return const VenueShimmerLoader();
      }

      if (venueController.errorMessage.value.isNotEmpty &&
          venueController.venues.isEmpty) {
        return VenueErrorWidget(venueController: venueController);
      }

      if (venueController.filteredVenues.isEmpty &&
          venueController.searchQuery.value.isNotEmpty) {
        return const VenueEmptySearch();
      }

      return SmartRefresher(
        controller: _refreshController,
        onRefresh: _onRefresh,
        onLoading: _onLoading,
        enablePullUp: venueController.hasMore.value,
        header: const ClassicHeader(),
        footer: CustomFooter(
          builder: (BuildContext context, LoadStatus? mode) {
            Widget body;
            if (mode == LoadStatus.idle) {
              body = const Text("pull up load");
            } else if (mode == LoadStatus.loading) {
              body = const CircularProgressIndicator();
            } else if (mode == LoadStatus.failed) {
              body = const Text("Load Failed! Click retry!");
            } else if (mode == LoadStatus.canLoading) {
              body = const Text("release to load more");
            } else {
              body = const Text("No more data");
            }
            return Container(
              height: 55.0,
              child: Center(child: body),
            );
          },
        ),
        child: ListView.builder(
          itemCount: venueController.filteredVenues.length,
          itemBuilder: (context, index) {
            final venue = venueController.filteredVenues[index];
            return VenueCard(
              venue: venue,
              onTap: () => _showVenueDetails(venue),
            );
          },
        ),
      );
    });
  }

  void _onRefresh() async {
    await venueController.refreshVenues();
    _refreshController.refreshCompleted();
  }

  void _onLoading() async {
    await venueController.loadMoreVenues();
    _refreshController.loadComplete();
  }

  void _showVenueDetails(VenueModel venue) {
    showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => VenueDetailsSheet(venue: venue, context: context),
    );
  }
}