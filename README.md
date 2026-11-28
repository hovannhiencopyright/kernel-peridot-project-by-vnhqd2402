# vnhqd2402 kernel — POCO F6 / Redmi Turbo 3 (peridot), ACK 6.1.175 + BakaSU

Android Common Kernel `android14-6.1-lts` **6.1.175** với **BakaSU** tích hợp
(Tracepoint Syscall Redirect hook). **Không có SUSFS trong kernel** — SUSFS dùng dạng LKM nạp sau khi boot.

> Chưa được test trên máy bởi tác giả. Luôn giữ bản backup và một kernel boot được.

## Khác gì so với bản 6.1.138 cũ

- ACK nâng lên 6.1.175 (khớp ROM của bạn). Workflow tự tìm commit mới nhất của nhánh `android14-6.1-lts` có `SUBLEVEL = 175` (tìm nhị phân), rồi kiểm tra `VERSION.PATCHLEVEL.SUBLEVEL` = 6.1.175. Có thể ép commit bằng input `ack_commit`.
  Lưu ý: hash `a3b9c44908dd` trong chuỗi version của kernel Theettam là của ACK **6.1.118**, không phải 6.1.175, nên không dùng làm commit nguồn.
- Config gốc lấy từ `.config` nhúng trong kernel Theettam 2.4 (6.1.175-android14-11-ga3b9c44908dd-ab13320413), file `config/theettam-6.1.175.config`.
  Workflow xoá các option KernelSU / SUSFS / `UNAME_OVERRIDE`, rồi thêm BakaSU. Option của patch không có trong ACK (ví dụ `KPROFILES`) sẽ tự bị `olddefconfig` bỏ.
- Giữ `LTO_NONE` như kernel gốc và giữ nguyên `CONFIG_LOCALVERSION` (`-android14-11-ga3b9c44908dd-ab13320413`) để module vendor_dlkm còn nạp được (vermagic).
  Nghĩa là `uname -r` sẽ giống kernel gốc, không có tên riêng.
- Workflow so sánh các option liên quan ABI (SMP, PREEMPT, MODVERSIONS, CFI_CLANG, SHADOW_CALL_STACK, LTO...) với config gốc; lệch là fail.
- BakaSU mặc định ghim commit `4ca505a878d9a3d9584417ef6b7fa443f2e516d5` (khớp BakaSU Manager v4.2.0-rc3 build 35287, ksud báo `4.2.0-rc3-116-g4ca505a8`). App manager phải **cùng phiên bản** với commit này; có thể đổi bằng input `bakasu_commit`.
- `anykernel.sh`: `do.devicecheck=0` (ROM port ColorOS có thể báo tên máy khác).

## Build

1. Tạo repo GitHub mới, upload toàn bộ thư mục này (giữ đường dẫn `.github/workflows/build.yml` và `config/`).
2. **Actions → "Build vnhqd2402 kernel (peridot, ACK 6.1.175 + BakaSU)" → Run workflow** (30–90 phút).
3. Tải artifact `vnhqd2402-peridot-<date>`: `*.zip` (AnyKernel3), `Image`, `config-*`, `build.log`, `SHA256SUMS`.

Nếu fail, mở log của step lỗi (hoặc `build.log`). Các lỗi hay gặp:
- `ACK source is ..., expected 6.1.175` → nhánh chưa có / đã bỏ 6.1.175; điền commit ACK cần dùng vào input `ack_commit`.
- `config drift on ...` → cấu hình ABI lệch kernel gốc, không flash bản đó.
- Cảnh báo `no CONFIG_KSU_*HOOK*=y` → tên symbol hook của BakaSU ở commit này khác; kiểm tra `config-*`.

## Thử SUSFS LKM trước khi flash (an toàn)

Trên kernel Theettam đang dùng (đã có SUSFS tích hợp) thì **không** nạp LKM. Với kernel này (không SUSFS):

1. Flash kernel, boot, cài app BakaSU Manager đúng phiên bản.
2. Chọn file `.ko` đúng với kernel android14-6.1 trong releases của dự án `inforcqb/susfs4ksu-lkm`, hoặc dùng gói module KernelSU kèm theo (tự chọn `.ko` theo `/proc/sys/kernel/osrelease`).
3. Nạp bằng `ksud insmod <file>.ko` (hoặc flash gói module rồi reboot). Kiểm tra bằng probe của manager, không dùng `lsmod` (SUSFS có thể ẩn module).
4. Không nạp LKM khi kernel đã có SUSFS tích hợp.

## Flash

Backup `boot`, `init_boot`, `vendor_boot` của slot đang dùng, ví dụ (root shell):

```
dd if=/dev/block/by-name/boot$(getprop ro.boot.slot_suffix) of=/sdcard/boot_backup.img
dd if=/dev/block/by-name/init_boot$(getprop ro.boot.slot_suffix) of=/sdcard/init_boot_backup.img
dd if=/dev/block/by-name/vendor_boot$(getprop ro.boot.slot_suffix) of=/sdcard/vendor_boot_backup.img
```

Flash zip bằng Kernel Flasher / Franco Kernel Manager / recovery. Hoặc qua fastboot:
`python scripts/repack_boot.py stock_boot.img Image new_boot.img` rồi `fastboot flash boot new_boot.img`
(`stock_boot.img` phải là boot header v4, `ramdisk_size=0`). Kernel không có chữ ký AVB: bootloader phải đã mở khóa.

Rollback: `fastboot flash boot boot_backup.img`.

## Kiểm tra sau khi boot

```
uname -r
dmesg | grep -i -E "kernelsu|bakasu"
dmesg | grep -c "disagrees about"
```

Test âm thanh (loa, tai nghe, Bluetooth, cuộc gọi) trước khi tin dùng.

## License

GPL-2.0. Xem `NOTICE`.
