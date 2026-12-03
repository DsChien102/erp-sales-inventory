// SCR-090 Home Kho + SCR-091…096 trang khu vực — vẽ đúng Flutter:
//   apps/erp/lib/features/inventory/presentation/hub/{warehouse_hub_page, warehouse_area_page, warehouse_entries}.dart
// Route /warehouse và /warehouse/area/:id nằm trong nhánh "Thêm" của ErpTabScaffold → iPhone có thanh dưới, web có thanh bên.
// VPageScaffold: thân trong cột 720 (web) canh giữa; web không có nút ← (leading null, showBackButton false).
import { appBar, banner, button, esc, icon, invEmpty, invLoading, listRow, quickAction, scaffold, searchBar, section } from './ds.js';
import { HUB, hubProblems } from './data.js';

export const AREAS = [
  { id: 'inventory', title: 'Tồn kho', subtitle: 'Số lượng, khả dụng, lô và tình trạng hàng', icon: 'warehouse' },
  { id: 'movement', title: 'Nhập, xuất & hoàn trả', subtitle: 'Hàng đi vào, đi ra và quay lại kho', icon: 'box' },
  { id: 'control', title: 'Kiểm kê & xử lý', subtitle: 'Kiểm tra thực tế, sai lệch và trường hợp bất thường', icon: 'listCheck' },
  { id: 'valuation', title: 'Giá trị kho', subtitle: 'Giá nhập, chi phí mua và giá vốn', icon: 'coins', ownerOnly: true },
  { id: 'history', title: 'Báo cáo & lịch sử', subtitle: 'Thẻ kho, biến động và số liệu tra cứu', icon: 'history' },
  { id: 'setup', title: 'Thiết lập kho', subtitle: 'Các việc thiết lập ít dùng', icon: 'inbox' },
];

/** warehouseAreaEntries (route != null). ownerOnly lọc ở trang khu vực. */
export const ENTRIES = {
  inventory: [{ title: 'Tồn kho & khả dụng', subtitle: 'Tra cứu sản phẩm, số lượng, lô và khả dụng', icon: 'warehouse' }],
  movement: [{ title: 'Nhận hàng', subtitle: 'Nhận hàng theo chứng từ nhà cung cấp', icon: 'cloudUpload' }],
  control: [{ title: 'Kiểm kê kho', subtitle: 'Đếm, rà soát và xử lý chênh lệch', icon: 'listCheck' }],
  valuation: [
    { title: 'Chương trình nhà cung cấp', subtitle: 'Ưu đãi giảm giá, hàng tặng, chiết khấu đạt mốc', icon: 'coins' },
    { title: 'Giá vốn', subtitle: 'Tính, rà soát và công bố giá vốn', icon: 'coins', ownerOnly: true },
  ],
  history: [
    { title: 'Báo cáo tồn & thẻ kho', subtitle: 'Xem tồn tại thời điểm và lịch sử biến động', icon: 'history' },
    { title: 'Lãi gộp', subtitle: 'Doanh thu, giá vốn và lãi theo kỳ', icon: 'coins', ownerOnly: true },
    { title: 'Nhập hàng theo NCC', subtitle: 'Tiền mua, hàng tặng và giá gốc theo nhà cung cấp', icon: 'cloudUpload', ownerOnly: true },
  ],
  setup: [{ title: 'Chính sách tồn & cận hạn', subtitle: 'Thiết lập ngưỡng tồn và chính sách cảnh báo', icon: 'shield' }],
};

const QUICK = [['Nhận hàng', 'cloudUpload'], ['Kiểm kê', 'listCheck'], ['Tra cứu tồn', 'search']];

/** _buildCountBadge: pill #F1F3F4, tối thiểu 24, đệm 8 / 2, chữ 12 w700 #202124 số đều. */
const countBadge = (n) => `<span class="t7-count">${n}</span>`;

const backBtn = (label = 'Quay lại') => `<button type="button" class="t7-appbar__back" aria-label="${esc(label)}">${icon('arrowLeft')}</button>`;

function hubBody(state, wide) {
  if (state === 'loading') return `<div class="t7-scroll t7-pad16">${invLoading(['search', 'card', 'row', 'row'])}</div>`;
  if (state === 'error') return `<div class="t7-scroll t7-pad16 t7-vcenter">${invEmpty({ title: 'Chưa tải được Kho', desc: 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', action: 'Thử lại', fill: false })}</div>`;
  const activated = state !== 'not-activated';
  const isOwner = state !== 'staff';
  const problems = activated ? hubProblems() : null;

  const sb = searchBar({ hint: 'Tìm sản phẩm, SKU hoặc quét mã' });
  const search = wide ? `<div class="t7-maxw720">${sb}</div>` : sb;
  const bannerHtml = activated ? '' : banner('info', 'Kho chưa có hàng', 'Tạo phiếu nhận đầu tiên để bắt đầu theo dõi tồn kho và biến động.', { footer: button('Lập phiếu nhận') });
  const quick = `<div class="t7-quick${wide ? ' t7-quick--web' : ''}">${QUICK.map(([l, ic]) => quickAction(l, ic)).join('')}</div>`;

  const rows = [];
  if (activated && problems) rows.push(listRow({ title: 'Tồn kho cần chú ý', subtitle: problems.text, lead: 'shield', circle: { bg: '#FFF7E6', fg: '#E37400' }, trailing: countBadge(problems.count), asCard: true }));
  if (activated && HUB.openStocktakes > 0) rows.push(listRow({ title: 'Kiểm kê đang dở', subtitle: `${HUB.openStocktakes} phiên chưa ghi nhận`, lead: 'listCheck', trailing: countBadge(HUB.openStocktakes), asCard: true }));
  if (activated && isOwner && HUB.programsReached > 0) rows.push(listRow({ title: 'Chương trình đạt mốc', subtitle: `${HUB.programsReached} chương trình nhà cung cấp đạt mốc chờ ghi nhận chiết khấu`, lead: 'coins', trailing: countBadge(HUB.programsReached), asCard: true }));
  if (activated && isOwner && HUB.costPeriodToClose) rows.push(listRow({ title: `Kỳ ${HUB.costPeriodToClose} chưa chốt giá vốn`, subtitle: 'Tháng đã kết thúc, cần chốt giá vốn', lead: 'coins', asCard: true }));
  if (activated && isOwner && HUB.costRunsPending > 0) rows.push(listRow({ title: 'Lần tính giá vốn chờ công bố', subtitle: `${HUB.costRunsPending} lần tính đã tính, chờ công bố`, lead: 'coins', trailing: countBadge(HUB.costRunsPending), asCard: true }));
  const attention = rows.length ? section('Cần chú ý', `<div class="t7-stack12">${rows.join('')}</div>`) : '';

  const areas = AREAS.filter((a) => isOwner || !a.ownerOnly);
  const management = section('Quản lý kho', `<div class="t7-stack12">${areas.map((a) => listRow({ title: a.title, subtitle: a.subtitle, lead: a.icon, bare: true, asCard: true })).join('')}</div>`);

  if (wide) {
    return `<div class="t7-scroll t7-pad16"><div class="t7-stack16">${search}${quick}
      <div class="t7-hubcols"><div class="t7-stack16">${bannerHtml}${attention}</div><div class="t7-stack16">${management}</div></div></div></div>`;
  }
  return `<div class="t7-scroll t7-pad16"><div class="t7-stack16">${search}${bannerHtml}${quick}${attention}${management}</div></div>`;
}

/** SCR-090. state: loaded | not-activated | staff | loading | error */
export function hubPage(state, v) {
  const wide = v.width >= 1024;
  return scaffold({
    appbar: appBar('Kho', { leading: wide ? '' : backBtn() }),
    body: hubBody(state, wide),
    placeWidth: wide ? Math.min(1120, v.width - 84) : v.width,
    windowWidth: v.width,
  });
}

/** SCR-091…096. area: id khu; staff → lọc mục ownerOnly. */
export function areaPage(areaId, v, { staff = false } = {}) {
  const area = AREAS.find((a) => a.id === areaId);
  const entries = ENTRIES[areaId].filter((e) => !staff || !e.ownerOnly);
  const body = `<div class="t7-scroll t7-pad16"><section class="t7-section">${entries.map((e) => listRow({ title: e.title, subtitle: e.subtitle, lead: e.icon })).join('')}</section></div>`;
  return scaffold({
    appbar: appBar(area.title, { leading: backBtn() }),
    body,
    placeWidth: v.width >= 1024 ? v.width - 84 : v.width,
    windowWidth: v.width,
  });
}
