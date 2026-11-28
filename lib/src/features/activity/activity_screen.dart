import 'package:flutter/material.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: const [
      Text('فعالیت من', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      SizedBox(height: 8),
      Text('آمار فعالیت پس از اتصال حسگر قدم‌شمار یا Health Connect نمایش داده می‌شود.',
        style: TextStyle(color: Colors.white60, height: 1.6)),
      SizedBox(height: 20),
      Card(child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.directions_walk, size: 34, color: Color(0xFF52C7F5)),
          SizedBox(height: 12),
          Text('قدم‌های امروز', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('هنوز داده‌ای ثبت نشده است.'),
        ]),
      )),
    ],
  );
}
