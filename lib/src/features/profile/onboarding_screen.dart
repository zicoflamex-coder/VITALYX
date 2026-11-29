import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'profile_repository.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({required this.onComplete, super.key});
  final ValueChanged<VitalyxProfile> onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _goalWeight = TextEditingController();
  final _allergies = TextEditingController();
  final _limitations = TextEditingController();

  int _step = 0;
  String _sex = 'ترجیح می‌دهم نگویم';
  String _goal = 'کاهش وزن';
  String _activity = 'کم‌تحرک';
  String _place = 'خانه';
  String _experience = 'مبتدی';
  String _diet = 'بدون رژیم خاص';
  int _days = 3;
  int _minutes = 30;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    _goalWeight.dispose();
    _allergies.dispose();
    _limitations.dispose();
    super.dispose();
  }

  double? _number(String value) {
    var text = value.trim().replaceAll('٫', '.').replaceAll('٬', '').replaceAll(',', '.');
    const fa = '۰۱۲۳۴۵۶۷۸۹';
    const ar = '٠١٢٣٤٥٦٧٨٩';
    for (var i = 0; i < 10; i++) {
      text = text.replaceAll(fa[i], '$i').replaceAll(ar[i], '$i');
    }
    return double.tryParse(text);
  }

  void _next() {
    if (_step == 0 && _name.text.trim().isEmpty) {
      _message('نام نمایشی را وارد کن.');
      return;
    }
    if (_step == 1) {
      final age = _number(_age.text);
      final height = _number(_height.text);
      final weight = _number(_weight.text);
      if (age == null || age < 13 || age > 100 || height == null || height < 100 || height > 230 || weight == null || weight < 25 || weight > 350) {
        _message('سن، قد و وزن را با مقدار معتبر وارد کن.');
        return;
      }
    }
    if (_step < 5) {
      setState(() => _step++);
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    final profile = VitalyxProfile(
      displayName: _name.text.trim(),
      age: _number(_age.text)?.round(),
      sex: _sex,
      heightCm: _number(_height.text),
      weightKg: _number(_weight.text),
      goalWeightKg: _number(_goalWeight.text),
      primaryGoal: _goal,
      activityLevel: _activity,
      trainingPlace: _place,
      experience: _experience,
      trainingDays: _days,
      sessionMinutes: _minutes,
      dietStyle: _diet,
      allergies: _allergies.text.trim(),
      limitations: _limitations.text.trim(),
    );
    try {
      await ProfileRepository.save(profile);
      if (mounted) widget.onComplete(profile);
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        _message('ذخیره اطلاعات ناموفق بود. دوباره تلاش کن.');
      }
    }
  }

  void _message(String value) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));

  @override
  Widget build(BuildContext context) {
    final titles = ['به VITALYX خوش آمدی', 'اطلاعات پایه', 'هدف تو چیست؟', 'سبک زندگی', 'برنامه تمرین', 'تغذیه و محدودیت‌ها'];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Text('VITALYX', style: TextStyle(color: AppTheme.blue, fontWeight: FontWeight.w900, letterSpacing: 2)),
                        const Spacer(),
                        Text('${_step + 1} از ۶', style: const TextStyle(color: AppTheme.muted, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(value: (_step + 1) / 6, minHeight: 6, backgroundColor: AppTheme.blue.withValues(alpha: .12)),
                    ),
                    const SizedBox(height: 24),
                    Text(titles[_step], style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: AppTheme.ink)),
                    const SizedBox(height: 6),
                    const Text('چند سؤال کوتاه برای ساخت تجربه‌ای متناسب با شرایط واقعی تو.', style: TextStyle(color: AppTheme.muted, height: 1.6)),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 22),
                  child: _stepContent(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
                child: Row(
                  children: [
                    if (_step > 0)
                      OutlinedButton(onPressed: _saving ? null : () => setState(() => _step--), child: const Text('بازگشت')),
                    if (_step > 0) const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: _saving ? null : _next,
                        style: FilledButton.styleFrom(backgroundColor: AppTheme.blue, minimumSize: const Size.fromHeight(52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17))),
                        child: _saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(_step == 5 ? 'ساخت برنامه من' : 'ادامه', style: const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepContent() {
    switch (_step) {
      case 0:
        return Column(
          children: [
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(colors: [Color(0xFFDDF3FF), Color(0xFFF4FAFF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              ),
              child: const Center(child: Icon(Icons.sports_gymnastics_rounded, color: AppTheme.blue, size: 100)),
            ),
            const SizedBox(height: 20),
            _field(_name, 'اسم تو چیه؟', 'نام نمایشی', TextInputType.name),
            const SizedBox(height: 12),
            const Text('اطلاعاتت روی همین دستگاه ذخیره می‌شود. برای همگام‌سازی ابری و حساب کاربری واقعی، اتصال امن سرور در مرحله بعد اضافه خواهد شد.', style: TextStyle(color: AppTheme.muted, height: 1.6, fontSize: 12)),
          ],
        );
      case 1:
        return Column(children: [
          _field(_age, 'چند سالته؟', 'سن', TextInputType.number),
          const SizedBox(height: 12),
          _choice('جنسیت (اختیاری)', ['زن', 'مرد', 'ترجیح می‌دهم نگویم'], _sex, (v) => setState(() => _sex = v)),
          const SizedBox(height: 12),
          _field(_height, 'قد به سانتی‌متر', 'مثلاً ۱۷۰', const TextInputType.numberWithOptions(decimal: true)),
          const SizedBox(height: 12),
          _field(_weight, 'وزن فعلی به کیلوگرم', 'مثلاً ۷۰', const TextInputType.numberWithOptions(decimal: true)),
          const SizedBox(height: 12),
          _field(_goalWeight, 'وزن هدف (اختیاری)', 'مثلاً ۶۵', const TextInputType.numberWithOptions(decimal: true)),
        ]);
      case 2:
        return _choice('مهم‌ترین هدف تو', ['کاهش وزن', 'افزایش وزن', 'عضله‌سازی', 'افزایش قدرت', 'تناسب اندام و سلامتی', 'افزایش انعطاف‌پذیری'], _goal, (v) => setState(() => _goal = v));
      case 3:
        return Column(children: [
          _choice('فعالیت روزانه‌ات چقدره؟', ['کم‌تحرک', 'کمی فعال', 'فعال', 'بسیار فعال'], _activity, (v) => setState(() => _activity = v)),
          const SizedBox(height: 14),
          _choice('کجا راحت‌تر تمرین می‌کنی؟', ['خانه', 'باشگاه', 'فضای باز', 'ترکیبی'], _place, (v) => setState(() => _place = v)),
          const SizedBox(height: 14),
          _choice('سطح تجربه ورزشی', ['مبتدی', 'متوسط', 'حرفه‌ای'], _experience, (v) => setState(() => _experience = v)),
        ]);
      case 4:
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _choice('چند روز در هفته؟', ['۱', '۲', '۳', '۴', '۵', '۶'], _days.toString(), (v) => setState(() => _days = int.parse(v))),
          const SizedBox(height: 18),
          _choice('زمان هر جلسه', ['۱۵', '۲۰', '۳۰', '۴۵', '۶۰'], _minutes.toString(), (v) => setState(() => _minutes = int.parse(v))),
          const SizedBox(height: 12),
          const Text('برنامه تمرینی بعد از تکمیل اطلاعات و با درنظرگرفتن محدودیت‌های بدنی ساخته می‌شود.', style: TextStyle(color: AppTheme.muted, height: 1.6)),
        ]);
      default:
        return Column(children: [
          _choice('الگوی غذایی', ['بدون رژیم خاص', 'گیاه‌خواری', 'وگان', 'کم‌کربوهیدرات', 'مدیترانه‌ای', 'سایر'], _diet, (v) => setState(() => _diet = v)),
          const SizedBox(height: 14),
          _field(_allergies, 'حساسیت یا مواد غذایی ممنوع', 'مثلاً بادام‌زمینی، لبنیات…', TextInputType.text),
          const SizedBox(height: 14),
          _field(_limitations, 'آسیب‌دیدگی یا محدودیت تمرین', 'در صورت وجود توضیح بده؛ در غیر این صورت خالی بگذار', TextInputType.multiline, maxLines: 3),
          const SizedBox(height: 12),
          const Text('این اطلاعات برای شخصی‌سازی اولیه‌اند و جایگزین ارزیابی متخصص سلامت نیستند. هر زمان می‌توانی آن‌ها را تغییر بدهی.', style: TextStyle(color: AppTheme.muted, fontSize: 12, height: 1.6)),
        ]);
    }
  }

  Widget _field(TextEditingController controller, String label, String hint, TextInputType type, {int maxLines = 1}) => TextField(
    controller: controller,
    keyboardType: type,
    maxLines: maxLines,
    decoration: InputDecoration(labelText: label, hintText: hint, filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide(color: AppTheme.blue.withValues(alpha: .14))), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide(color: AppTheme.blue.withValues(alpha: .14)))),
  );

  Widget _choice(String title, List<String> options, String selected, ValueChanged<String> onChanged) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      ...options.map((option) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: InkWell(
          onTap: () => onChanged(option),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            decoration: BoxDecoration(
              color: selected == option ? AppTheme.blue.withValues(alpha: .10) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: selected == option ? AppTheme.blue : const Color(0xFFE6EEF5), width: selected == option ? 1.5 : 1),
            ),
            child: Row(children: [
              Expanded(child: Text(option, style: TextStyle(fontWeight: selected == option ? FontWeight.w800 : FontWeight.w500, color: AppTheme.ink))),
              Icon(selected == option ? Icons.radio_button_checked : Icons.radio_button_off, color: selected == option ? AppTheme.blue : AppTheme.muted, size: 20),
            ]),
          ),
        ),
      )),
    ],
  );
}
