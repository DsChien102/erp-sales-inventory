import 'package:erp/features/catalog/presentation/routing/product_leave_guard.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _FakeContext extends Fake implements BuildContext {}

class _FakeState extends Fake implements GoRouterState {}

void main() {
  test('onExit without registration is true', () async {
    expect(await ProductLeaveGuard.onExit(_FakeContext(), _FakeState()), isTrue);
  });

  test('registered function decides', () async {
    Future<bool> no() async => false;
    ProductLeaveGuard.register(no);
    expect(await ProductLeaveGuard.onExit(_FakeContext(), _FakeState()), isFalse);
    ProductLeaveGuard.unregister(no);
    expect(await ProductLeaveGuard.onExit(_FakeContext(), _FakeState()), isTrue);
  });

  test('unregister other fn keeps current', () async {
    Future<bool> mine() async => false;
    Future<bool> other() async => true;
    ProductLeaveGuard.register(mine);
    ProductLeaveGuard.unregister(other);
    expect(await ProductLeaveGuard.onExit(_FakeContext(), _FakeState()), isFalse);
    ProductLeaveGuard.unregister(mine);
  });
}
