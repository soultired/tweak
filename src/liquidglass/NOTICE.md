# Ghi công

Liquid Glass ở đây là bản rút gọn từ **LiquidAss** (Liquid (Gl)ass) của **dylv**
(https://github.com/winaviation-tweaks/liquidass), giữ nguyên giấy phép
**Creative Commons Attribution-NonCommercial 4.0 (CC BY-NC 4.0)**, xem file `LICENSE`
và https://creativecommons.org/licenses/by-nc/4.0/. Chỉ dùng phi thương mại.

## Đã thay đổi so với bản gốc
- Chỉ build cho iOS 16 (arm64), gói rootless và rootful. Bỏ arm64e, roothide và bản giả lập.
- Bỏ Remove Widget Background (OwnGoal Studio), giao diện cài đặt tự vẽ, font đi kèm,
  các ngôn ngữ khác, nhập/xuất cấu hình, gói chẩn đoán và các liên kết quyên góp.
- Cài đặt thay bằng một trang đơn giản bằng tiếng Việt (PreferenceLoader).
- Mặc định giữ như bản gốc (chỉ biểu tượng ứng dụng tắt sẵn). Phông đồng hồ cao kiểu iOS 26 (SF Adaptive Soft Numeric, của Apple) được giữ lại
  và bật sẵn; phông tuỳ chỉnh của bàn phím tắt vì đã bỏ file font.
- Đổi tên gói và các định danh nội bộ thành `aleoo.liquidglass`.
