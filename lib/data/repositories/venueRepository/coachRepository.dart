import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../features/news/models/coachModel.dart';

class CoachRepository {
  final String _baseUrl;
  final String _token;

  CoachRepository({required String baseUrl, required String token})
      : _baseUrl = baseUrl,
        _token = token;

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

  Future<Coach?> getCoachById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/football/coaches/$id?api_token=$_token'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return Coach.fromJson(data['data']);
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load coach: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}