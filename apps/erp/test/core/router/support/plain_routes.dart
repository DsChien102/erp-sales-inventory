import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Cây route thật của app (path, navigator key, cấu trúc shell), thay builder
/// bằng chữ để khỏi dựng DI. Route giả trong test trang không bắt được lỗi
/// `!keyReservation.contains(key)`: push một route nằm trong `StoreShell` khi
/// trang trên cùng ở navigator gốc làm go_router nhân bản khung.
RouteBase plainRoute(RouteBase route) => switch (route) {
  final GoRoute r => GoRoute(
    path: r.path,
    parentNavigatorKey: r.parentNavigatorKey,
    redirect: r.builder == null && r.pageBuilder == null ? r.redirect : null,
    builder: (_, state) => Scaffold(body: Text('P:${state.uri.path}')),
    routes: r.routes.map(plainRoute).toList(),
  ),
  final StatefulShellRoute r => StatefulShellRoute.indexedStack(
    builder: (_, _, shell) => shell,
    branches: [
      for (final b in r.branches) StatefulShellBranch(routes: b.routes.map(plainRoute).toList()),
    ],
  ),
  final ShellRoute r => ShellRoute(
    builder: (_, _, child) => child,
    routes: r.routes.map(plainRoute).toList(),
  ),
  _ => route,
};
