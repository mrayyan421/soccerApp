import 'dart:convert';
import 'package:b_t_b/features/news/models/playerModel.dart';
import 'package:b_t_b/features/news/models/refereeModel.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import '../../features/news/models/coachModel.dart';
import '../../features/news/models/fixtureModel.dart';
import '../../features/news/models/locationModels/countryModel.dart';
import '../../features/news/models/venueModel.dart';
import '../http/networkManager.dart';

class SportMonksApiService extends GetxService {
  static SportMonksApiService get instance => Get.find();

  final _networkManager = NetworkManager.instance;
  final String _baseUrl =
      dotenv.env['SPORTMONKS_API'] ?? 'https://api.sportmonks.com/v3';
  // final String _apiKey = dotenv.env['SPORTMONKS_KEY'] ?? '';
  final String _token = dotenv.env['SPORTMONKS_KEY'] ?? '';

// Country mthd
  Future<CountriesResponse> getCountries({int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/football/countries?api_token=$_token&page=$page'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return CountriesResponse.fromJson(data);
      } else {
        throw Exception('Failed to load countries: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Country> getCountryById(int countryId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/football/countries/$countryId?api_token=$_token'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return Country.fromJson(data['data']);
      } else {
        throw Exception('Failed to load country: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  //venue mthd
  Future<VenuesResponse> getVenues({int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/football/venues?api_token=$_token'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return VenuesResponse.fromJson(data);
      } else {
        throw Exception('Failed to load venues: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  Future<VenuesResponse> searchVenues(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/football/venues?api_token=$_token&search=$query'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return VenuesResponse.fromJson(data);
      } else {
        throw Exception('Failed to search venues: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // for fixtures Fetch/load

  Future<FixturesResponse> getFixtures({int page = 1, String? date}) async {
    try {
      String url = '$_baseUrl/football/fixtures?api_token=$_token&page=$page';
      if (date != null) {
        url += '&date=$date';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return FixturesResponse.fromJson(data);
      } else {
        throw Exception('Failed to load fixtures: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<FixturesResponse> getLiveFixtures() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/football/livescores?api_token=$_token&include=events'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return FixturesResponse.fromJson(data);
      } else {
        throw Exception('Failed to load live fixtures: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<FixturesResponse> searchFixtures(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/football/fixtures?api_token=$_token&search=$query'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return FixturesResponse.fromJson(data);
      } else {
        throw Exception('Failed to search fixtures: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  // Coach-related methods
  Future<CoachesResponse> getCoaches({int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/football/coaches?api_token=$_token&page=$page'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return CoachesResponse.fromJson(data);
      } else {
        throw Exception('Failed to load coaches: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<CoachesResponse> searchCoaches(String query, {int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/football/coaches?api_token=$_token&search=$query&page=$page'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return CoachesResponse.fromJson(data);
      } else {
        throw Exception('Failed to search coaches: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<CoachesResponse> getCoachesByCountry(int countryId, {int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/football/coaches?api_token=$_token&filters=country_id:$countryId&page=$page'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return CoachesResponse.fromJson(data);
      } else {
        throw Exception('Failed to load coaches by country: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  ///REFEREE MTHD
// Add to your SportMonksApiService class
// In your SportMonksApiService class
  Future<RefereesResponse> getReferees({int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/football/referees?api_token=$_token&page=$page'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return RefereesResponse.fromJson(data);
      } else {
        throw Exception('Failed to load referees: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Referee> searchReferees(String query, {int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/football/referees?api_token=$_token&search=$query&page=$page'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return Referee.fromJson(data);
      } else {
        throw Exception('Failed to search referees: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  ///player mthd
  /// PLAYER METHODS
  Future<PlayersResponse> getPlayers({int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/football/players?api_token=$_token&page=$page'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return PlayersResponse.fromJson(data);
      } else {
        throw Exception('Failed to load players: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<PlayersResponse> searchPlayers(String query, {int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/football/players?api_token=$_token&search=$query&page=$page'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return PlayersResponse.fromJson(data);
      } else {
        throw Exception('Failed to search players: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  ///methods for chat mngment
  /// Fetch single coach by ID
  Future<Player> fetchCoachesById(int playerId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/football/coaches/$playerId?api_token=$_token'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data.containsKey('data')) {
          return Player.fromJson(data['data']);
        } else {
          throw Exception('Coach data not found in response');
        }
      } else {
        throw Exception('Failed to fetch coach: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  /// Fetch single player by ID
  Future<Player> fetchRefereeById(int playerId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/football/referee/$playerId?api_token=$_token'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        // The SportsMonk API usually returns player data inside a 'data' field
        if (data.containsKey('data')) {
          return Player.fromJson(data['data']);
        } else {
          throw Exception('Player data not found in response');
        }
      } else {
        throw Exception('Failed to fetch player: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  /// Fetch single player by ID
  Future<Player> fetchPlayerById(int playerId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/football/players/$playerId?api_token=$_token'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        // The SportsMonk API usually returns player data inside a 'data' field
        if (data.containsKey('data')) {
          return Player.fromJson(data['data']);
        } else {
          throw Exception('Player data not found in response');
        }
      } else {
        throw Exception('Failed to fetch player: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }



}
