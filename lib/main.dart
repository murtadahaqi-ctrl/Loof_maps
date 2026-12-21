import 'package:flutter/material.dart';
import 'package:maplibre/maplibre.dart';
import 'ride_booking_sheet.dart';

void main() => runApp(const LoofApp());

const Color loofGold = Color(0xFFD8AE55);

class LoofApp extends StatefulWidget {
  const LoofApp({super.key});

  @override
  State<LoofApp> createState() => _LoofAppState();
}

class _LoofAppState extends State<LoofApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  ThemeData _theme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: loofGold,
      brightness: brightness,
      surface: isDark ? const Color(0xFF14202B) : Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      scaffoldBackgroundColor: isDark ? const Color(0xFF0B1420) : const Color(0xFFF3F5F7),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? const Color(0xFF101C29) : Colors.white,
        foregroundColor: isDark ? Colors.white : const Color(0xFF17212B),
      ),
      fontFamily: 'Arial',
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? const Color(0xFF101C29) : Colors.white,
        indicatorColor: loofGold.withValues(alpha: isDark ? .22 : .18),
        labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 11)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'لوف | Loof',
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: _themeMode,
      home: MapHomePage(isDark: _themeMode == ThemeMode.dark, onToggleTheme: _toggleTheme),
    );
  }
}

class MapHomePage extends StatefulWidget {
  const MapHomePage({super.key, required this.isDark, required this.onToggleTheme});
  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<MapHomePage> createState() => _MapHomePageState();
}

class _MapHomePageState extends State<MapHomePage> {
  int _tab = 0;
  bool _traffic = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surface = theme.colorScheme.surface;
    final foreground = theme.colorScheme.onSurface;

    return Scaffold(
      body: Stack(
        children: [
          MapLibreMap(
            options: MapOptions(
              style: MapStyle.url('https://demotiles.maplibre.org/style.json'),
              initCamera: CameraUpdate.position(
                center: Geographic(lon: 44.3661, lat: 33.3152),
                zoom: 11,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Material(
                          elevation: 5,
                          color: surface,
                          borderRadius: BorderRadius.circular(18),
                          child: TextField(
                            style: TextStyle(color: foreground),
                            decoration: InputDecoration(
                              hintText: 'ابحث عن مكان أو عنوان',
                              hintStyle: TextStyle(color: foreground.withValues(alpha: .65)),
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: IconButton(
                                tooltip: 'البحث الصوتي - قريباً',
                                onPressed: () => _notice('البحث الصوتي سيضاف في مرحلة لاحقة.'),
                                icon: const Icon(Icons.mic_none),
                              ),
                              filled: true,
                              fillColor: surface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(vertical: 15),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        elevation: 5,
                        color: surface,
                        borderRadius: BorderRadius.circular(15),
                        child: IconButton(
                          tooltip: isDark ? 'التبديل إلى الوضع الفاتح' : 'التبديل إلى الوضع الداكن',
                          onPressed: widget.onToggleTheme,
                          icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
                          color: loofGold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    children: [
                      _quickChip(Icons.local_gas_station, 'وقود', surface, foreground),
                      _quickChip(Icons.local_hospital, 'مستشفيات', surface, foreground),
                      _quickChip(Icons.restaurant, 'مطاعم', surface, foreground),
                      _quickChip(Icons.hotel, 'فنادق', surface, foreground),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          selected: _traffic,
                          avatar: const Icon(Icons.traffic, size: 18),
                          label: const Text('الازدحام'),
                          onSelected: (value) => setState(() => _traffic = value),
                          backgroundColor: surface,
                          selectedColor: loofGold.withValues(alpha: .25),
                          labelStyle: TextStyle(color: foreground),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16, bottom: 14),
                    child: FloatingActionButton.small(
                      heroTag: 'my_location',
                      backgroundColor: surface,
                      foregroundColor: foreground,
                      onPressed: () => _notice('سيتم ربط زر موقعي بخدمة GPS في المرحلة التالية.'),
                      child: const Icon(Icons.my_location),
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                    boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 16)],
                  ),
                  padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
                  child: SafeArea(
                    top: false,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _navItem(Icons.map_outlined, 'الخريطة', 0),
                        _navItem(Icons.directions_car_outlined, 'انطلق', 1),
                        _navItem(Icons.bookmark_border, 'المحفوظات', 2),
                        _navItem(Icons.person_outline, 'حسابي', 3),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 12,
            bottom: 105,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: surface.withValues(alpha: .92),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(
                  'Map data © OpenStreetMap contributors',
                  style: TextStyle(fontSize: 9, color: foreground),
                ),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 68,
            right: 18,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: surface.withValues(alpha: .92),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: Text('لوف 🚖', style: TextStyle(color: foreground, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _notice(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _quickChip(IconData icon, String label, Color surface, Color foreground) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ActionChip(
          avatar: Icon(icon, size: 18, color: foreground),
          label: Text(label, style: TextStyle(color: foreground)),
          backgroundColor: surface,
          onPressed: () => _notice('سيتم تفعيل البحث عن $label لاحقاً.'),
        ),
      );

  Widget _navItem(IconData icon, String label, int index) {
    final selected = _tab == index;
    final foreground = Theme.of(context).colorScheme.onSurface;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        setState(() => _tab = index);
        if (index == 1) {
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            builder: (context) => const RideBookingSheet(),
          );
        } else if (index == 2) {
          _notice('ستتوفر قائمة الأماكن المحفوظة بعد تفعيل الحساب والتخزين السحابي.');
        } else if (index == 3) {
          _notice('سيتم تفعيل الملف الشخصي وتسجيل الدخول في المرحلة التالية.');
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: selected ? const Color(0xFFB88A32) : foreground.withValues(alpha: .65)),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: selected ? const Color(0xFF8A641D) : foreground.withValues(alpha: .7)),
            ),
          ],
        ),
      ),
    );
  }
}
