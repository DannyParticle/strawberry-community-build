# 宿主补丁说明（歌词插件 API v1）

## 为什么需要

Strawberry 的插件加载器只把 `Application *` 传给插件。Windows 版 `strawberry.exe` 默认不导出 C++ 符号，插件 DLL 无法直接调用 `Application::player()` 等方法，因此需要一个**纯虚接口**在宿主内部完成播放状态读取和 UI 操作，DLL 只调用虚函数。

新增的接口在 `strawberryplugin.h`：

```cpp
struct StrawberryTrackInfo {
  qint64 id = -1;
  QString title, artist, album, file_path;
  qint64 length_ms = 0;
  bool has_embedded_lyrics = false;
};

class StrawberryPluginHost {
 public:
  virtual ~StrawberryPluginHost() = default;
  virtual int api_version() const { return 1; }
  virtual QMainWindow *main_window() = 0;
  virtual StrawberryTrackInfo CurrentTrack() const = 0;
  virtual qint64 PositionMs() const = 0;
  virtual bool IsPlaying() const = 0;
  virtual void SeekToMs(qint64 position_ms) = 0;
  virtual QMenu *AddMenu(const QString &title) = 0;
  virtual QDockWidget *AddDockWidget(const QString &title, QWidget *content, Qt::DockWidgetArea area) = 0;
  virtual void RemoveDockWidget(QDockWidget *dock) = 0;
  virtual QString DataDirectory() const = 0;
  virtual QString ApplicationDirectory() const = 0;
};
```

`StrawberryPlugin::Initialize` 改为：

```cpp
virtual bool Initialize(Application *app, StrawberryPluginHost *host) = 0;
```

## 需要修改的文件

### 1. 新增 `src/plugins/pluginhost.h` / `pluginhost.cpp`

本目录已经附带完整文件。它实现：

- `CurrentTrack()`：从 `Player::GetCurrentItem()->EffectiveMetadata()` 取标题/艺术家/本地路径/长度/是否有内嵌歌词。
- `PositionMs()`：`engine()->position_nanosec() / 1e6`。
- `IsPlaying()`：`engine()->state() == EngineBase::State::Playing`。
- `SeekToMs()`：`engine()->Seek(ms * 1e6)`（比 `Player::SeekTo` 的秒级精度更适合歌词跳转）。
- `AddMenu()` / `AddDockWidget()` / `RemoveDockWidget()`：操作主窗口。
- `DataDirectory()`：`StandardPaths::WritableLocation(AppDataLocation)`。

### 2. `src/plugins/pluginmanager.h` / `.cpp`

```diff
-  int LoadPlugins(Application *app);
+  int LoadPlugins(Application *app, StrawberryPluginHost *host);
```

```diff
-    if (!plugin->Initialize(app)) {
+    if (!plugin->Initialize(app, host)) {
```

### 3. `src/main.cpp`

```diff
  #include "plugins/pluginmanager.h"
  #include "plugins/pluginmanagerdialog.h"
+ #include "plugins/pluginhost.h"
...
  // Load plugins once the main window exists ...
+ PluginHostImpl plugin_host(&app, &w);
  PluginManager plugin_manager;
- plugin_manager.LoadPlugins(&app);
+ plugin_manager.LoadPlugins(&app, &plugin_host);
```

### 4. `CMakeLists.txt`

在 `SOURCES` 中加：

```diff
    src/plugins/pluginmanager.cpp
    src/plugins/pluginmanagerdialog.cpp
+   src/plugins/pluginhost.cpp
```

在 `HEADERS` 中加：

```diff
    src/plugins/strawberryplugin.h
    src/plugins/pluginmanager.h
    src/plugins/pluginmanagerdialog.h
+   src/plugins/pluginhost.h
```

### 5. 重新编译

与社区构建一致。插件 DLL 必须和宿主使用**同一套 Qt / 编译器 ABI**（本包是 Qt 6.12.1 + MSYS2 UCRT64 gcc 16.2）。

## 兼容性

- 该补丁只增加接口，不改变现有插件行为；旧的 `Initialize(Application*)` 插件需要同步改签名（本仓库目前没有第三方插件）。
- `api_version()` 为 1；将来接口变化时递增，插件可拒绝加载。
- 本包 `dist/strawberry.exe` 已经包含该补丁，可直接使用。
