# OrangeFox Recovery for iQOO Z8 (PD2314)

> ⚠️ **本仓库因云编译需要公开。当前处于移植调试期，产物未经真机测试，请勿直接刷入使用。**
> This repo is public because cloud CI requires it. The recovery images produced here are **untested** — do NOT flash them.

Unofficial OrangeFox (fox_12.1) device tree for **iQOO Z8**, built via
[ymdzq/OrangeFox-Action-Builder](https://github.com/ymdzq/OrangeFox-Action-Builder).

## 设备事实（均来自官方 OTA 实测解包）

| 项 | 值 |
|---|---|
| 平台 | MT6895 代码树（Dimensity 8200），A/B，无独立 recovery 分区 |
| recovery | 在 `vendor_boot`（hdr v4，ramdisk = lz4_legacy） |
| kernel | 5.10 GKI，gzip，hdr v4，base 0x40000000，pagesize 4096 |
| data | f2fs，FBE v2 `aes-256-xts:aes-256-cts:v2+inlinecrypt_optimized`，key 在 `/metadata/vold/metadata_encryption` |
| TEE | **Trustonic Kinibi** → recovery 内 **无法解密 data**（`OF_SKIP_FBE_DECRYPTION=1` 已设置） |
| 动态分区 | system / system_ext / product / vendor / vendor_dlkm / odm / odm_dlkm，erofs |

## 编译（GitHub Actions）

1. Fork [ymdzq/OrangeFox-Action-Builder](https://github.com/ymdzq/OrangeFox-Action-Builder)
2. Run workflow，参数填：
   - `MANIFEST_BRANCH`: `12.1`
   - `DEVICE_TREE`: 本仓库地址
   - `DEVICE_TREE_BRANCH`: `main`
   - `DEVICE_PATH`: `device/vivo/z8`
   - `DEVICE_NAME`: `z8`
   - `BUILD_TARGET`: `vendorboot`
3. 产物在 Release：`OrangeFox*.zip` + `*.img`

## 刷入

```
fastboot flash vendor_boot OrangeFox-z8.img
fastboot reboot recovery   # 或组合键进 recovery
```

需要已解锁 bootloader（本机走免解 LK patch 路线）。AVB 用 `FOX_PATCH_VBMETA_FLAG=1` 修补 + LK 侧 anchor 处理。

## 已知限制

- **data 解密不可用**（Trustonic TEE，无解）。可挂载元数据、刷机、fastbootd；data 内容不可读。
- super 分区大小 10737418240 与 dtbo 8388608 为占位值，待真机 GPT 校验（`fastboot getvar` / on-device `ls -l /dev/block/by-name`）。
- 触屏依赖 stock 模块 + `touch_firmwares_recovery.bin`，首刷后需实测。

## 结构

- `prebuilt/kernel|dtb|dtbo.img` — 从官方 boot.img / vendor_boot.img / dtbo 分区解出
- `prebuilt/modules/*` — stock vendor_boot ramdisk 的 5.10-gki recovery 模块 + `modules.load.recovery`
- `recovery/root/` — stock 的 `init.recovery.*.rc`、触屏固件、fstab
- `vendorsetup.sh` — Fox 变量（跳过 FBE 解密、UI 适配 2400x1080 挖孔、lz4 压缩）
