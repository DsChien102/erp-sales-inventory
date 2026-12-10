import 'package:flutter/material.dart';

import '../../../logic/product_guided_create_state.dart';

/// Holds all [TextEditingController]s, [FocusNode]s, and [ScrollController]
/// for [ProductGuidedCreatePage] above the responsive layout switch so switching
/// steps/sections or viewport width never loses typed text or IME composition.
class ProductCreateControllers {
  ProductCreateControllers(ProductGuidedCreateState initial)
      : name = TextEditingController(text: initial.name),
        tradeName = TextEditingController(text: initial.tradeName),
        sku = TextEditingController(text: initial.sku),
        barcode = TextEditingController(text: initial.barcode),
        baseUnit = TextEditingController(text: initial.baseUnit),
        baseCost = TextEditingController(text: initial.baseCost),
        customAutoMarkup = TextEditingController(text: initial.customAutoMarkup),
        customAutoFloorMarkup = TextEditingController(text: initial.customAutoFloorMarkup),
        manualListPrice = TextEditingController(text: initial.manualListPrice),
        manualFloorPrice = TextEditingController(text: initial.manualFloorPrice),
        note = TextEditingController(text: initial.note);

  final TextEditingController name;
  final TextEditingController tradeName;
  final TextEditingController sku;
  final TextEditingController barcode;
  final TextEditingController baseUnit;
  final TextEditingController baseCost;
  final TextEditingController customAutoMarkup;
  final TextEditingController customAutoFloorMarkup;
  final TextEditingController manualListPrice;
  final TextEditingController manualFloorPrice;
  final TextEditingController note;

  final FocusNode skuFocus = FocusNode();
  final FocusNode barcodeFocus = FocusNode();
  final FocusNode unitFocus = FocusNode();
  final ScrollController webScroll = ScrollController();

  void syncFromState(ProductGuidedCreateState curr) {
    _sync(name, curr.name);
    _sync(tradeName, curr.tradeName);
    _sync(sku, curr.sku);
    _sync(barcode, curr.barcode);
    _sync(baseUnit, curr.baseUnit);
    _sync(baseCost, curr.baseCost);
    _sync(customAutoMarkup, curr.customAutoMarkup);
    _sync(customAutoFloorMarkup, curr.customAutoFloorMarkup);
    _sync(manualListPrice, curr.manualListPrice);
    _sync(manualFloorPrice, curr.manualFloorPrice);
    _sync(note, curr.note);
  }

  static void _sync(TextEditingController controller, String currVal) {
    if (currVal != controller.text) {
      controller.text = currVal;
    }
  }

  void dispose() {
    name.dispose();
    tradeName.dispose();
    sku.dispose();
    barcode.dispose();
    baseUnit.dispose();
    baseCost.dispose();
    customAutoMarkup.dispose();
    customAutoFloorMarkup.dispose();
    manualListPrice.dispose();
    manualFloorPrice.dispose();
    note.dispose();
    skuFocus.dispose();
    barcodeFocus.dispose();
    unitFocus.dispose();
    webScroll.dispose();
  }
}
