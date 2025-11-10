import 'package:b_t_b/common/widgets/coachWidgets/footballerCard.dart';
import 'package:b_t_b/features/news/controllers/userListController.dart';
import 'package:b_t_b/features/news/screens/coachScreens/playerDetails.dart';
import 'package:b_t_b/features/news/screens/coachScreens/refereeDetails.dart';
import 'package:b_t_b/features/personalization/controllers/addressController.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/widgets/coachWidgets/coachAppBar.dart';
import '../../../../common/widgets/coachWidgets/coachCard.dart';
import '../../../../common/widgets/coachWidgets/playerCard.dart';
import '../../../../common/widgets/coachWidgets/refereeCard.dart';
import '../../../../common/widgets/coachWidgets/reusableCoachWidgets.dart';
import '../../../../common/widgets/coachWidgets/searchBar.dart';
import '../../../../data/repositories/userRepository/addressRepository.dart';
import '../../../personalization/models/addressModel.dart';
import '../../controllers/coachController.dart';
import '../../controllers/playerController.dart';
import '../../controllers/refereeController.dart';
import '../../models/coachModel.dart';
import '../coachScreens/coachDetails.dart';
import '../coachScreens/footballerDetails.dart';

class FootballerListView extends StatefulWidget {
  @override
  _FootballerListViewState createState() => _FootballerListViewState();
}

class _FootballerListViewState extends State<FootballerListView> {
  final _coachController = Get.put(CoachController());
  final _refereeController = Get.put(RefereeController());
  final _playerController = Get.put(PlayerController());
  final _addressCtrl = Get.put(AddressController());
  final _userListController = Get.put(UserListController());
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _coachController.loadMoreCoaches();
      _userListController.fetchAllUsers();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: const FootballerAppBar(title: 'Football Enthusiasts'),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: EdgeInsets.all(16),
            child: CoachSearchBar(
              // controller: _searchController,
              onSearch: _coachController.searchCoaches,
              // onClear: _controller.clearSearch,
            ),
          ),

          // Error Message
          Obx(() => _coachController.errorMessage.isNotEmpty
              ? Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _coachController.errorMessage,
                            style: TextStyle(color: Colors.red[700]),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, size: 18),
                          onPressed: _coachController.clearError,
                        ),
                      ],
                    ),
                  ),
                )
              : SizedBox.shrink()),

          StatisticsWidget(
            icon1: Icons.sports,
            icon2: Icons.sports_soccer,
            icon3: Icons.people,
            icon4: Icons.person,
            title1: 'Coaches',
            onTap1: _coachController.refreshCoaches,//TODO:add logic in the grid view to display respective cards respective of the button tapped
            title2: 'Referees',
            onTap2: _refereeController.refreshReferees,//TODO:add logic in the grid view to display respective cards respective of the button tapped
            title3: 'Players',
            onTap3: _playerController.refreshPlayers,//TODO:add logic in the grid view to display respective cards respective of the button tapped
            title4: 'Others',
            onTap4: _userListController.refreshUsers,
          ),

          // Coaches List
          Expanded(
            child: Obx(() {
              if (_coachController.isLoading && _coachController.coaches.isEmpty) {
                return _buildLoadingIndicator();
              }

              if (_coachController.filteredCoaches.isEmpty) {
                return _buildEmptyState();
              }

              return RefreshIndicator(
                onRefresh: () async {
                  _coachController.refreshCoaches();
                  _refereeController.refreshReferees();
                  _playerController.refreshPlayers();
                },
                child: GridView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.all(16),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _getCrossAxisCount(context),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: _coachController.filteredCoaches.length +
                      _refereeController.filteredReferees.length +
                      _playerController.filteredPlayers.length +
                      _userListController.filteredFootballers.length +
                      (_coachController.hasMore || _refereeController.hasMore || _playerController.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    final coachCount = _coachController.filteredCoaches.length;
                    final refereeCount = _refereeController.filteredReferees.length;
                    final playerCount = _playerController.filteredPlayers.length;
                    final footBallerCount = _userListController.filteredFootballers.length;
                    final totalCount = coachCount + refereeCount + playerCount + footBallerCount;

                    // Load more indicator
                    if (index >= totalCount) {
                      return _buildLoadMoreIndicator();
                    }

                    // Coaches section
                    if (index < coachCount) {
                      final coach = _coachController.filteredCoaches[index];
                      return CoachCard(
                        coach: coach,
                        onTap: () => Get.to(() => CoachDetailView(coach: coach)),
                      );
                    }
                    // Referees section
                    else if (index < coachCount + refereeCount) {
                      final refereeIndex = index - coachCount;
                      final referee = _refereeController.filteredReferees[refereeIndex];
                      return RefereeCard(
                        referee: referee,
                        onTap: () => Get.to(() => RefereeDetailView(referee: referee)),
                      );
                    }
                    // Players section
                    else if (index < coachCount + refereeCount + playerCount) {
                      final playerIndex = index - coachCount - refereeCount;
                      final player = _playerController.filteredPlayers[playerIndex];
                      return PlayerCard(
                        player: player,
                        onTap: () => Get.to(() => PlayerDetailView(player: player)),
                      );
                    }
                    // Footballers (Users) section
                    else {
                      final footballerIndex = index - coachCount - refereeCount - playerCount;
                      final footballer = _userListController.filteredFootballers[footballerIndex];
                      // final address= _addressCtrl.selectedCountry;
                      return FootballerCard(
                          footballer: footballer,
                          onTap: () async {
                            try {
                              // Fetch the footballer's address from their addresses subcollection
                              final addressRepo = AddressRepository();
                              final footballerAddresses = await addressRepo.getUserAddressesForUser(footballer.uid);

                              // Get the default address or first address
                              final footballerAddress = footballerAddresses.firstWhere(
                                    (addr) => addr.isDefault,
                                orElse: () => footballerAddresses.isNotEmpty ? footballerAddresses.first : AddressModel.empty(),
                              );

                              Get.to(() => FootballerDetailView(
                                user: footballer,
                                userAddress: footballerAddress,
                              ));
                            } catch (e) {
                              // If address fetch fails, proceed with empty address
                              Get.to(() => FootballerDetailView(
                                user: footballer,
                                userAddress: AddressModel.empty(),
                              ));
                            }
                          }
                      );
                    }
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[800]!),
          ),
          SizedBox(height: 16),
          Text(
            'Loading Coaches...',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 80,
            color: Colors.grey[400],
          ),
          SizedBox(height: 16),
          Text(
            _coachController.searchQuery.isNotEmpty
                ? 'No coaches found for "${_coachController.searchQuery}"'
                : 'No coaches available',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          if (_coachController.searchQuery.isNotEmpty)
            TextButton(
              onPressed: _coachController.clearSearch,
              child: Text('Clear Search'),
            ),
        ],
      ),
    );
  }

  Widget _buildLoadMoreIndicator() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[800]!),
        ),
      ),
    );
  }

  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 4;
    if (width > 800) return 3;
    if (width > 600) return 2;
    return 2;
  }
}

/*import 'package:b_t_b/features/authentication/models/userModels/userModel.dart';
import 'package:b_t_b/features/news/screens/coachScreens/playerDetails.dart';
import 'package:b_t_b/features/news/screens/coachScreens/refereeDetails.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/widgets/coachWidgets/coachAppBar.dart';
import '../../../../common/widgets/coachWidgets/coachCard.dart';
import '../../../../common/widgets/coachWidgets/footballerCard.dart';
import '../../../../common/widgets/coachWidgets/playerCard.dart';
import '../../../../common/widgets/coachWidgets/refereeCard.dart';
import '../../../../common/widgets/coachWidgets/reusableCoachWidgets.dart';
import '../../../../common/widgets/coachWidgets/searchBar.dart';
import '../../controllers/coachController.dart';
import '../../controllers/playerController.dart';
import '../../controllers/refereeController.dart';
import '../../controllers/userListController.dart';
import '../../models/coachModel.dart';
import 'coachDetails.dart';

class FootballerListView extends StatefulWidget {
  @override
  _FootballerListViewState createState() => _FootballerListViewState();
}

class _FootballerListViewState extends State<FootballerListView> {
  final _coachController = Get.put(CoachController());
  final _refereeController = Get.put(RefereeController());
  final _playerController = Get.put(PlayerController());
  final _userListController = Get.put(UserListController()); // Add this
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  String _activeCategory = 'Coaches';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
    _loadInitialData();
  }

  void _loadInitialData() {
    _coachController.refreshCoaches();
    _refereeController.refreshReferees();
    _playerController.refreshPlayers();
    // UserListController automatically fetches users in onInit()
  }

  void _scrollListener() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _loadMoreData();
    }
  }

  void _loadMoreData() {
    switch (_activeCategory) {
      case 'Coaches':
        _coachController.loadMoreCoaches();
        break;
      case 'Referees':
        _refereeController.loadMoreReferees();
        break;
      case 'Players':
        _playerController.loadMorePlayers();
        break;
      case 'Users':
        _userListController.loadMoreUsers();
        break;
    }
  }

  void _selectCategory(String category) {
    setState(() {
      _activeCategory = category;
    });
    _searchController.clear();
    _clearAllSearches();
  }

  void _clearAllSearches() {
    _coachController.clearSearch();
    _refereeController.clearSearch();
    _playerController.clearSearch();
    _userListController.clearSearch();
  }

  void _handleSearch(String query) {
    switch (_activeCategory) {
      case 'Coaches':
        _coachController.searchCoaches(query);
        break;
      case 'Referees':
        _refereeController.searchReferees(query);
        break;
      case 'Players':
        _playerController.searchPlayers(query);
        break;
      case 'Users':
        _userListController.searchUsers(query);
        break;
    }
  }

  Future<void> _refreshData() async {
    switch (_activeCategory) {
      case 'Coaches':
        await _coachController.refreshCoaches();
        break;
      case 'Referees':
        await _refereeController.refreshReferees();
        break;
      case 'Players':
        await _playerController.refreshPlayers();
        break;
      case 'Users':
        await _userListController.refreshUsers();
        break;
    }
  }

  // Replace hardcoded list with real data from controller
  List<UserModel> get _appUsers {
    return _userListController.filteredUsers;
  }

  int _getItemCount() {
    switch (_activeCategory) {
      case 'Coaches':
        return _coachController.filteredCoaches.length;
      case 'Referees':
        return _refereeController.filteredReferees.length;
      case 'Players':
        return _playerController.filteredPlayers.length;
      case 'Users':
        return _appUsers.length;
      default:
        return 0;
    }
  }

  bool _getHasMore() {
    switch (_activeCategory) {
      case 'Coaches':
        return _coachController.hasMore;
      case 'Referees':
        return _refereeController.hasMore;
      case 'Players':
        return _playerController.hasMore;
      case 'Users':
        return _userListController.hasMore.value;
      default:
        return false;
    }
  }

  bool _getIsLoading() {
    switch (_activeCategory) {
      case 'Coaches':
        return _coachController.isLoading;
      case 'Referees':
        return _refereeController.isLoading;
      case 'Players':
        return _playerController.isLoading;
      case 'Users':
        return _userListController.isLoading.value;
      default:
        return false;
    }
  }

  String _getSearchQuery() {
    switch (_activeCategory) {
      case 'Coaches':
        return _coachController.searchQuery;
      case 'Referees':
        return _refereeController.searchQuery;
      case 'Players':
        return _playerController.searchQuery;
      case 'Users':
        return _userListController.searchQuery.value;
      default:
        return '';
    }
  }

  String _getErrorMessage() {
    switch (_activeCategory) {
      case 'Coaches':
        return _coachController.errorMessage;
      case 'Referees':
        return _refereeController.errorMessage;
      case 'Players':
        return _playerController.errorMessage;
      case 'Users':
        return _userListController.errorMessage.value;
      default:
        return '';
    }
  }

  Widget _buildGridItem(int index) {
    switch (_activeCategory) {
      case 'Coaches':
        final coach = _coachController.filteredCoaches[index];
        return CoachCard(
          coach: coach,
          onTap: () => Get.to(() => CoachDetailView(coach: coach)),
        );
      case 'Referees':
        final referee = _refereeController.filteredReferees[index];
        return RefereeCard(
          referee: referee,
          onTap: () => Get.to(() => RefereeDetailView(referee: referee)),
        );
      case 'Players':
        final player = _playerController.filteredPlayers[index];
        return PlayerCard(
          player: player,
          onTap: () => Get.to(() => PlayerDetailView(player: player)),
        );
      case 'Users':
        final user = _appUsers[index];
        return FootballerCard(
          footballer: user,
          onTap: () => _onUserCardTap(user),
        );
      default:
        return Container();
    }
  }

  void _onUserCardTap(UserModel user) {
    Get.to(() => CoachDetailView(
      coach: Coach(
        id: int.tryParse(user.uid.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0,
        displayName: '${user.firstName} ${user.lastName}',
        // fullName: '${user.firstName} ${user.lastName}',
        commonName: '${user.firstName} ${user.lastName}',
        imagePath: user.profilePic ?? '',
        dateOfBirth: '',
        countryId: 0,
        gender: user.gender,
        height: user.height != null ? int.tryParse(user.height!.replaceAll(RegExp(r'[^0-9]'), '')) : null,
        weight: user.weight != null ? int.tryParse(user.weight!.replacnull(RegExp(r'[null]'), '')) : null, playerId: 2, sportId: 1, nationalityId: 1, firstName: user.firstName, lastName: user.lastName, name: user.firstName,
      ),
    ));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: const FootballerAppBar(title: 'Football Community'),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: EdgeInsets.all(16),
            child: CoachSearchBar(
              onSearch: _handleSearch,
            ),
          ),

          // Error Message
          Obx(() => _getErrorMessage().isNotEmpty
              ? _buildErrorWidget(_getErrorMessage())
              : SizedBox.shrink()),

          // Statistics Widget with Users option
          StatisticsWidget(
            icon1: Icons.sports,
            icon2: Icons.sports_soccer,
            icon3: Icons.people,
            icon4: Icons.person,
            title1: 'Coaches',
            onTap1: () {
              _selectCategory('Coaches');
              _coachController.refreshCoaches();
            },
            title2: 'Referees',
            onTap2: () {
              _selectCategory('Referees');
              _refereeController.refreshReferees();
            },
            title3: 'Players',
            onTap3: () {
              _selectCategory('Players');
              _playerController.refreshPlayers();
            },
            title4: 'Users',
            onTap4: () {
              _selectCategory('Users');
            },
          ),

          // Dynamic List
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final isLoading = _getIsLoading();
    final isEmpty = _getItemCount() == 0;
    final hasMore = _getHasMore();
    final searchQuery = _getSearchQuery();

    if (isLoading && isEmpty) {
      return _buildLoadingIndicator();
    }

    if (isEmpty) {
      return _buildEmptyState(searchQuery);
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: GridView.builder(
        controller: _scrollController,
        padding: EdgeInsets.all(16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _getCrossAxisCount(context),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.75,
        ),
        itemCount: _getItemCount() + (hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _getItemCount()) {
            return _buildLoadMoreIndicator();
          }
          return _buildGridItem(index);
        },
      ),
    );
  }

  Widget _buildErrorWidget(String errorMessage) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.red[200]!),
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                errorMessage,
                style: TextStyle(color: Colors.red[700]),
              ),
            ),
            IconButton(
              icon: Icon(Icons.close, size: 18),
              onPressed: () {
                switch (_activeCategory) {
                  case 'Coaches': _coachController.clearError(); break;
                  case 'Referees': _refereeController.clearError(); break;
                  case 'Players': _playerController.clearError(); break;
                  case 'Users': _userListController.clearError(); break;
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[800]!),
          ),
          SizedBox(height: 16),
          Text(
            'Loading ${_activeCategory.toLowerCase()}...',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String searchQuery) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 80,
            color: Colors.grey[400],
          ),
          SizedBox(height: 16),
          Text(
            searchQuery.isNotEmpty
                ? 'No ${_activeCategory.toLowerCase()} found for "$searchQuery"'
                : 'No ${_activeCategory.toLowerCase()} available',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          if (searchQuery.isNotEmpty)
            TextButton(
              onPressed: () {
                _searchController.clear();
                _clearAllSearches();
              },
              child: Text('Clear Search'),
            ),
        ],
      ),
    );
  }

  Widget _buildLoadMoreIndicator() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[800]!),
        ),
      ),
    );
  }

  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 4;
    if (width > 800) return 3;
    if (width > 600) return 2;
    return 2;
  }
}*/

