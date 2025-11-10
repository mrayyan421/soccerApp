class Interest {
  String name;
  bool isSelected;

  Interest({required this.name, this.isSelected = false});
}

class UserProfileData {
  String? goals;
  String? aspirations;
  String? userImage;
  String? userPoster;
  List<Interest> interests;

  UserProfileData({
    this.goals,
    this.aspirations,
    this.userImage,
    this.userPoster,
    this.interests = const [],
  });
}
