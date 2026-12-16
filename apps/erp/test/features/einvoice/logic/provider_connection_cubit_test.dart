import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:erp/features/einvoice/data/einvoice_configuration_repository.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/logic/provider_connection_cubit.dart';
import 'package:erp/features/einvoice/logic/provider_connection_state.dart';

import '../support/fake_einvoice_configuration_repository.dart';
import '../support/t8f1_samples.dart';

class _SlowPollRepo extends FakeEInvoiceConfigurationRepository {
  _SlowPollRepo()
      : super(scenario: FakeEInvoiceConfigurationScenario.connectionScreenPending);

  final completer = Completer<void>();
  int getScreenCalls = 0;

  @override
  Future<ProviderConnectionScreenDto> getConnectionScreen() async {
    getScreenCalls++;
    calls.add('getConnectionScreen');
    if (getScreenCalls == 2) {
      await completer.future;
    }
    return FakeEInvoiceConfigurationFixtures.connectedScreen(
      status: ProviderConnectionStatus.checkRequired,
    );
  }
}

class _TestableProviderConnectionCubit extends ProviderConnectionCubit {
  _TestableProviderConnectionCubit(EInvoiceConfigurationRepository repo)
      : super(repository: repo);

  void testEmit(ProviderConnectionState s) => emit(s);
}

void main() {
  group('ProviderConnectionCubit', () {
    test('close cancels polling', () async {
      final repo = FakeEInvoiceConfigurationRepository(
        scenario: FakeEInvoiceConfigurationScenario.connectionScreenPending,
      );
      final cubit = ProviderConnectionCubit(
        repository: repo,
        pollInterval: const Duration(milliseconds: 10),
      );

      await cubit.load();
      await cubit.close();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final count = repo.calls.where((c) => c == 'getConnectionScreen').length;
      expect(count, equals(1));
    });

    test('slow poll does not overlap', () async {
      final repo = _SlowPollRepo();
      final cubit = ProviderConnectionCubit(
        repository: repo,
        pollInterval: const Duration(milliseconds: 10),
      );

      await cubit.load();
      await Future<void>.delayed(const Duration(milliseconds: 35));
      expect(repo.getScreenCalls, equals(2));

      repo.completer.complete();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(repo.getScreenCalls, greaterThanOrEqualTo(3));

      await cubit.close();
    });

    test('poll update keeps reconnect mode', () async {
      final repo = FakeEInvoiceConfigurationRepository();
      final cubit = _TestableProviderConnectionCubit(repo);

      cubit.testEmit(
        ProviderConnectionLoaded(
          screen: FakeEInvoiceConfigurationFixtures.connectedScreen(
            status: ProviderConnectionStatus.reconnectRequired,
          ),
          reconnectMode: true,
          accountError: 'x',
        ),
      );

      cubit.updateScreenFromQuery(
        FakeEInvoiceConfigurationFixtures.connectedScreen(
          status: ProviderConnectionStatus.checkRequired,
        ),
      );

      final state = cubit.state as ProviderConnectionLoaded;
      expect(state.reconnectMode, isTrue);
      expect(state.accountError, equals('x'));
      expect(state.screen.connection.status, equals(ProviderConnectionStatus.checkRequired));

      await cubit.close();
    });

    test('auth failed code maps to authFailed', () async {
      final repo = FakeEInvoiceConfigurationRepository(
        scenario: FakeEInvoiceConfigurationScenario.connectAuthFailed,
      );
      final cubit = ProviderConnectionCubit(repository: repo);
      await cubit.load();

      final result = await cubit.connect(account: 'ketoan@anphu.vn', password: 'bad');
      expect(result, equals(ProviderConnectionSubmitResult.failed));

      await cubit.close();
    });

    test('poll checkRequired to connected emits becameConnected', () async {
      final repo = T8F1FakeRepository(
        connectionScreen: t8ConnectionScreen(
          status: ProviderConnectionStatus.checkRequired,
        ),
      );
      final cubit = ProviderConnectionCubit(
        repository: repo,
        pollInterval: const Duration(milliseconds: 10),
      );
      await cubit.load();

      repo.connectionScreen = t8ConnectionScreen(
        status: ProviderConnectionStatus.connected,
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));

      final s = cubit.state as ProviderConnectionLoaded;
      expect(s.screen.connection.status, ProviderConnectionStatus.connected);
      expect(s.notice, ProviderConnectionNotice.becameConnected);

      await cubit.close();
    });

    test('poll to reconnectRequired emits becameError', () async {
      final repo = T8F1FakeRepository(
        connectionScreen: t8ConnectionScreen(
          status: ProviderConnectionStatus.checkRequired,
        ),
      );
      final cubit = ProviderConnectionCubit(
        repository: repo,
        pollInterval: const Duration(milliseconds: 10),
      );
      await cubit.load();

      repo.connectionScreen = t8ConnectionScreen(
        status: ProviderConnectionStatus.reconnectRequired,
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));

      final s = cubit.state as ProviderConnectionLoaded;
      expect(s.screen.connection.status, ProviderConnectionStatus.reconnectRequired);
      expect(s.notice, ProviderConnectionNotice.becameError);

      await cubit.close();
    });

    test('poll to disconnected has no notice', () async {
      final repo = T8F1FakeRepository(
        connectionScreen: t8ConnectionScreen(
          status: ProviderConnectionStatus.checkRequired,
        ),
      );
      final cubit = ProviderConnectionCubit(
        repository: repo,
        pollInterval: const Duration(milliseconds: 10),
      );
      await cubit.load();

      repo.connectionScreen = t8ConnectionScreen(
        status: ProviderConnectionStatus.disconnected,
        maskedAccount: null,
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));

      final s = cubit.state as ProviderConnectionLoaded;
      expect(s.screen.connection.status, ProviderConnectionStatus.disconnected);
      expect(s.notice, isNull);

      await cubit.close();
    });

    test('user disconnect from pending has no notice', () async {
      final repo = T8F1FakeRepository(
        connectionScreen: t8ConnectionScreen(
          status: ProviderConnectionStatus.checkRequired,
        ),
      );
      final cubit = ProviderConnectionCubit(repository: repo);
      await cubit.load();

      final result = await cubit.disconnect();
      expect(result, ProviderConnectionSubmitResult.disconnected);
      final s = cubit.state as ProviderConnectionLoaded;
      expect(s.notice, isNull);

      await cubit.close();
    });

    test('connect returns pending without notice', () async {
      final repo = T8F1FakeRepository(
        connectionScreen: t8ConnectionScreen(
          status: ProviderConnectionStatus.disconnected,
          maskedAccount: null,
        ),
      );
      final cubit = ProviderConnectionCubit(repository: repo);
      await cubit.load();

      final result = await cubit.connect(account: 'ketoan@anphat.vn', password: 'secret');
      expect(result, ProviderConnectionSubmitResult.verificationPending);
      final s = cubit.state as ProviderConnectionLoaded;
      expect(s.notice, isNull);

      await cubit.close();
    });

    test('exit reconnect mode returns to error card', () async {
      final repo = T8F1FakeRepository(
        connectionScreen: t8ConnectionScreen(
          status: ProviderConnectionStatus.reconnectRequired,
        ),
      );
      final cubit = ProviderConnectionCubit(repository: repo);
      await cubit.load();
      cubit.enterReconnectMode();
      await cubit.reconnect(account: '', password: '');
      expect((cubit.state as ProviderConnectionLoaded).showsForm, isTrue);

      cubit.exitReconnectMode();
      final s = cubit.state as ProviderConnectionLoaded;
      expect(s.reconnectMode, isFalse);
      expect(s.showsForm, isFalse);
      expect(s.accountError, isNull);
      expect(s.passwordError, isNull);

      await cubit.close();
    });

    test('clear notice', () async {
      final repo = T8F1FakeRepository(
        connectionScreen: t8ConnectionScreen(
          status: ProviderConnectionStatus.checkRequired,
        ),
      );
      final cubit = ProviderConnectionCubit(
        repository: repo,
        pollInterval: const Duration(milliseconds: 10),
      );
      await cubit.load();
      repo.connectionScreen = t8ConnectionScreen(
        status: ProviderConnectionStatus.connected,
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect((cubit.state as ProviderConnectionLoaded).notice, isNotNull);

      cubit.clearNotice();
      expect((cubit.state as ProviderConnectionLoaded).notice, isNull);

      await cubit.close();
    });
  });
}
