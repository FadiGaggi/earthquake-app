import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../models/earthquake_model.dart';
import '../utils/helper_functions.dart';

/// Holds the app state: query parameters, loaded data, sorting and filtering.
class AppDataProvider with ChangeNotifier {
  AppDataProvider({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  final Uri _baseUrl = Uri.parse(
    'https://earthquake.usgs.gov/fdsnws/event/1/query',
  );
  final Map<String, String> _queryParams = {};
  final double _locationRadiusKm = 300.0;
  final double _maxRadiusThreshold = 20001.6; // limit of the USGS API

  double _maxRadiusKm = 20001.6;
  double _latitude = 0.0;
  double _longitude = 0.0;
  String _startTime = '';
  String _endTime = '';
  String _orderBy = 'time';
  String? _currentCity;
  bool _shouldUseLocation = false;
  bool _isLoading = false;
  String? _errorMessage;
  EarthquakeModel? _earthquakeModel;

  // Number of the newest request, so that a slow old answer is ignored.
  int _requestId = 0;

  double get maxRadiusKm => _maxRadiusKm;
  double get latitude => _latitude;
  double get longitude => _longitude;
  String get startTime => _startTime;
  String get endTime => _endTime;
  String get orderBy => _orderBy;
  String? get currentCity => _currentCity;
  double get maxRadiusThreshold => _maxRadiusThreshold;
  bool get shouldUseLocation => _shouldUseLocation;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  EarthquakeModel? get earthquakeModel => _earthquakeModel;
  bool get hasDataLoaded => _earthquakeModel != null;
  Map<String, String> get queryParams => Map.unmodifiable(_queryParams);

  /// Sets the default period (yesterday and today) and loads the data.
  Future<void> init() {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    _startTime = getFormattedDateTime(yesterday.millisecondsSinceEpoch);
    _endTime = getFormattedDateTime(now.millisecondsSinceEpoch);
    _maxRadiusKm = _maxRadiusThreshold;
    return getEarthquakeData();
  }

  void _setQueryParams() {
    _queryParams
      ..clear()
      ..['format'] = 'geojson'
      ..['starttime'] = _startTime
      // A date without a time means 00:00, which would leave out the end day.
      ..['endtime'] = '${_endTime}T23:59:59'
      ..['minmagnitude'] = '4'
      ..['orderby'] = _orderBy
      ..['limit'] = '500';
    if (_shouldUseLocation) {
      _queryParams
        ..['latitude'] = '$_latitude'
        ..['longitude'] = '$_longitude'
        ..['maxradiuskm'] = '$_maxRadiusKm';
    }
  }

  Future<void> getEarthquakeData() async {
    _setQueryParams();
    final requestId = ++_requestId;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    EarthquakeModel? result;
    String? error;
    try {
      final uri = Uri.https(_baseUrl.authority, _baseUrl.path, _queryParams);
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 30));
      if (response.statusCode == 200) {
        result = EarthquakeModel.fromJson(
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
        );
      } else {
        error = 'Server error: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint(e.toString());
      error = 'Could not load data. Check your internet connection.';
    }

    if (requestId != _requestId) return;
    // On an error the old list is removed: it no longer matches the settings.
    _earthquakeModel = result;
    _errorMessage = error;
    _isLoading = false;
    notifyListeners();
  }

  /// Sorting: time, time-asc, magnitude or magnitude-asc.
  void setOrder(String value) {
    _orderBy = value;
    getEarthquakeData();
  }

  void setStartTime(String date) {
    _startTime = date;
    getEarthquakeData();
  }

  void setEndTime(String date) {
    _endTime = date;
    getEarthquakeData();
  }

  /// Turns the 300 km location filter on or off.
  /// Returns an error message, or null when it worked.
  Future<String?> setUseLocation(bool value) async {
    if (value) {
      try {
        if (!await Geolocator.isLocationServiceEnabled()) {
          return 'Location services are turned off';
        }
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          return 'Location permission was denied';
        }
        // Android uses the device's own GPS: the Google location service fails
        // when the user declines its "Location Accuracy" prompt.
        const limit = Duration(seconds: 20);
        final position = await Geolocator.getCurrentPosition(
          locationSettings: defaultTargetPlatform == TargetPlatform.android
              ? AndroidSettings(forceLocationManager: true, timeLimit: limit)
              : const LocationSettings(timeLimit: limit),
        );
        _latitude = position.latitude;
        _longitude = position.longitude;
        _maxRadiusKm = _locationRadiusKm;
      } catch (e) {
        debugPrint(e.toString());
        return 'Could not get your location';
      }
      _currentCity = await _findCity(_latitude, _longitude);
    } else {
      _currentCity = null;
      _maxRadiusKm = _maxRadiusThreshold;
    }
    _shouldUseLocation = value;
    getEarthquakeData();
    return null;
  }

  // The city name is only shown to the user, so a failure is not an error.
  Future<String?> _findCity(double latitude, double longitude) async {
    try {
      final places = await Geocoding().placemarkFromCoordinates(
        latitude,
        longitude,
      );
      return places.isEmpty ? null : places.first.locality;
    } catch (e) {
      debugPrint(e.toString());
      return null;
    }
  }

  /// Colour of the USGS alert level.
  Color getAlertColor(String alertLevel) => switch (alertLevel) {
    'green' => Colors.green,
    'yellow' => Colors.yellow,
    'orange' => Colors.orange,
    _ => Colors.red,
  };

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }
}
