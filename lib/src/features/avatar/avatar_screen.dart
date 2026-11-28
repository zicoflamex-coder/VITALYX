import 'package:flutter/material.dart';

class AvatarScreen extends StatelessWidget {
  const AvatarScreen({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: const [
      Text('آدمک من', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      SizedBox(height: 8),
      Text('Avatar Studio', style: TextStyle(color: Color(0xFF52C7F5), letterSpacing: 1.2)),
      SizedBox(height: 18),
      Card(child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(children: [
          Icon(Icons.view_in_ar, size: 90, color: Color(0xFF52C7F5)),
          SizedBox(height: 14),
          Text('فضای نمایش مدل سه‌بعدی'),
          SizedBox(height: 8),
          Text('مدل واقعی GLB، ریگ، لباس‌ها و انیمیشن‌ها باید به این بخش متصل شوند.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, height: 1.5)),
        ]),
      )),
      SizedBox(height: 18),
      Text('شخصی‌سازی', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      SizedBox(height: 12),
      _AvatarOption(title: 'مدل مو', subtitle: 'انتخاب مدل و رنگ مو'),
      _AvatarOption(title: 'چشم و چهره', subtitle: 'انتخاب فرم و رنگ چشم و ویژگی‌های چهره'),
      _AvatarOption(title: 'لباس', subtitle: 'لباس ورزشی و آیتم‌های آزادشده'),
      _AvatarOption(title: 'کفش و اکسسوری', subtitle: 'انتخاب تجهیزات ظاهری'),
    ],
  );
}

class _AvatarOption extends StatelessWidget {
  const _AvatarOption({required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: const Icon(Icons.checkroom_outlined, color: Color(0xFF52C7F5)),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
    ),
  );
}
