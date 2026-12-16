import 'dart:ui';

import 'package:c45_design_system/design_system.dart';

/// Ngưỡng chuyển sang bố cục web của Theme 7 Kho (>= 1024).
bool warehouseUsesWebLayout(Size size) => size.width >= VBreakpoints.desktop;
