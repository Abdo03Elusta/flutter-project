import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/city_provider.dart';
import '../providers/theme_provider.dart';
import 'location_screen.dart'; // سنستخدم هذه الشاشة لاختيار الموقع

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // مراقبة السمة والموقع الحالي
    final currentThemeMode = ref.watch(themeProvider); 
    final isDarkMode = currentThemeMode == ThemeMode.dark;
    final city = ref.watch(cityProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        // إظهار سهم الرجوع
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "الإعدادات",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            // ---------------- قسم مظهر التطبيق ----------------
            
            _buildSectionTitle(context, "مظهر التطبيق"),
            _buildSettingCard(
              context: context,
              icon: isDarkMode ? Icons.dark_mode : Icons.light_mode,
              title: "الوضع الداكن",
              trailing: Switch.adaptive(
                value: isDarkMode,
                onChanged: (_) {
                  ref.read(themeProvider.notifier).toggleTheme();
                },
                activeColor: Colors.blueAccent, // لون مفتاح التشغيل
              ),
            ),

            const SizedBox(height: 30),

            // ---------------- قسم تفضيلات الموقع ----------------
            
            _buildSectionTitle(context, "تفضيلات الموقع"),
            _buildSettingCard(
              context: context,
              icon: Icons.location_on,
              title: "الموقع المفضل",
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    city, // اسم المدينة الحالية
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right, color: Colors.grey, size: 24),
                ],
              ),
              onTap: () async {
                // الانتقال لصفحة تحديد الموقع لتغيير الموقع الافتراضي
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LocationScreen(),
                  ),
                );
                // تحديث المدينة في الـ provider إذا تم اختيار مدينة جديدة
                if (result != null) {
                  ref.read(cityProvider.notifier).setCity(result);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // =================================================================
  // ويدجت لتنسيق عنوان القسم (مثل: مظهر التطبيق)
  // =================================================================
  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15, right: 8, top: 5),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor, // لون مميز للعنوان
        ),
      ),
    );
  }

  // =================================================================
  // ويدجت لتنسيق بطاقة الإعدادات (Card Style List Item)
  // =================================================================
  Widget _buildSettingCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Widget trailing,
    Function()? onTap,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade100, // لون خلفية البطاقة
        borderRadius: BorderRadius.circular(15),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(icon, color: Colors.blueAccent, size: 26),
                    const SizedBox(width: 15),
                    Text(
                      title,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                trailing, // سواء كان مفتاح تبديل أو اسم المدينة
              ],
            ),
          ),
        ),
      ),
    );
  }
}