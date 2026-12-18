# aleoo

Repo tweak cho **iPhone 8, iOS 16.7.16, jailbreak bằng palera1n** (gói rootless là chính, có thêm rootful).

Địa chỉ repo: `https://soultired.github.io/tweak/`

Mở trang trên bằng iPhone rồi bấm vào Sileo hoặc Zebra để tự thêm repo. Hoặc thêm tay địa chỉ trên vào app quản lý gói.

## Gói trong repo

| Gói | ID (rootless / rootful) | Làm gì |
| --- | --- | --- |
| Đa Nhiệm | `aleoo.danhiem-rootless` / `-rootful` | Thanh Home và thao tác vuốt kiểu iPhone X, có trang cài đặt riêng |
| DoiTenMay | `aleoo.doitenmay-rootless` / `-rootful` | Đổi dòng Tên kiểu máy trong Cài đặt → Giới thiệu thành iPhone 16 Pro Max |
| Liquid Glass | `aleoo.liquidglass-rootless` / `-rootful` | Hiệu ứng kính lỏng cho Dock, thư mục, menu, thông báo, màn hình khoá |

Ghi chú:
- Liquid Glass và bản rootful của các gói chưa được thử trên máy thật.
- Liquid Glass giữ mặc định như bản gốc (bàn phím, thanh tab, công tắc đều bật). Máy giật thì tắt bớt ở Cài đặt → Liquid Glass.
- Cài bản mới của một gói sẽ tự gỡ bản cũ có ID cũ (`Replaces` và `Conflicts`).

## Cấu trúc thư mục

```
docs/                 GitHub Pages: Packages, Release, debs/, depictions/, index.html
src/aleoo/            Đa Nhiệm (build bằng clang và ld64.lld, không dùng Theos)
src/doitenmay/        DoiTenMay (Theos)
src/liquidglass/      Liquid Glass (Theos), có LICENSE và NOTICE.md
scripts/update_repo.py  Tạo Packages, Release, depiction từ các file .deb và catalog.json
catalog.json          Mô tả từng gói (tên, tác giả, ID, mô tả) cho depiction
.github/workflows/release.yml   Build và phát hành
```

## Phát hành bằng GitHub Actions

1. Bật Pages: Settings → Pages → branch `main`, thư mục `/docs`.
2. Vào tab Actions → **Release** → Run workflow, nhập version của **Đa Nhiệm** (ví dụ `1.0.6`).
3. Workflow build Đa Nhiệm, DoiTenMay và Liquid Glass (cả rootless và rootful), cập nhật `docs/`, commit, rồi tạo GitHub Release đính kèm các file .deb.

Version của DoiTenMay và Liquid Glass lấy trong file `control` của từng gói (`src/doitenmay/control`, `src/liquidglass/control`). Sửa mã hai gói này thì nhớ tăng số đó trước khi chạy Release.

## Build trên máy

Cần Theos (có SDK `iPhoneOS16.5.sdk` và toolchain iOS) cho DoiTenMay và Liquid Glass:

```bash
export THEOS=~/theos
bash src/doitenmay/build.sh
bash src/liquidglass/build.sh
```

Đa Nhiệm cần `clang`, `ld64.lld` và `ldid`:

```bash
export XUI_LDID=/đường/dẫn/tới/ldid
bash src/aleoo/build.sh && python3 src/aleoo/package.py
XUI_SCHEME=rootful bash src/aleoo/build.sh && python3 src/aleoo/package.py --rootful
```

Các file .deb nằm trong `build/`. Sau đó cập nhật repo:

```bash
python3 scripts/update_repo.py --packages build
```

## Giấy phép và ghi công

Liquid Glass dựa trên **LiquidAss** của dylv (https://github.com/winaviation-tweaks/liquidass), giấy phép **CC BY-NC 4.0**, chỉ dùng phi thương mại. Xem `src/liquidglass/LICENSE` và `src/liquidglass/NOTICE.md` để biết đã thay đổi những gì.
