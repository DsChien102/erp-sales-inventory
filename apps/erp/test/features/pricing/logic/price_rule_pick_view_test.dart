import 'package:erp/features/partner/data/models/partner_enums.dart';
import 'package:erp/features/partner/data/models/partner_list_item.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_pick_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('price_rule_pick_view', () {
    test('role label', () {
      expect(
        priceRuleCustomerRoleLabel(const [
          PartnerRoleType.customer,
          PartnerRoleType.supplier,
        ]),
        'KH & NCC',
      );
      expect(
        priceRuleCustomerRoleLabel(const [PartnerRoleType.customer]),
        'Khách hàng',
      );
      expect(
        priceRuleCustomerRoleLabel(const [PartnerRoleType.supplier]),
        'Nhà cung cấp',
      );
      expect(priceRuleCustomerRoleLabel(const []), 'Chưa có vai trò');
    });

    test('customer subline', () {
      const org = PartnerListItemDto(
        partnerId: 'c1',
        displayName: 'Công ty TNHH Thú y An Phát',
        partnerType: PartnerType.organization,
        status: PartnerStatus.active,
        roles: [PartnerRoleType.customer, PartnerRoleType.supplier],
        email: 'muahang@anphatvet.vn',
        phone: '0900000000',
      );
      expect(
        priceRuleCustomerSubline(org),
        'muahang@anphatvet.vn · Cũng là NCC',
      );

      const phoneOnly = PartnerListItemDto(
        partnerId: 'c2',
        displayName: 'Nguyễn Văn Hùng',
        partnerType: PartnerType.person,
        status: PartnerStatus.active,
        roles: [PartnerRoleType.customer],
        phone: '0912 345 678',
      );
      expect(priceRuleCustomerSubline(phoneOnly), '0912 345 678');

      const supplierNoContact = PartnerListItemDto(
        partnerId: 'c3',
        displayName: 'NCC',
        partnerType: PartnerType.organization,
        status: PartnerStatus.active,
        roles: [PartnerRoleType.supplier],
      );
      expect(priceRuleCustomerSubline(supplierNoContact), 'Cũng là NCC');

      const empty = PartnerListItemDto(
        partnerId: 'c4',
        displayName: 'Trống',
        partnerType: PartnerType.person,
        status: PartnerStatus.active,
        roles: [PartnerRoleType.customer],
      );
      expect(priceRuleCustomerSubline(empty), isNull);
    });

    test('unit floor line', () {
      const hidden = PriceRuleUnitOption(
        productUnitId: 'u4',
        unitName: 'Thùng',
        isBase: false,
        listPriceMinor: 2200000,
        floorPriceMinor: null,
        floorPriceHidden: true,
      );
      expect(priceRuleUnitFloorLine(hidden), isNull);

      const missing = PriceRuleUnitOption(
        productUnitId: 'u2',
        unitName: 'Vỉ',
        isBase: false,
        listPriceMinor: 12500,
        floorPriceMinor: null,
        floorPriceHidden: false,
      );
      expect(priceRuleUnitFloorLine(missing), 'Không có giá sàn');

      const visible = PriceRuleUnitOption(
        productUnitId: 'u1',
        unitName: 'Hộp',
        isBase: true,
        listPriceMinor: 115741,
        floorPriceMinor: 90741,
        floorPriceHidden: false,
      );
      expect(priceRuleUnitFloorLine(visible), 'Giá sàn 90.741đ');
    });

    test('unit count', () {
      expect(priceRuleUnitCountText(0), '');
      expect(priceRuleUnitCountText(5), '5 đơn vị');
    });
  });
}
