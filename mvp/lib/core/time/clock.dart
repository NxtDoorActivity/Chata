import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Injectable time source so trial, daily content and progress logic are
/// testable.
typedef Clock = DateTime Function();

final clockProvider = Provider<Clock>((ref) => DateTime.now);
