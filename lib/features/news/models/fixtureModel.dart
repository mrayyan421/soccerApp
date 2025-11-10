import 'package:b_t_b/features/news/models/venueModel.dart';

class FixtureModel {
  final int id;
  final int sportId;
  final int leagueId;
  final int seasonId;
  final int stageId;
  final int? groupId;
  final int? aggregateId;
  final int roundId;
  final int stateId;
  final int? venueId;
  final String name;
  final String startingAt;
  final String resultInfo;
  final String leg;
  final String? details;
  final int length;
  final bool placeholder;
  final bool hasOdds;
  final bool hasPremiumOdds;
  final int startingAtTimestamp;

  FixtureModel({
    required this.id,
    required this.sportId,
    required this.leagueId,
    required this.seasonId,
    required this.stageId,
    this.groupId,
    this.aggregateId,
    required this.roundId,
    required this.stateId,
    this.venueId,
    required this.name,
    required this.startingAt,
    required this.resultInfo,
    required this.leg,
    this.details,
    required this.length,
    required this.placeholder,
    required this.hasOdds,
    required this.hasPremiumOdds,
    required this.startingAtTimestamp,
  });

  factory FixtureModel.fromJson(Map<String, dynamic> json) {
    return FixtureModel(
      id: json['id'],
      sportId: json['sport_id'],
      leagueId: json['league_id'],
      seasonId: json['season_id'],
      stageId: json['stage_id'],
      groupId: json['group_id'],
      aggregateId: json['aggregate_id'],
      roundId: json['round_id'],
      stateId: json['state_id'],
      venueId: json['venue_id'],
      name: json['name'] ?? 'Unknown Fixture',
      startingAt: json['starting_at'] ?? '',
      resultInfo: json['result_info'] ?? 'No result info',
      leg: json['leg'] ?? '1/1',
      details: json['details'],
      length: json['length'] ?? 90,
      placeholder: json['placeholder'] ?? false,
      hasOdds: json['has_odds'] ?? false,
      hasPremiumOdds: json['has_premium_odds'] ?? false,
      startingAtTimestamp: json['starting_at_timestamp'] ?? 0,
    );
  }

  // Get teams from fixture name (e.g., "Esbjerg vs OB")
  List<String> get teams {
    return name.split(' vs ');
  }

  // Get match status based on stateId
  String get matchStatus {
    switch (stateId) {
      case 1: return 'Not Started';
      case 2: return '1st Half';
      case 3: return 'Halftime';
      case 4: return '2nd Half';
      case 5: return 'Finished';
      case 6: return 'Postponed';
      case 7: return 'Cancelled';
      case 8: return 'Abandoned';
      case 9: return 'Interrupted';
      case 10: return 'Awarded';
      default: return 'Unknown';
    }
  }

  // Check if match is live
  bool get isLive {
    return stateId == 2 || stateId == 3 || stateId == 4;
  }

  // Check if match is finished
  bool get isFinished {
    return stateId == 5;
  }

  // Get formatted date
  String get formattedDate {
    final date = DateTime.parse(startingAt);
    return '${date.day}/${date.month}/${date.year}';
  }

  // Get formatted time
  String get formattedTime {
    final date = DateTime.parse(startingAt);
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class FixturesResponse {
  final List<FixtureModel> fixtures;
  final Pagination pagination;

  FixturesResponse({
    required this.fixtures,
    required this.pagination,
  });

  factory FixturesResponse.fromJson(Map<String, dynamic> json) {
    final fixtures = (json['data'] as List)
        .map((fixtureJson) => FixtureModel.fromJson(fixtureJson))
        .toList();

    final pagination = Pagination.fromJson(json['pagination']);

    return FixturesResponse(
      fixtures: fixtures,
      pagination: pagination,
    );
  }
}