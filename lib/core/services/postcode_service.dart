import 'dart:convert';
import 'package:http/http.dart' as http;

class PostcodeResult {
  final String postcode;
  final double latitude;
  final double longitude;
  final String? town;
  final String? district;

  PostcodeResult({
    required this.postcode,
    required this.latitude,
    required this.longitude,
    this.town,
    this.district,
  });

  factory PostcodeResult.fromJson(Map<String, dynamic> json) {
    return PostcodeResult(
      postcode: json['postcode'] ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      town: json['admin_district'],
      district: json['parliamentary_constituency'],
    );
  }
}

/// Service for UK postcode autocomplete and geocoding
/// Uses free Postcodes.io API - no API key required!
class PostcodeService {
  static const String _baseUrl = 'https://api.postcodes.io';

  /// Autocomplete UK postcodes
  /// Returns list of matching postcodes for user input
  Future<List<String>> autocomplete(String query) async {
    try {
      // Clean the query
      final cleanQuery = query.trim().replaceAll(RegExp(r'\s+'), '');

      // Don't query if too short
      if (cleanQuery.length < 2) {
        return [];
      }

      // Postcodes.io autocomplete endpoint
      final response = await http.get(
        Uri.parse('$_baseUrl/postcodes/$cleanQuery/autocomplete'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 200 && data['result'] != null) {
          return List<String>.from(data['result']);
        }
      }
      return [];
    } catch (e) {
      print('Postcode autocomplete error: $e');
      return [];
    }
  }

  /// Get full details for a specific postcode
  /// Returns coordinates and address info
  Future<PostcodeResult?> getPostcodeDetails(String postcode) async {
    try {
      final cleanPostcode = postcode.trim().replaceAll(' ', '');
      final response = await http.get(
        Uri.parse('$_baseUrl/postcodes/$cleanPostcode'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 200 && data['result'] != null) {
          return PostcodeResult.fromJson(data['result']);
        }
      }
      return null;
    } catch (e) {
      print('Postcode details error: $e');
      return null;
    }
  }

  /// Validate UK postcode format
  static bool isValidUKPostcode(String postcode) {
    final regex = RegExp(
      r'^[A-Z]{1,2}\d{1,2}[A-Z]?\s?\d[A-Z]{2}$',
      caseSensitive: false,
    );
    return regex.hasMatch(postcode.trim());
  }

  /// Format postcode with proper spacing
  /// e.g., "SW1A1AA" → "SW1A 1AA"
  static String formatPostcode(String postcode) {
    final clean = postcode.trim().toUpperCase().replaceAll(' ', '');
    if (clean.length >= 3) {
      return '${clean.substring(0, clean.length - 3)} ${clean.substring(clean.length - 3)}';
    }
    return postcode.toUpperCase();
  }
}
