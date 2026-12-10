import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/data/product_repository.dart';
import 'package:erp/features/catalog/logic/product_note_edit_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

final class _Repo extends Fake implements ProductRepository {
  Map<String, Object?>? sent;
  Object? error;

  @override
  Future<void> updateProfile({
    required String productId,
    int? expectedVersion,
    required String productName,
    String? commercialName,
    String? sku,
    String? barcode,
    String? description,
    String? note,
    ProductTrackingMode? trackingMode,
    bool? expiryRequired,
  }) async {
    if (error != null) throw error!;
    sent = {
      'productId': productId,
      'expectedVersion': expectedVersion,
      'productName': productName,
      'commercialName': commercialName,
      'sku': sku,
      'barcode': barcode,
      'description': description,
      'note': note,
    };
  }
}

ProductNoteEditCubit _cubit(_Repo repo, {String? initialNote}) => ProductNoteEditCubit(
      productRepository: repo,
      productId: 'p1',
      productName: 'A',
      tradeName: 't',
      sku: 'AMX500',
      barcode: 'b',
      description: 'd',
      expectedVersion: 3,
      initialNote: initialNote,
    );

void main() {
  test('note_save_keeps_profile_from_pcc', () async {
    final repo = _Repo();
    final cubit = _cubit(repo, initialNote: 'cũ');
    cubit.noteChanged('  mới  ');
    await cubit.submit();

    expect(cubit.state.status, ProductNoteEditStatus.success);
    expect(repo.sent, {
      'productId': 'p1',
      'expectedVersion': 3,
      'productName': 'A',
      'commercialName': 't',
      'sku': 'AMX500',
      'barcode': 'b',
      'description': 'd',
      'note': 'mới',
    });
  });

  test('blank note sends null', () async {
    final repo = _Repo();
    final cubit = _cubit(repo, initialNote: 'x');
    cubit.noteChanged('   ');
    await cubit.submit();
    expect(repo.sent!['note'], isNull);
  });

  test('hasChanges trims', () {
    final cubit = _cubit(_Repo(), initialNote: 'x');
    cubit.noteChanged(' x ');
    expect(cubit.hasChanges, isFalse);
    cubit.noteChanged('y');
    expect(cubit.hasChanges, isTrue);
  });

  test('error message', () async {
    final repo = _Repo()..error = Exception('boom');
    final cubit = _cubit(repo);
    cubit.noteChanged('a');
    await cubit.submit();
    expect(cubit.state.status, ProductNoteEditStatus.failure);
    expect(cubit.state.errorMessage, 'Không lưu được ghi chú');
  });
}
