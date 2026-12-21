import 'package:flutter/material.dart';

const Color _gold = Color(0xFFD8AE55);
const Color _ink = Color(0xFF0B1420);

class RideBookingSheet extends StatefulWidget {
  const RideBookingSheet({super.key});

  @override
  State<RideBookingSheet> createState() => _RideBookingSheetState();
}

class _RideBookingSheetState extends State<RideBookingSheet> {
  final _pickup = TextEditingController();
  final _destination = TextEditingController();
  int _selectedCar = 0;

  static const _cars = [
    _CarOption('اقتصادية', 'للمشاوير اليومية', Icons.directions_car, 'ابتداءً من 5,000 د.ع', 5000),
    _CarOption('مريحة', 'مساحة وراحة أكثر', Icons.airline_seat_recline_extra, 'ابتداءً من 8,000 د.ع', 8000),
    _CarOption('عائلية', 'للعائلة والأمتعة', Icons.airport_shuttle, 'ابتداءً من 12,000 د.ع', 12000),
  ];

  @override
  void dispose() {
    _pickup.dispose();
    _destination.dispose();
    super.dispose();
  }

  void _showDemoNotice() {
    if (_pickup.text.trim().isEmpty || _destination.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال مكان الانطلاق والوجهة أولاً.')),
      );
      return;
    }
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تم تجهيز تفاصيل الرحلة'),
        content: const Text(
          'هذه معاينة لواجهة طلب السيارة. إرسال الطلب إلى سائقين فعليين يحتاج إلى ربط خادم لوف وتطبيق السائقين.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('حسناً')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final surface = theme.colorScheme.surface;
    final foreground = theme.colorScheme.onSurface;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: foreground.withValues(alpha: .25),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _gold.withValues(alpha: .16),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(Icons.local_taxi, color: _gold, size: 27),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('احجز رحلتك مع لوف', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 3),
                      Text('اختر نقطة الانطلاق والوجهة ونوع السيارة', style: theme.textTheme.bodySmall?.copyWith(color: foreground.withValues(alpha: .65))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _locationField(
              controller: _pickup,
              label: 'مكان الانطلاق',
              hint: 'أين نلتقي بك؟',
              icon: Icons.my_location,
              color: const Color(0xFF43A786),
              surface: surface,
            ),
            Padding(
              padding: const EdgeInsets.only(left: 27),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(width: 1, height: 17, color: foreground.withValues(alpha: .25)),
              ),
            ),
            _locationField(
              controller: _destination,
              label: 'الوجهة',
              hint: 'إلى أين تريد الذهاب؟',
              icon: Icons.location_on,
              color: const Color(0xFFD36B61),
              surface: surface,
            ),
            const SizedBox(height: 24),
            Text('اختر فئة السيارة', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...List.generate(_cars.length, (index) {
              final car = _cars[index];
              final selected = _selectedCar == index;
              return Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() => _selectedCar = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: selected ? _gold.withValues(alpha: .10) : surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: selected ? _gold : foreground.withValues(alpha: .10), width: selected ? 1.5 : 1),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 44,
                          decoration: BoxDecoration(
                            color: selected ? _gold.withValues(alpha: .17) : foreground.withValues(alpha: .06),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(car.icon, color: selected ? _gold : foreground.withValues(alpha: .75), size: 25),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(car.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 3),
                              Text(car.description, style: theme.textTheme.bodySmall?.copyWith(color: foreground.withValues(alpha: .6))),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(car.startingPrice, style: const TextStyle(fontWeight: FontWeight.w700, color: _gold)),
                            const SizedBox(height: 4),
                            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? _gold : foreground.withValues(alpha: .4), size: 19),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: foreground.withValues(alpha: .045),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 18, color: foreground.withValues(alpha: .65)),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'الأسعار المعروضة تقديرية للتصميم فقط وليست تسعيرة فعلية. السعر النهائي يُحدد بعد ربط المسارات ونظام التسعير.',
                      style: theme.textTheme.bodySmall?.copyWith(color: foreground.withValues(alpha: .7), height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 54,
              child: FilledButton.icon(
                onPressed: _showDemoNotice,
                style: FilledButton.styleFrom(
                  backgroundColor: _gold,
                  foregroundColor: _ink,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('متابعة طلب الرحلة', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'واجهة تجريبية — لم يتم إرسال طلب إلى سائق',
                style: theme.textTheme.labelSmall?.copyWith(color: foreground.withValues(alpha: .48)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _locationField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required Color color,
    required Color surface,
  }) {
    final foreground = Theme.of(context).colorScheme.onSurface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 2),
          child: Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
        ),
        TextField(
          controller: controller,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: color),
            filled: true,
            fillColor: surface,
            contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: foreground.withValues(alpha: .10))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: foreground.withValues(alpha: .10))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: _gold, width: 1.5)),
          ),
        ),
      ],
    );
  }
}

class _CarOption {
  const _CarOption(this.name, this.description, this.icon, this.startingPrice, this.baseFare);
  final String name;
  final String description;
  final IconData icon;
  final String startingPrice;
  final int baseFare;
}
