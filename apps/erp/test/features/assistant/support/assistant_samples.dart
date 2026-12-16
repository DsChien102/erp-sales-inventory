import 'package:erp/features/assistant/data.dart';

const sampleMsgNgoaiPhamVi =
    'Mình chỉ trả lời được câu hỏi về số liệu cửa hàng như doanh thu, tồn kho, đơn hàng. Bạn thử hỏi "Hôm nay bán được bao nhiêu?" hoặc "Hàng nào sắp hết?" nhé.';
const sampleMsgChuaHoTro = 'Mình chưa hỗ trợ câu này.';
const sampleMsgTuChoi = 'Mình chỉ xem được, không sửa hay xoá.';
const sampleMsgKhongQuyen = 'Bạn không có quyền xem số liệu này. Hãy nhờ chủ cửa hàng.';
const sampleMsgHetLuot = 'Cửa hàng đã dùng hết 100 câu hỏi hôm nay. Mai bạn quay lại nhé.';
const sampleMsgBan = 'Trợ lý đang bận, thử lại sau ít phút.';
const sampleMsgCham = 'Trợ lý phản hồi chậm, bạn thử lại nhé.';
const sampleMsgLoi = 'Có lỗi khi trả lời. Bạn thử lại nhé.';
const sampleMsgQuaPhucTap = 'Câu này phức tạp quá, bạn hỏi tách ra nhé.';

OpenTarget _sp(String id) => OpenTarget(loai: 'san_pham', id: id);

const forecastBlock = TableBlock(
  title: 'Dự báo nhập hàng',
  columns: [
    TableColumn(key: 'san_pham', name: 'Sản phẩm', kind: ColumnKind.chu),
    TableColumn(key: 'ton', name: 'Tồn', kind: ColumnKind.so),
    TableColumn(key: 'ban_moi_ngay', name: 'Bán/ngày', kind: ColumnKind.so),
    TableColumn(key: 'con_ban_ngay', name: 'Còn bán (ngày)', kind: ColumnKind.so),
    TableColumn(key: 'nen_nhap', name: 'Nên nhập', kind: ColumnKind.so),
  ],
  rows: [
    TableRow(
      cells: {'san_pham': 'Sữa tươi Vinamilk hộp 1L', 'ton': 12, 'ban_moi_ngay': 6.4, 'con_ban_ngay': 1.9, 'nen_nhap': 78},
      open: OpenTarget(loai: 'san_pham', id: 'p-01'),
    ),
    TableRow(
      cells: {'san_pham': 'Mì Hảo Hảo tôm chua cay gói 75g', 'ton': 40, 'ban_moi_ngay': 15.25, 'con_ban_ngay': 2.6, 'nen_nhap': 170},
      open: OpenTarget(loai: 'san_pham', id: 'p-02'),
    ),
    TableRow(
      cells: {'san_pham': 'Nước mắm Nam Ngư chai 500ml', 'ton': 5, 'ban_moi_ngay': 1.3, 'con_ban_ngay': 3.8, 'nen_nhap': 15},
      open: OpenTarget(loai: 'san_pham', id: 'p-03'),
    ),
    TableRow(
      cells: {'san_pham': 'Dầu ăn Neptune 1L', 'ton': 8, 'ban_moi_ngay': 1.8, 'con_ban_ngay': 4.4, 'nen_nhap': 14},
      open: OpenTarget(loai: 'san_pham', id: 'p-04'),
    ),
    TableRow(
      cells: {'san_pham': 'Bánh quy Cosy 336g', 'ton': 3, 'ban_moi_ngay': 0.6, 'con_ban_ngay': 5, 'nen_nhap': null},
      open: OpenTarget(loai: 'san_pham', id: 'p-05'),
    ),
  ],
);

const top5Block = TableBlock(
  title: 'Doanh thu theo sản phẩm',
  columns: [
    TableColumn(key: 'nhom', name: 'Nhóm', kind: ColumnKind.chu),
    TableColumn(key: 'gia_tri', name: 'Doanh thu', kind: ColumnKind.tien),
  ],
  rows: [
    TableRow(cells: {'nhom': 'Sữa tươi Vinamilk hộp 1L', 'gia_tri': 18720000}, open: OpenTarget(loai: 'san_pham', id: 'p-01')),
    TableRow(cells: {'nhom': 'Bia Tiger lon 330ml (thùng 24)', 'gia_tri': 15360000}, open: OpenTarget(loai: 'san_pham', id: 'p-06')),
    TableRow(cells: {'nhom': 'Mì Hảo Hảo tôm chua cay gói 75g', 'gia_tri': 6842500}, open: OpenTarget(loai: 'san_pham', id: 'p-02')),
    TableRow(cells: {'nhom': 'Gạo ST25 túi 5kg', 'gia_tri': 5950000}, open: OpenTarget(loai: 'san_pham', id: 'p-07')),
    TableRow(cells: {'nhom': 'Dầu ăn Neptune 1L', 'gia_tri': 3115000}, open: OpenTarget(loai: 'san_pham', id: 'p-04')),
  ],
);

const ordersBlock = TableBlock(
  title: 'Đơn bán',
  columns: [
    TableColumn(key: 'ma', name: 'Mã đơn', kind: ColumnKind.chu),
    TableColumn(key: 'khach', name: 'Khách', kind: ColumnKind.chu),
    TableColumn(key: 'tong_tien', name: 'Tổng tiền', kind: ColumnKind.tien),
    TableColumn(key: 'ngay', name: 'Ngày', kind: ColumnKind.ngay),
  ],
  rows: [
    TableRow(
      cells: {'ma': 'DH-000131', 'khach': 'Công ty TNHH Thực phẩm An Phát', 'tong_tien': 4250000, 'ngay': '2026-11-22T09:12:00+07:00'},
      open: OpenTarget(loai: 'don_ban', id: 'o-131'),
    ),
    TableRow(
      cells: {'ma': 'DH-000130', 'khach': null, 'tong_tien': 186000, 'ngay': '2026-11-22T08:47:00+07:00'},
      open: OpenTarget(loai: 'don_ban', id: 'o-130'),
    ),
    TableRow(
      cells: {'ma': 'DH-000129', 'khach': 'Nguyễn Thị Lan', 'tong_tien': 1245000, 'ngay': '2026-11-21T17:30:00+07:00'},
      open: OpenTarget(loai: 'don_ban', id: 'o-129'),
    ),
  ],
);

const stockBlock = TableBlock(
  title: 'Tồn kho',
  columns: [
    TableColumn(key: 'san_pham', name: 'Sản phẩm', kind: ColumnKind.chu),
    TableColumn(key: 'ton', name: 'Tồn', kind: ColumnKind.so),
    TableColumn(key: 'dvt', name: 'ĐVT', kind: ColumnKind.chu),
  ],
  rows: [
    TableRow(cells: {'san_pham': 'Sữa tươi Vinamilk hộp 1L', 'ton': 12, 'dvt': 'Hộp'}, open: OpenTarget(loai: 'san_pham', id: 'p-01')),
    TableRow(cells: {'san_pham': 'Sữa tươi Vinamilk hộp 180ml (lốc 4)', 'ton': 36.5, 'dvt': 'Lốc'}, open: OpenTarget(loai: 'san_pham', id: 'p-08')),
    TableRow(cells: {'san_pham': 'Sữa đặc Ông Thọ lon 380g', 'ton': 0, 'dvt': 'Lon'}),
  ],
);

const sampleQRevenue = 'Hôm nay bán được bao nhiêu?';
const sampleQForecast = 'Hàng nào sắp hết, nên nhập bao nhiêu?';
const sampleQHowTo = 'Làm sao tạo phiếu nhập?';
const sampleQTop5 = '5 mặt hàng bán chạy tháng này?';

AssistantReply _reply(
  AssistantStatus status,
  String text, {
  List<TableBlock> blocks = const [],
  int? remaining = 87,
}) => AssistantReply(status: status, text: text, blocks: blocks, remaining: remaining);

final sampleRRevenue = _reply(
  AssistantStatus.ok,
  'Hôm nay (22/11) cửa hàng bán được 8.420.000đ từ 23 đơn, trung bình 366.087đ mỗi đơn.',
);
final sampleRForecast = _reply(
  AssistantStatus.ok,
  'Có 5 mặt hàng sẽ hết trong khoảng 5 ngày tới theo tốc độ bán 8 tuần gần nhất. Sữa tươi hộp 1L và mì Hảo Hảo cần nhập trước, chỉ còn khoảng 2–3 ngày hàng.',
  blocks: const [forecastBlock],
);
final sampleRTop5 = _reply(
  AssistantStatus.ok,
  'Tháng 11 đến nay, sữa tươi hộp 1L dẫn đầu doanh thu, tiếp theo là bia Tiger thùng 24.',
  blocks: const [top5Block],
);
final sampleROrders = _reply(
  AssistantStatus.ok,
  'Có 3 đơn gần nhất từ hôm qua đến nay.',
  blocks: const [ordersBlock],
);
final sampleRStock = _reply(
  AssistantStatus.ok,
  'Sữa đặc Ông Thọ đã hết hàng; hai loại sữa tươi còn hàng.',
  blocks: const [stockBlock],
);
final sampleRTwoTables = _reply(
  AssistantStatus.ok,
  'Sữa tươi hộp 1L đang bán chạy nhất tháng nhưng chỉ còn khoảng 2 ngày hàng.',
  blocks: const [top5Block, forecastBlock],
);
final sampleREmptyTable = _reply(
  AssistantStatus.ok,
  'Chưa có hàng nào cần nhập thêm.',
  blocks: [TableBlock(title: forecastBlock.title, columns: forecastBlock.columns, rows: const [])],
);
final sampleRChat = _reply(
  AssistantStatus.troChuyen,
  'Không có gì! Bạn cần xem thêm số liệu nào cứ hỏi mình nhé.',
);
final sampleROutOfScope = _reply(AssistantStatus.ngoaiPhamVi, sampleMsgNgoaiPhamVi);
final sampleRUnsupported = _reply(AssistantStatus.chuaHoTro, sampleMsgChuaHoTro);
final sampleRRefuse = _reply(AssistantStatus.tuChoi, sampleMsgTuChoi);
final sampleRNoPermission = _reply(AssistantStatus.khongQuyen, sampleMsgKhongQuyen);
final sampleRBusy = _reply(AssistantStatus.ban, sampleMsgBan, remaining: null);
final sampleRSlow = _reply(AssistantStatus.loi, sampleMsgCham, remaining: null);
final sampleRBackendError = _reply(AssistantStatus.loi, sampleMsgLoi, remaining: null);
final sampleRTooComplex = _reply(AssistantStatus.ok, sampleMsgQuaPhucTap);
final sampleRRevenueLow = _reply(
  AssistantStatus.ok,
  'Hôm nay (22/11) cửa hàng bán được 8.420.000đ từ 23 đơn, trung bình 366.087đ mỗi đơn.',
  remaining: 3,
);
final sampleRLimit = _reply(AssistantStatus.hetLuot, sampleMsgHetLuot, remaining: 0);

// Reference _sp so lint doesn't flag unused helper if we want to use it later.
OpenTarget sampleProductTarget(String id) => _sp(id);
