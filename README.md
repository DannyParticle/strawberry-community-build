**简体中文** | [English](README.en.md)

# Strawberry Music Player — 社区构建版（Windows）

> **⚠️ 这是非官方社区构建，与 Strawberry 官方、作者 Jonas Kvinge 无关。**
> 上游项目：<https://github.com/strawberrymusicplayer/strawberry> · 官网：<https://www.strawberrymusicplayer.org/>

> **🤖 本项目的构建、排错与文档由 AI 辅助完成**，使用的工具为
> **MiMo**（小米大模型团队）与 **DeepSeek Harness**（智能体运行时）。
> 人工负责提出需求、核验结果与最终决策。详见[致谢与声明](#致谢与声明)。

Strawberry 是一款面向音乐收藏者与发烧友的开源音乐播放器和曲库管理器，C++ / Qt 6 / GStreamer 编写，GPL-3.0-or-later 授权。

本仓库提供在 Windows 上**从源码自行编译**的 1.2.31 版本，并附带若干本地化改进（见[相对上游的改动](#相对上游的改动)）。

---

## 下载

| 文件 | 说明 |
|---|---|
| `StrawberrySetup-1.2.31-win64.exe` | **安装版** —— 装到用户目录，带开始菜单/桌面快捷方式和卸载器，**不需要管理员权限** |
| `Strawberry-1.2.31-win64-portable.zip` | **绿色版** —— 解压即用，不做任何系统改动 |

两个包都包含完整的运行时（Qt6、GStreamer 及解码插件）、中文界面翻译，以及内置字体。

> **插件单独分发**，不在上述包内。插件开发材料见 [strawberry-plugin-sdk](https://github.com/DannyParticle/strawberry-plugin-sdk)。

## 更新记录

### build 4（2026-12-11）

- **插件接口升到 v2**：`StrawberryPluginHost` 在**类末尾追加** 14 个虚函数——播放/暂停/上一首/下一首、音量与静音的读写、播放队列的读取与按行播放，`api_version()` 返回 `2`。已有的虚函数一个都没动，所以**为 build 3 编译的插件原样继续工作**（含歌词插件）。细节与 ABI 承诺见[插件](#插件)
- **修复 `DataDirectory()`**：原来返回 `AppData\Roaming\...`，但主程序自己的数据库、专辑封面、GIO 缓存都在 `AppData\LocalLow\...`。插件按文档把数据存进去，会落在一个主程序根本不看的目录里。现在两者一致
- **源码补丁修好了**：仓库里的 `patches/strawberry-1.2.31-community.patch` 一直是 CRLF 而源文件是 LF，`git apply` 时 24 个文件**全部失败**——也就是说在 build 4 之前，**没人能照 README 从源码重建**。已重写为 LF，并实测：从 GitHub 拉下来的补丁 `git apply` 后 24/24 文件逐字节一致
- **插件文档独立成库**：接口头文件、示例插件、构建模板移到 <https://github.com/DannyParticle/strawberry-plugin-sdk>，本仓库只保留补丁与打包脚本

### build 3（2026-12-10）

- **修复 HTTPS 流媒体与电台（关键修复）**：所有 HTTPS 流报 `Internal data stream error / streaming stopped, reason error (-5)`，根因是 GIO 的 TLS 信任库无法加载。现在随包提供 GIO TLS 模块、GnuTLS 运行时、p11-kit 信任模块、CA bundle 和编译好的 GSettings schema，引擎启动时指向它们。在此之前只有明文 HTTP 电台能播
- **补全 GStreamer 插件**：现在包含完整的 gst-plugins-bad 插件集（`faac`/`fdkaac` 除外），MPEG-TS 解复用、HLS、DASH、Smooth Streaming 均可工作
- **音量持久化再收紧**：引擎因管道创建、淡入淡出、设备切换而自行上报的音量变化，不再被当成用户设置保存
- 歌词插件宿主移出本仓库，改为独立项目分发

### build 2（2026-12-10）

- **修复电台无法播放**：补充了 AAC 解码（`libgstfaad`，基于 faad2）与流媒体协议支持（HLS / DASH / Smooth Streaming）。之前缺少这些插件，大量 AAC、`.m3u8` 电台流无法解码。新增组件均为 GPL-2.0-or-later / LGPL-2.1-or-later，与 GPLv3 兼容；`fdk-aac`、`faac` 仍然不含（协议不兼容）
- **修复音量等设置留存**：引擎会因管道初始化、淡入淡出、音频设备切换等原因上报音量变化，原逻辑把这些**临时值**也当成用户设置存了下来，导致每次启动音量都回到一个奇怪的低值。现在只有用户主动调整的音量才会被持久化
- **可执行文件已自签名**：使用自签名代码签名证书（`CN=Strawberry Community Build`），可减少 SmartScreen 的未知发布者提示。证书是自签的，**不是受公开信任的证书**；如需完全消除提示，请自行把 `strawberry-community.cer` 导入"受信任的根证书颁发机构"与"受信任的发布者"

### build 1（2026-12-08）

首个公开构建。

---


## ⚠️ 注意事项（请务必阅读）

### 1. 自签名证书，SmartScreen 仍会弹框

可执行文件**已用自签名证书签名**（`CN=Strawberry Community Build`）。但自签名证书**不受公开信任**，所以在没导入过证书的机器上，SmartScreen 依然会显示「Windows 已保护你的电脑」，点 **「仍要运行」** 即可。

想彻底消除提示：把仓库根目录的 `strawberry-community.cer` 导入「受信任的根证书颁发机构」**和**「受信任的发布者」两个位置：

```powershell
certutil -addstore -user -f Root               strawberry-community.cer
certutil -addstore -user -f TrustedPublisher   strawberry-community.cer
```

也可以在 Windows 安全中心整体关闭「检查应用和文件」，**代价是系统对其他未知软件也不再拦截，请自行权衡**。

### 2. 这是自编译版本，请自行判断风险

- 你可以完整复现本构建过程（见[构建说明](#构建说明)），源码来自上游官方 release tarball
- **建议你自行审计源码后再使用**，不要直接信任第三方编译的二进制
- 上游官网也明确提示：只应从官方渠道获取 Strawberry，其他来源可能被篡改

### 3. 隐私与数据

**程序目录本身不包含任何用户数据**，已逐项核验：打包文件中没有 `.db` / `.ini` / `.log` / 凭据 / 令牌等任何用户痕迹。

运行后 Strawberry 会在**系统**中创建以下数据（安装版卸载时**默认保留**，以免误删你的音乐库）：

| 位置 | 内容 | 如何彻底清除 |
|---|---|---|
| `HKCU\Software\strawberry\Strawberry` | 全部设置；若你登录过流媒体服务，其中含**账号令牌/会话密钥** | 删除该注册表项 |
| `%LOCALAPPDATA%\strawberry\` | 曲库数据库、播放列表 | 删除该目录 |
| `%LOCALAPPDATA%\Temp\strawberry\` | 网络缓存（专辑封面、歌词等） | 删除该目录 |

**如果你要把这份安装包/绿色版分发给别人**，请确认上面三处不在你的打包范围内（本仓库的两个包都已确认干净）。

### 4. 源码中含上游的 API 凭据

上游官方源码包 `strawberry-1.2.31.tar.xz` 中自带 `src/apicredentials.h`，其中包含 Last.fm / Spotify / Tidal / Genius / Discogs / Musixmatch 等服务的 API 凭据，另有一个**明文的** `API_CREDENTIALS_ENCRYPTION_KEY`（其余凭据用它加密）。

- 这是上游为了让你能直接使用这些在线服务而随源码分发的，**官方二进制中同样包含**
- **本仓库已把 `apicredentials.h` 加入 `.gitignore`，不会上传到 GitHub**
- 如果你要公开发布源码，请同样排除该文件

### 5. 内置字体的授权

绿色版/安装版内附以下字体，放在 `fonts\` 目录，**仅 Strawberry 使用，不写入系统字体库**：

| 字体 | 授权 | 来源 |
|---|---|---|
| 霞鹜文楷（LXGW WenKai） | [SIL OFL 1.1](https://github.com/lxgw/LxgwWenKai/blob/main/LICENSE) | lxgw/LxgwWenKai v1.530 |
| MiSans | [MiSans 字体许可](https://hyperos.mi.com/font/)（小米，免费商用） | GitHub 转存 |
| HarmonyOS Sans SC | [HarmonyOS Sans 免费字体许可](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/harmonyos-sans-font)（华为） | GitHub 转存 |
| Ubuntu / Ubuntu Mono | [Ubuntu Font Licence 1.0](https://ubuntu.com/legal/font-licence) | google/fonts |

MiSans 与 HarmonyOS Sans 官方下载页需要交互流程，此处使用第三方转存镜像，**字体版权仍归原厂**。若你在意来源，可从官网下载后替换 `fonts\` 下的同名文件。

### 6. 相对官方版本的功能差异

- **未启用**：MTP 设备同步、iPod classic 支持、QtSparkle 自动更新
- **自动更新不可用**：上游的更新源指向 Patreon 赞助页，连官方版的「检查更新」都无法下载。更新本构建需要重新编译
- 流媒体服务（Tidal / Spotify / Qobuz / Subsonic / Plex / Jellyfin）正常启用

---

## 相对上游的改动

以下是对上游 1.2.31 源码的修改，按 GPL-3.0 §5a 要求在此声明。完整 diff 见 `patches/` 目录。

| 改动 | 原因 |
|---|---|
| `dist/windows/app.manifest` + `windres.rc.in` | **新增 application manifest**（PerMonitorV2 DPI 感知、Common Controls v6、UTF-8 代码页、长路径）。原构建无 manifest，Windows 在 125%/150% 缩放下位图拉伸窗口导致**界面发虚**，任务栏图标异常 |
| `src/main.cpp` | 单实例检测失败时不再静默退出。原逻辑在「检测到已有实例」但「联系不上」时直接 `return 0`，导致**点图标毫无反应** |
| `src/core/fontsettings.*`（新增） | 字体设置读取与应用 |
| `src/settings/appearancesettingspage.*` | 新增「字体」设置分组：全局/播放列表/收藏库，各分西文与中文字体 + 字号，实时预览 |
| `src/constants/appearancesettings.h` | 新增字体设置键 |
| `src/main.cpp` / `playlistview.cpp` / `collectionview.cpp` | 启动时应用对应字体 |
| `data/style/strawberry.css` | 修正资源 URL 少斜杠、`background-repeat: none` 非法值，修复**草莓背景图不显示** |
| `src/constants/mainwindowsettings.h` | 赞助提示默认不再弹出 |
| `src/plugins/*`（新增） | **插件系统**：接口 + 加载器 + 「插件 → 插件管理器」菜单 |
| `src/plugins/pluginhost.*`（新增）+ `strawberryplugin.h` / `pluginmanager.*` / `main.cpp` / `CMakeLists.txt` | **歌词插件宿主 API**：`StrawberryPluginHost` 向插件 DLL 暴露当前歌曲、播放位置、seek、菜单与 dock，插件无需链接/导出 exe 符号 |

字体采用 Qt 的 `QFont::setFamilies()` 回退链实现**中西文分别指定**，**不修改字重**，不会把常规体合成为伪粗体。

---

## 使用

### 字体

设置 → 外观 → 字体：

- 每行 **[启用] [西文字体] [中文字体] [字号]**，不勾选 = 跟随系统默认
- 调节时实时预览，保存即生效（含已打开的列表），无需重启
- 中西文按字符分别匹配，字重保持原样

### 插件

把插件 DLL 放进 `plugins\` 目录，重启 Strawberry 即加载。接口见 `src/plugins/strawberryplugin.h`，内含可直接抄的最小示例：

```cpp
#include "plugins/strawberryplugin.h"

class MyPlugin : public QObject, public StrawberryPlugin {
  Q_OBJECT
  Q_PLUGIN_METADATA(IID "org.strawberrymusicplayer.StrawberryPlugin/1.0" FILE "myplugin.json")
  Q_INTERFACES(StrawberryPlugin)
 public:
  QString Name() const override        { return QStringLiteral("我的插件"); }
  QString Description() const override { return QStringLiteral("它做什么。"); }
  QString Version() const override     { return QStringLiteral("1.0"); }
  bool Initialize(Application *app, StrawberryPluginHost *host) override { Q_UNUSED(app); Q_UNUSED(host); return true; }
  void Shutdown() override             {}
};
```

**设计要点**：插件加载失败只记日志、**绝不阻塞主程序启动**；`plugins\` 目录不存在也不报错。菜单「插件 → 插件管理器」可查看已加载插件与状态。

新增功能做成插件即可，**无需重新编译主程序本体**。

#### 插件开发

开发材料（头文件、最小示例工程、CMake 模板）在独立仓库：

**<https://github.com/DannyParticle/strawberry-plugin-sdk>**

`StrawberryPluginHost` 是插件与主程序之间的**稳定边界**，提供：

| 方法 | 说明 |
|---|---|
| `main_window()` | 主窗口指针 |
| `CurrentTrack()` / `PositionMs()` / `IsPlaying()` | 读取播放状态 |
| `SeekToMs()` | 跳转播放位置 |
| `AddMenu(title)` | 往菜单栏添加自定义菜单 |
| `AddDockWidget(...)` / `RemoveDockWidget(...)` | 添加/移除停靠面板（插件 UI 的主要载体） |
| `DataDirectory()` / `ApplicationDirectory()` | 数据目录 / 程序目录 |

#### ABI 稳定性承诺

插件要能跨版本工作，靠的是这几条约定：

1. **接口只增不改** —— `strawberryplugin.h` 的虚函数**永不删除、永不重排、永不改签名**；新能力一律**追加到末尾**
2. **IID 版本化** —— `org.strawberrymusicplayer.StrawberryPlugin/1.0` 中的 `1.0` 是接口版本，只有破坏性变更才升到 `/2.0`，旧插件届时会被判定为不兼容而非崩溃
3. **插件不链接主程序** —— 只依赖抽象接口，宿主能力由 `StrawberryPluginHost` 虚函数在运行时注入
4. **`Application*` 参数慎用** —— 它暴露主程序内部类型，跨上游版本风险高。**新插件请优先使用 `StrawberryPluginHost`**

> ⚠️ **历史注意**：build 1/2 的接口是 `Initialize(Application*)`，build 3 起为 `Initialize(Application*, StrawberryPluginHost*)`。x64 调用约定下旧插件仍能加载（多余参数被忽略），但**拿不到 host**，`AddMenu`/`AddDockWidget` 等能力不可用。用旧头文件编译的插件需重新编译一次。

#### 编译插件

```bash
cmake -S . -B build -G Ninja \
      -DCMAKE_PREFIX_PATH="<Qt6 的 CMake 目录>" \
      -DSTRAWBERRY_PLUGIN_SDK="<SDK 里的 include 目录>"
cmake --build build
```

产物 `myplugin.dll` 丢进 `plugins\` 目录即可。

> 插件的 Qt 版本、编译器与 CRT 必须与主程序一致，否则加载失败。当前构建对应 **Qt 6.12.1 + MinGW-w64 GCC 16.2 (UCRT64)**。

---

## 构建说明

构建环境：Windows x64，MSYS2 UCRT64 工具链（gcc 16.2 / Qt 6.12 / GStreamer 1.28）。

**两个必须遵守的环境约束**（否则编译/链接会失败）：

1. **工具链与构建树必须放在纯 ASCII 路径** —— MinGW 的 `as.exe` / `ld.exe` 无法处理非 ASCII 路径（会把中文变 `?????`）
2. **构建进程必须能写入工作区** —— 若在受限沙箱中构建，需用 `subst` 把工作区映射成盘符

```
# 依赖（MSYS2 UCRT64）
pacman -S mingw-w64-ucrt-x86_64-toolchain \
          mingw-w64-ucrt-x86_64-qt6-base mingw-w64-ucrt-x86_64-qt6-tools \
          mingw-w64-ucrt-x86_64-gstreamer mingw-w64-ucrt-x86_64-gst-plugins-base \
          mingw-w64-ucrt-x86_64-gst-plugins-good mingw-w64-ucrt-x86_64-gst-plugins-ugly \
          mingw-w64-ucrt-x86_64-taglib mingw-w64-ucrt-x86_64-sqlite3 \
          mingw-w64-ucrt-x86_64-uchardet mingw-w64-ucrt-x86_64-chromaprint \
          mingw-w64-ucrt-x86_64-icu mingw-w64-ucrt-x86_64-openssl \
          mingw-w64-ucrt-x86_64-boost mingw-w64-ucrt-x86_64-fftw \
          mingw-w64-ucrt-x86_64-libebur128 mingw-w64-ucrt-x86_64-kdsingleapplication \
          mingw-w64-ucrt-x86_64-sparsehash mingw-w64-ucrt-x86_64-libcdio

# Windows 上 getopt_long 需要宽字符版本（mingw-w64 的窄字符版不兼容），
# 使用 nanoporetech/getopt-win32（LGPL-3.0）编译成 libgetopt.dll

cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release \
      -Dgetopt_DIR=<getopt的CMake配置目录> \
      -DENABLE_MTP=OFF -DENABLE_GPOD=OFF -DENABLE_QTSPARKLE=OFF
cmake --build build --parallel
```

打包脚本见 `scripts/` 目录：`deploy.ps1`（组装运行时）、`strawberry-installer.nsi`（NSIS 安装脚本）。

---

## 许可

Strawberry 以 **GPL-3.0-or-later** 授权，详见 `LICENSE`。

**再分发义务**（GPLv3 §6）：若你分发本构建的二进制，必须同时提供对应的完整源代码 —— 即上游 1.2.31 源码、本仓库的改动与构建脚本。仅上传 exe 而不提供源码属于违规。

依赖组件的许可证清单请见 `LICENSES.md`。其中特别注意：

- **`a52dec` 为 GPL-2.0-only，与 GPL-3.0 不兼容** —— 公开分发时建议移除 `libgsta52dec.dll`（AC3 解码）
- `libx264` 授权标注为 `custom`（GPL-2+ / 商业双授权），公开分发前请自行核实

**商标**：GPL 不授予商标权。使用「Strawberry」名称与图标时请标明是**非官方社区构建**，避免造成官方出品的误解。

---

## 致谢与声明

### AI 辅助说明

本项目的以下部分由 AI 辅助完成，特此声明：

| 环节 | 说明 |
|---|---|
| 构建环境搭建与排错 | 在 Windows 上搭建 MSYS2 工具链、定位并解决硬链接/路径编码/沙箱限制等问题 |
| 功能开发 | 字体设置（中外文分别指定）、插件系统、启动修复、样式表修正 |
| 隐私与合规核查 | 凭据泄漏扫描、协议兼容性检查、隐私残留排查 |
| 文档 | README、LICENSES、构建说明、patch 整理 |

**使用的 AI 工具**：

- **MiMo** —— 小米大模型团队（Xiaomi LLM Core Team）出品的大语言模型，承担主要的代码编写与分析工作
- **DeepSeek Harness** —— 智能体运行时，提供工具调用、任务编排与文件操作能力

**人工负责的部分**：需求提出、方案取舍、结果核验与最终决策。

> 声明：AI 生成的内容可能存在错误。**使用前请自行审阅源码与文档**，本项目不为 AI 生成内容提供任何担保。
> 这一声明既是透明度要求，也是为了让使用者了解产物的生成方式，从而作出知情判断。

### 致谢

- [Strawberry Music Player](https://github.com/strawberrymusicplayer/strawberry) 及作者 Jonas Kvinge —— 本项目所构建的上游软件，GPL-3.0-or-later
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai)（霞鹜文楷）—— SIL OFL 1.1
- [Ubuntu Font](https://github.com/google/fonts) —— Ubuntu Font Licence 1.0
- MiSans（小米）与 HarmonyOS Sans（华为）—— 各自的免费字体许可
- [getopt-win32](https://github.com/nanoporetech/getopt-win32) —— LGPL-3.0，Windows 宽字符 getopt 实现
- NSIS、MSYS2、Qt、GStreamer 等开源项目
