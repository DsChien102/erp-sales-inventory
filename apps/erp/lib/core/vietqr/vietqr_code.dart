import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Ô mã QR nền trắng, luôn đen trên trắng để máy quét đọc được ở mọi giao diện.
class VietQrCode extends StatelessWidget {
  const VietQrCode({super.key, required this.payload, required this.size, this.borderColor});

  final String payload;
  final double size;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: borderColor == null ? null : Border.all(color: borderColor!),
      ),
      child: QrImageView(
        data: payload,
        padding: EdgeInsets.all(size * 0.06),
        semanticsLabel: 'Mã QR chuyển khoản',
      ),
    );
  }
}
