import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'profile_repository.dart';

final profileProvider = FutureProvider<VitalyxProfile>(
  (ref) => ProfileRepository.load(),
);
