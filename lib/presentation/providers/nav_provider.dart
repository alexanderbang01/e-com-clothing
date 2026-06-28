import 'package:flutter_riverpod/flutter_riverpod.dart';

final navIndexProvider = StateProvider<int>((ref) => 0);

final themeProvider = StateProvider<bool>((ref) => false); // false = light
