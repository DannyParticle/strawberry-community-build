# 第三方组件许可证清单

Strawberry 本体为 **GPL-3.0-or-later**。本构建链接/捆绑的第三方组件如下，
许可证信息来自 MSYS2 打包元数据（`.PKGINFO`）与各上游项目。

## 动态链接（LGPL 组件保留版权声明即可）

| 组件 | 版本 | 许可证 |
|---|---|---|
| Qt 6 | 6.12.1 | LGPL-3.0-only WITH Qt-GPL-exception-1.0 |
| GStreamer | 1.28.9 | LGPL-2.1-or-later |
| gst-plugins-base / -good / -ugly | 1.28.9 | LGPL-2.1-or-later |
| TagLib | 2.3.2 | LGPL-2.1-or-later AND MPL-1.1 |
| GLib2 / GDK-PixBuf / libsoup3 | | LGPL-2.1-or-later |
| Chromaprint | 1.6.2 | LGPL |
| mpg123 / LAME / twolame / libcaca | | LGPL |
| libshout / libsndfile / libproxy | | LGPL-2.x |

## 宽松许可

| 组件 | 版本 | 许可证 |
|---|---|---|
| SQLite | 3.54.1 | Public Domain |
| OpenSSL | 4.1.1 | Apache-2.0 |
| ICU | 78.3 | ICU License |
| Boost | 1.92.0 | BSL-1.0 |
| libebur128 / KDSingleApplication | | MIT |
| libxml2 / duktape | | MIT |
| uchardet | 0.0.8 | MPL-1.1 |
| sparsehash | 2.0.4 | BSD |
| zlib / pcre2 | | Zlib / BSD-3-Clause |
| libvpx / speex / speexdsp / wavpack | | BSD / BSD-3-Clause |
| opencore-amr | | Apache |

## GPL / 需要注意

| 组件 | 版本 | 许可证 | 备注 |
|---|---|---|---|
| Strawberry | 1.2.31 | **GPL-3.0-or-later** | 本体 |
| strawberry-lyrics（歌词插件） | 1.0.0 | **GPL-3.0-or-later** | 独立 zip 分发，未打包进主安装包 |
| FFTW | 3.3.11 | GPL-2.0-or-later | 可用于 GPL-3 组合 |
| libcdio | 2.4.0 | GPL-3.0-or-later | |
| FLAC | 1.5.0 | BSD-3-Clause AND GPL-2.0-or-later | |
| libdvdcss / libdvdread / libmpeg2 | | GPL-2.0-or-later | |
| **a52dec** | 0.7.4 | **GPL-2.0-only** | ⚠️ **与 GPL-3.0 不兼容**。提供 AC3 解码（`libgsta52dec.dll`）。公开分发时建议剔除该插件 |
| **libx264** | 0.165 | **custom** | ⚠️ x264 为 GPL-2+ / 商业双重授权，MSYS2 标为 custom。公开分发前请自行核实条款 |
| **getopt-win32** | nanoporetech | **LGPL-3.0** | 已按其要求编译为 `libgetopt.dll`（静态链接违反 LGPL，故用 DLL） |

## 内置字体

| 字体 | 许可证 |
|---|---|
| 霞鹜文楷（LXGW WenKai） | SIL OFL 1.1 |
| MiSans | MiSans 字体许可（小米，免费商用） |
| HarmonyOS Sans SC | HarmonyOS Sans 免费字体许可（华为） |
| Ubuntu / Ubuntu Mono | Ubuntu Font Licence 1.0 |

---

**再分发提醒**：分发二进制时须按 GPLv3 §6 同时提供对应源代码。
涉及 GPL-2.0-only 组件（a52dec）的组合存在协议冲突，公开发布前请移除或咨询法律意见。
