import 'package:geolocator/geolocator.dart';

class LocationService {
  // طلب صلاحية الموقع
  Future<bool> requestPermission() async {
  // 1) تحقق من الإذن الحالي
  LocationPermission permission = await Geolocator.checkPermission();

  // 2) لو الاذن مرفوض → اطلبه
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }

  // 3) لو مرفوض نهائيًا → Android يرفض يطلع الإذن
  if (permission == LocationPermission.deniedForever) {
    throw Exception("الصلاحية مرفوضة نهائياً");
  }

  // 4) تجنب حالة gps مغلق
  final isLocationEnabled = await Geolocator.isLocationServiceEnabled();
  if (!isLocationEnabled) {
    throw Exception("الـ GPS مقفل، يرجى تفعيله");
  }
  
  // 5) الحالات المقبولة
  return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
}

  // جلب إحداثيات الموقع الحالي
    Future<Position> getCurrentLocation() async {
    bool allowed = await requestPermission();
    if (!allowed) throw Exception("صلاحية الموقع مرفوضة");

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }
}
