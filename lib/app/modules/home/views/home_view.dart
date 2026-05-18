import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../controllers/home_controller.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final WeatherController controller = Get.put(WeatherController());

  @override
  void initState() {
    super.initState();

    Future.delayed(Duration.zero, () async {
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      controller.fetchWeatherByLocation(
        position.latitude,
        position.longitude,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 41, 143, 187),
              Color.fromARGB(255, 10, 81, 105),
              Color(0xFF2C5364),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [

                  /// SEARCH + GPS
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 42,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color.fromARGB(255, 39, 130, 168),
                                Color.fromARGB(255, 22, 142, 182),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: TextField(
                            controller: controller.searchController,
                            style: const TextStyle(color: Colors.white),
                            onSubmitted: controller.searchCity,
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: "Search city",
                              hintStyle: TextStyle(color: Colors.white70),
                              contentPadding:
                                  EdgeInsets.symmetric(horizontal: 12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      InkWell(
                        onTap: () async {
                          LocationPermission permission =
                              await Geolocator.checkPermission();

                          if (permission == LocationPermission.denied) {
                            permission = await Geolocator.requestPermission();
                          }

                          if (permission ==
                                  LocationPermission.denied ||
                              permission ==
                                  LocationPermission.deniedForever) {
                            return;
                          }

                          Position position =
                              await Geolocator.getCurrentPosition(
                            desiredAccuracy: LocationAccuracy.high,
                          );

                          controller.fetchWeatherByLocation(
                            position.latitude,
                            position.longitude,
                          );
                        },
                        child: Container(
                          width: 55,
                          height: 42,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color.fromARGB(255, 41, 143, 187),
                                Color.fromARGB(255, 10, 81, 105),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 6,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.my_location,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      )
                    ],
                  ),

                  const SizedBox(height: 16),

                  /// MAIN CARD
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: const LinearGradient(
                        colors: [
                          Color.fromARGB(255, 39, 130, 168),
                          Color.fromARGB(255, 22, 142, 182),
                          Color(0xFF2C5364),
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(controller.city.value,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.bold)),
                        Text(controller.region.value,
                            style: const TextStyle(color: Colors.white70)),
                        const SizedBox(height: 15),

                        Text("${controller.temp.value}°C",
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 58,
                                fontWeight: FontWeight.w300)),

                        Text(controller.condition.value,
                            style: const TextStyle(color: Colors.white70)),

                        Text(
                          "Feels Like ${controller.feelsLike.value}°C",
                          style: const TextStyle(color: Colors.white70),
                        ),

                        const SizedBox(height: 15),
                        const Divider(color: Colors.white10),
                        const SizedBox(height: 10),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            stat("${controller.humidity.value}%", "Humidity"),
                            stat("${controller.wind.value} km/h", "Wind"),
                            stat("${controller.uv.value}", "UV"),
                            stat("${controller.pressure.value}", "Pressure"),
                          ],
                        )
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  title("HOURLY FORECAST"),

                  const SizedBox(height: 10),

                  /// HOURLY (UPDATED SAME COLOR)
                  SizedBox(
                    height: 90,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: controller.hourly.length,
                      itemBuilder: (_, i) {
                        final item = controller.hourly[i] as Map;

                        return Container(
                          width: 60,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color.fromARGB(255, 39, 130, 168),
                                Color.fromARGB(255, 22, 142, 182),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Text("${item['time']}",
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 10)),
                              const Icon(Icons.wb_sunny,
                                  color: Colors.white, size: 18),
                              Text("${item['temp']}°",
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  title("7 DAY FORECAST"),

                  const SizedBox(height: 10),

                  ...controller.weekly.map((item) {
                    final map = item as Map;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 55,
                            child: Text("${map['day']}",
                                style: const TextStyle(color: Colors.white70)),
                          ),
                          const Icon(Icons.wb_sunny,
                              color: Colors.orange, size: 16),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.white10,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: FractionallySizedBox(
                                widthFactor: 0.65,
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color.fromARGB(255, 53, 200, 245),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text("${map['lo']}° ${map['hi']}°",
                              style: const TextStyle(color: Colors.white)),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 16),

                  title("DETAILS"),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(child: box("Sunrise", controller.sunrise.value)),
                      const SizedBox(width: 10),
                      Expanded(child: box("Sunset", controller.sunset.value)),
                    ],
                  )
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget stat(String v, String t) {
    return Column(
      children: [
        Text(v,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        Text(t,
            style: const TextStyle(color: Colors.white70, fontSize: 10)),
      ],
    );
  }

  Widget title(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white70,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget box(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color.fromARGB(255, 39, 130, 168),
            Color.fromARGB(255, 22, 142, 182),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(title,
              style: const TextStyle(color: Colors.white70, fontSize: 11)),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}