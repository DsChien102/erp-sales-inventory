import 'package:flutter/widgets.dart';

/// Navigator gốc của `appRouter`: route con cần đè lên cả khung (StoreShell) dùng khoá này.
final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
