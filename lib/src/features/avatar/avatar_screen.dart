import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../profile/profile_providers.dart';
import 'clay_avatar.dart';

class AvatarScreen extends ConsumerStatefulWidget {
  const AvatarScreen({super.key});

  @override
  ConsumerState<AvatarScreen> createState() => _AvatarScreenState();
}

class _AvatarScreenState extends ConsumerState<AvatarScreen> {
  static const _bodyKey = 'avatar.body_color';
  static const _outfitKey = 'avatar.outfit_color';
  static const _eyesKey = 'avatar.eye_style';

  static const _bodyColors = [
    Color(0xFF398DE0),
    Color(0xFF53B8A7),
    Color(0xFF9A83D8),
    Color(0xFFED9292),
    Color(0xFFE8B95C),
    Color(0xFF627C9D),
  ];
  static const _outfitColors = [
    Color(0xFF173B66),
    Color(0xFF26364A),
    Color(0xFF347A70),
    Color(0xFF8056A8),
    Color(0xFFCC754E),
    Color(0xFFDAA934),
  ];

  int _bodyColor = 0;
  int _outfitColor = 0;
  int _eyeStyle = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCustomization();
  }

  Future<void> _loadCustomization() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _bodyColor = (prefs.getInt(_bodyKey) ?? 0).clamp(0, _bodyColors.length - 1).toInt();
      _outfitColor = (prefs.getInt(_outfitKey) ?? 0).clamp(0, _outfitColors.length - 1).toInt();
      _eyeStyle = (prefs.getInt(_eyesKey) ?? 0).clamp(0, 2).toInt();
      _loading = false;
    });
  }

  Future<void> _saveCustomization() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_bodyKey, _bodyColor);
    await prefs.setInt(_outfitKey, _outfitColor);
    await prefs.setInt(_eyesKey, _eyeStyle);
  }

  Future<void> _change(void Function() change) async {
    setState(change);
    await _saveCustomization();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? Colors.white60 : AppTheme.muted;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
      children: [
        const Text('همراه من', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        Text('شخصیت اختصاصی VITALYX را بساز', style: TextStyle(color: AppTheme.blue, fontWeight: FontWeight.w600)),
        const SizedBox(height: 18),
        Container(
          height: 350,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [Color(0xFF203C59), Color(0xFF14263C)]
                  : const [Color(0xFFEAF7FF), Color(0xFFDCEEFF), Color(0xFFF8FCFF)],
            ),
            border: Border.all(color: AppTheme.blue.withValues(alpha: .14)),
            boxShadow: [
              BoxShadow(color: AppTheme.blue.withValues(alpha: .08), blurRadius: 24, offset: const Offset(0, 12)),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 18,
                child: Text('همراه مسیر تو', style: TextStyle(color: isDark ? Colors.white70 : AppTheme.ink, fontWeight: FontWeight.w700)),
              ),
              if (_loading)
                const CircularProgressIndicator()
              else
                profile.when(
                  loading: () => const CircularProgressIndicator(),
                  error: (error, stack) => Text('بارگذاری پروفایل انجام نشد', style: TextStyle(color: muted)),
                  data: (value) => Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      ClayAvatar(
                        profile: value,
                        size: 255,
                        bodyColor: _bodyColors[_bodyColor],
                        outfitColor: _outfitColors[_outfitColor],
                        eyeStyle: _eyeStyle,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        value.displayName.isEmpty ? 'شخصیت من' : value.displayName,
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: isDark ? Colors.white : AppTheme.ink),
                      ),
                      Text('ظاهر قابل تغییر، پیشرفت واقعی', style: TextStyle(fontSize: 11, color: muted)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text('رنگ شخصیت', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        const SizedBox(height: 10),
        _ColorPicker(
          colors: _bodyColors,
          selected: _bodyColor,
          onSelected: (value) => _change(() => _bodyColor = value),
        ),
        const SizedBox(height: 20),
        const Text('رنگ لباس', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        const SizedBox(height: 10),
        _ColorPicker(
          colors: _outfitColors,
          selected: _outfitColor,
          onSelected: (value) => _change(() => _outfitColor = value),
        ),
        const SizedBox(height: 20),
        const Text('حالت چشم‌ها', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            _EyeChoice(label: 'معمولی', selected: _eyeStyle == 0, onTap: () => _change(() => _eyeStyle = 0)),
            _EyeChoice(label: 'ریزتر', selected: _eyeStyle == 1, onTap: () => _change(() => _eyeStyle = 1)),
            _EyeChoice(label: 'شاد', selected: _eyeStyle == 2, onTap: () => _change(() => _eyeStyle = 2)),
          ],
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.auto_awesome, color: AppTheme.blue),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'این شخصیت یک همراه گرافیکی و انگیزشی است. تناسبات نمایشی آن با اطلاعات پروفایل تغییر می‌کند، اما اسکن بدن یا ارزیابی پزشکی نیست.',
                    style: TextStyle(color: muted, fontSize: 12, height: 1.6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ColorPicker extends StatelessWidget {
  const _ColorPicker({required this.colors, required this.selected, required this.onSelected});
  final List<Color> colors;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 10,
    children: [
      for (var i = 0; i < colors.length; i++)
        InkWell(
          onTap: () => onSelected(i),
          borderRadius: BorderRadius.circular(30),
          child: Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: colors[i],
              shape: BoxShape.circle,
              border: Border.all(
                color: selected == i ? AppTheme.ink : Colors.transparent,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(color: colors[i].withValues(alpha: .22), blurRadius: 8, offset: const Offset(0, 3)),
              ],
            ),
            child: selected == i ? const Icon(Icons.check, color: Colors.white, size: 19) : null,
          ),
        ),
    ],
  );
}

class _EyeChoice extends StatelessWidget {
  const _EyeChoice({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: selected,
    onSelected: (_) => onTap(),
  );
}
