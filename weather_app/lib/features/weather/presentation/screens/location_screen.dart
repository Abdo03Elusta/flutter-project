import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import '../../data/services/location_service.dart';
import '../providers/city_provider.dart';
import '../widgets/primary_action_button.dart';

// Loading state provider
final locationLoadingProvider = StateProvider<bool>((ref) => false);

class LocationScreen extends ConsumerWidget {
  const LocationScreen({super.key});

  // Handle current location logic
  Future<void> _handleCurrentLocation(BuildContext context, WidgetRef ref) async {
    ref.read(locationLoadingProvider.notifier).state = true; // start loading

    try {
      final locationService = LocationService();
      final pos = await locationService.getCurrentLocation();

      final placemarks = await placemarkFromCoordinates(
        pos.latitude,
        pos.longitude,
      );

      final place = placemarks.first;
      final newCity = place.locality ?? place.administrativeArea ?? "Unknown";

      if (context.mounted) {
        await ref.read(cityProvider.notifier).setCity(newCity);
        Navigator.of(context).pop(newCity); // return selected city
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to detect location.')),
        );
      }
    } finally {
      ref.read(locationLoadingProvider.notifier).state = false; // stop loading
    }
  }

  // Handle manual city input logic
  Future<void> _handleManualSearch(
      BuildContext context, WidgetRef ref, TextEditingController controller) async {
    final city = controller.text.trim();

    if (city.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please enter a city name.")),
        );
      }
      return;
    }

    ref.read(locationLoadingProvider.notifier).state = true;

    try {
      await Future.delayed(const Duration(milliseconds: 700)); // small feedback delay

      if (context.mounted) {
        await ref.read(cityProvider.notifier).setCity(city);
        Navigator.of(context).pop(city); // return manual city
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      ref.read(locationLoadingProvider.notifier).state = false;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(locationLoadingProvider); // UI listen for loading state
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final cityController = TextEditingController();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          "اختيار الموقع",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.close, size: 28),
            onPressed: isLoading ? null : () => Navigator.pop(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 50.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              // Primary button for using GPS
              PrimaryActionButton(
                isLoading: isLoading,
                text: "استخدم موقعي الحالي",
                icon: Icons.my_location,
                onPressed: () => _handleCurrentLocation(context, ref),
              ),

              const SizedBox(height: 50),

              const Text(
                "أو أدخل المدينة يدوياً:",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 20),

              // City input field
              TextField(
                controller: cityController,
                textAlign: TextAlign.right,
                enabled: !isLoading,
                decoration: InputDecoration(
                  hintText: "اكتب اسم المدينة",
                  hintStyle: TextStyle(color: Colors.grey.shade500),
                  suffixIcon: const Icon(Icons.apartment, color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade100,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                ),
                style: const TextStyle(fontSize: 18),
              ),

              const SizedBox(height: 100),

              // Confirm button
              PrimaryActionButton(
                isLoading: isLoading,
                text: "تأكيد البحث",
                onPressed: () =>
                    _handleManualSearch(context, ref, cityController),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
