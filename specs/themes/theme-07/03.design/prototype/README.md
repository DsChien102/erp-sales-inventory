---
id: PROTOTYPE
type: prototype-manifest
theme: theme-07
title: "Theme 07 prototype"
owner: BA
status: ACTIVE
---
# Prototype — Theme 07

Prototype HTML của Theme 7 (Kho & Giá vốn) nằm ở [`html/`](html/README.md): dựng lại ngày 2026-12-01 trên nền chung `specs/prototype/shared/`, vẽ đúng Flutter cho iPhone 390; bản web 1280 chốt ngày 2026-12-03 qua Impeccable Live (`html/app/*-web.js`). Đây là nguồn hình ảnh và bố cục cho code Flutter; nghiệp vụ theo BJ / UC.

Bản harness cũ (v5.27 / v5.28, thiết kế G5, `html-legacy/`) đã xoá ngày 2026-12-03; xem lại trong lịch sử git (tới commit e645b5b52).

## Chạy

    python3 specs/prototype/serve.py   # từ gốc repo
    # mở http://127.0.0.1:8760/themes/theme-07/03.design/prototype/html/index.html

## Đặc tả đi kèm

- Screen Contract: [`../screens/`](../screens/) — bảng tra [`INDEX.md`](../screens/INDEX.md), màn đã bỏ [`RETIRED.md`](../screens/RETIRED.md).
- UI Flow: [`../flows/`](../flows/).
