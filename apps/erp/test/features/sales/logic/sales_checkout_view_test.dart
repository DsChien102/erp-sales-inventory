import 'package:erp/features/sales/logic/sales_checkout_state.dart';
import 'package:erp/features/sales/logic/sales_checkout_view.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_checkout_vm.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  SalesCheckoutState state({
    SalesCheckoutStatus status = SalesCheckoutStatus.ready,
    SalesCheckoutAttemptStatus attemptStatus = SalesCheckoutAttemptStatus.idle,
  }) {
    return SalesCheckoutState(
      status: status,
      attemptStatus: attemptStatus,
      vm: const SalesCheckoutVm(
        runtimeDraftId: 'draft-1',
        provisionalTotalAmountMinor: 441000,
      ),
    );
  }

  test('body branch prioritizes attemptStatus over status', () {
    expect(
      checkoutBodyBranch(state(attemptStatus: SalesCheckoutAttemptStatus.recovering)),
      SalesCheckoutBodyBranch.recovering,
    );
    expect(
      checkoutBodyBranch(state(attemptStatus: SalesCheckoutAttemptStatus.unknown)),
      SalesCheckoutBodyBranch.unknown,
    );
    expect(
      checkoutBodyBranch(
        state(
          status: SalesCheckoutStatus.blocked,
          attemptStatus: SalesCheckoutAttemptStatus.blocked,
        ),
      ),
      SalesCheckoutBodyBranch.blocked,
    );
    expect(
      checkoutBodyBranch(
        state(
          status: SalesCheckoutStatus.failure,
          attemptStatus: SalesCheckoutAttemptStatus.idle,
        ),
      ),
      SalesCheckoutBodyBranch.precheckError,
    );
    expect(
      checkoutBodyBranch(
        state(
          status: SalesCheckoutStatus.failure,
          attemptStatus: SalesCheckoutAttemptStatus.failure,
        ),
      ),
      SalesCheckoutBodyBranch.form,
    );
    expect(
      checkoutBodyBranch(
        state(
          status: SalesCheckoutStatus.ready,
          attemptStatus: SalesCheckoutAttemptStatus.submitting,
        ),
      ),
      SalesCheckoutBodyBranch.form,
    );
  });

  test('percent index maps percentage ranges and walk-in', () {
    expect(checkoutPercentIndex(paidMinor: 441000, totalMinor: 441000, isWalkIn: false), 2);
    expect(checkoutPercentIndex(paidMinor: 75, totalMinor: 100, isWalkIn: false), 2);
    expect(checkoutPercentIndex(paidMinor: 74, totalMinor: 100, isWalkIn: false), 1);
    expect(checkoutPercentIndex(paidMinor: 25, totalMinor: 100, isWalkIn: false), 1);
    expect(checkoutPercentIndex(paidMinor: 24, totalMinor: 100, isWalkIn: false), 0);
    expect(checkoutPercentIndex(paidMinor: 0, totalMinor: 0, isWalkIn: false), 2);
    expect(checkoutPercentIndex(paidMinor: 0, totalMinor: 441000, isWalkIn: true), 2);
  });
}
