import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class WeatherController extends GetxController {
  var isLoading = false.obs;

  var city = "My Location".obs;
  var region = "".obs;

  var temp = "0".obs;
  var condition = "".obs;
  var feelsLike = "N/A".obs;

  var humidity = "N/A".obs;
  var wind = "0".obs;
  var pressure = "N/A".obs;

  var uv = "N/A".obs;

  var hourly = [].obs;
  var weekly = [].obs;

  var sunrise = "--".obs;
  var sunset = "--".obs;

  final TextEditingController searchController = TextEditingController();

  /// 🔍 SEARCH CITY
  Future<void> searchCity(String value) async {
    if (value.trim().isEmpty) return;

    try {
      isLoading.value = true;

      final geoUrl =
          "https://geocoding-api.open-meteo.com/v1/search?name=$value&count=1";

      final geoRes = await http.get(Uri.parse(geoUrl));
      final geoData = jsonDecode(geoRes.body);

      if (geoData['results'] == null) return;

      final lat = geoData['results'][0]['latitude'];
      final lon = geoData['results'][0]['longitude'];

      city.value = geoData['results'][0]['name'];
      region.value = geoData['results'][0]['country'];

      await fetchWeatherByLocation(lat, lon);
    } catch (e) {
      print(e);
    } finally {
      isLoading.value = false;
    }
  }

  /// 🌦 WEATHER API
  Future<void> fetchWeatherByLocation(double lat, double lon) async {
    try {
      isLoading.value = true;

      final url =
          "https://api.open-meteo.com/v1/forecast?"
          "latitude=$lat&longitude=$lon"
          "&current=temperature_2m,weathercode,windspeed_10m,apparent_temperature"
          "&hourly=temperature_2m,relative_humidity_2m,uv_index,pressure_msl"
          "&daily=temperature_2m_max,temperature_2m_min,sunrise,sunset,uv_index_max"
          "&timezone=auto";

      final response = await http.get(Uri.parse(url));
      final data = jsonDecode(response.body);

      final current = data['current'];

      /// CURRENT WEATHER
      temp.value = current['temperature_2m'].toString();
      wind.value = current['windspeed_10m'].toString();
      condition.value = _getWeatherText(current['weathercode']);

      /// 🔥 FIXED FEELS LIKE
      feelsLike.value =
          current['apparent_temperature'].toString();

      /// HOURLY
      final hourlyData = data['hourly'];

      hourly.value = List.generate(6, (i) {
        return {
          "time": hourlyData['time'][i].substring(11, 16),
          "temp": hourlyData['temperature_2m'][i].toString(),
        };
      });

      humidity.value =
          hourlyData['relative_humidity_2m'][0].toString();

      uv.value = hourlyData['uv_index'][0].toString();

      pressure.value =
          hourlyData['pressure_msl'][0].toString();

      /// DAILY
      final daily = data['daily'];

      weekly.value = List.generate(daily['time'].length, (i) {
        return {
          "day": daily['time'][i].toString().substring(5, 10),
          "hi": daily['temperature_2m_max'][i],
          "lo": daily['temperature_2m_min'][i],
        };
      });

      sunrise.value =
          daily['sunrise'][0].toString().substring(11, 16);

      sunset.value =
          daily['sunset'][0].toString().substring(11, 16);

    } catch (e) {
      print("ERROR: $e");
    } finally {
      isLoading.value = false;
    }
  }

  String _getWeatherText(int code) {
    if (code == 0) return "Clear";
    if (code <= 3) return "Cloudy";
    if (code <= 67) return "Rain";
    if (code <= 77) return "Snow";
    return "Unknown";
  }
}