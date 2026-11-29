import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app.dart';
import '../../core/theme/app_theme.dart';
import 'profile_providers.dart';
import 'profile_repository.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _name = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _goalWeight = TextEditingController();
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _height.dispose();
    _weight.dispose();
    _goalWeight.dispose();
    super.dispose();
  }

  double? _number(String value) {
    var normalized = value.trim()
        .replaceAll('٫', '.')
        .replaceAll('٬', '')
        .replaceAll(',', '.');
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    for (var i = 0; i < 10; i++) {
      normalized = normalized
          .replaceAll(persian[i], '$i')
          .replaceAll(arabic[i], '$i');
    }
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  Future<void> _save() async {
    final height = _number(_height.text);
    final weight = _number(_weight.text);
    final goal = _number(_goalWeight.text);

    if (height != null && (height < 80 || height > 230)) {
      _message('قد باید بین ۸۰ تا ۲۳۰ سانتی‌متر باشد.');
      return;
    }
    if (weight != null && (weight < 20 || weight > 350)) {
      _message('وزن باید بین ۲۰ تا ۳۵۰ کیلوگرم باشد.');
      return;
    }
    if (goal != null && (goal < 20 || goal > 350)) {
      _message('وزن هدف باید بین ۲۰ تا ۳۵۰ کیلوگرم باشد.');
      return;
    }

    setState(() => _saving = true);
    try {
      final current = await ProfileRepository.load();
      await ProfileRepository.save(current.copyWith(
        displayName: _name.text.trim(),
        heightCm: height,
        weightKg: weight,
        goalWeightKg: goal,
      ));
      ref.invalidate(profileProvider);
      if (mounted) _message('اطلاعات پروفایل ذخیره شد.');
    } catch (_) {
      if (mounted) _message('ذخیره اطلاعات انجام نشد. دوباره تلاش کن.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final isFa = locale.languageCode == 'fa';
    final profile = ref.watch(profileProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? Colors.white60 : AppTheme.muted;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
      children: [
        Text(isFa ? 'پروفایل و تنظیمات' : 'Profile & Settings',
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(isFa ? 'اطلاعات پایه برای شخصی‌سازی تجربه VITALYX' : 'Your details personalize the VITALYX experience',
          style: TextStyle(color: muted)),
        const SizedBox(height: 18),
        profile.when(
          loading: () => const Center(child: Padding(
            padding: EdgeInsets.all(24), child: CircularProgressIndicator(),
          )),
          error: (error, stack) => const Text('بارگذاری اطلاعات پروفایل ناموفق بود.'),
          data: (value) {
            if (!_initialized) {
              _name.text = value.displayName;
              _height.text = value.heightCm?.toString() ?? '';
              _weight.text = value.weightKg?.toString() ?? '';
              _goalWeight.text = value.goalWeightKg?.toString() ?? '';
              _initialized = true;
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('اطلاعات بدن', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                        const SizedBox(height: 5),
                        Text('این اطلاعات روی ظاهر نمایشی آدمک اثر می‌گذارند؛ به‌تنهایی مبنای توصیه پزشکی نیستند.', style: TextStyle(color: muted, fontSize: 12, height: 1.5)),
                        const SizedBox(height: 16),
                        _field(_name, 'نام نمایشی', 'مثلاً ZiCo', TextInputType.name),
                        const SizedBox(height: 12),
                        Row(children: [
                          Expanded(child: _field(_height, 'قد (cm)', 'مثلاً ۱۷۰', const TextInputType.numberWithOptions(decimal: true))),
                          const SizedBox(width: 10),
                          Expanded(child: _field(_weight, 'وزن فعلی (kg)', 'مثلاً ۶۵', const TextInputType.numberWithOptions(decimal: true))),
                        ]),
                        const SizedBox(height: 12),
                        _field(_goalWeight, 'وزن هدف (اختیاری)', 'فقط در صورت داشتن هدف مشخص', const TextInputType.numberWithOptions(decimal: true)),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 50,
                          child: FilledButton.icon(
                            onPressed: _saving ? null : _save,
                            icon: _saving
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                : const Icon(Icons.save_outlined),
                            label: Text(_saving ? 'در حال ذخیره...' : 'ذخیره اطلاعات'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 14),
        Card(
          child: SwitchListTile(
            value: locale.languageCode == 'en',
            onChanged: (value) => ref.read(localeProvider.notifier).state = Locale(value ? 'en' : 'fa'),
            title: Text(isFa ? 'زبان برنامه' : 'App language'),
            subtitle: const Text('فارسی / English'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.palette_outlined, color: AppTheme.blue),
            title: Text(isFa ? 'پوسته برنامه' : 'App theme'),
            subtitle: Text(isFa ? 'روشن، تاریک یا پیروی از سیستم' : 'Light, dark or system'),
            trailing: DropdownButton<ThemeMode>(
              value: ref.watch(themeModeProvider),
              items: const [
                DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
                DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
              ],
              onChanged: (value) {
                if (value != null) ref.read(themeModeProvider.notifier).state = value;
              },
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.privacy_tip_outlined, color: AppTheme.blue),
            title: Text(isFa ? 'حریم خصوصی و داده‌ها' : 'Privacy & data'),
            subtitle: Text(isFa ? 'مدیریت مجوزها و حذف حساب در مرحله اتصال بک‌اند اضافه می‌شود.' : 'Account controls will be enabled with backend integration.'),
          ),
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String hint,
    TextInputType keyboardType,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 7),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(hintText: hint, isDense: true),
        ),
      ],
    );
  }
}
