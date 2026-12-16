-- Title: drop stale catalog.create_product overload without reference_id
-- Kind: patch
-- Intent: catalog_drop_stale_create_product
-- Context: bản cũ đọc cột sku_normalized đã bỏ ở 20260710002 nên luôn lỗi; không nơi nào gọi. create_guided_product dùng bản có p_reference_id
-- Touches: create_product
-- Safety: idempotent ; low (chỉ xoá overload chết)
-- Depends on: 20260717005_catalog_product_code_reuse_after_soft_delete_rpcs

drop function if exists catalog.create_product(
  uuid, text, uuid, text, text, text, text, text, jsonb, text, text, jsonb, uuid
);
