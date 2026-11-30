# Ling Agent Mobile（Flutter）

Ling Agent 的独立移动端仓库，只负责交互：聊天、图片、记忆、反馈。
不包含任何 LLM/TTS/ASR/RAG 配置，也不包含后端代码；服务器地址在登录页填写，账号通过邮箱/用户名 + 密码注册登录。

- 仓库：https://github.com/GINKA-Star123/aiagent-frontend
- 后端仓库：https://github.com/GINKA-Star123/OmniAgent（前后端分离）
- 当前版本：**2.3.1+52**
- 包名：`com.aiagent.mobile`

## 环境要求

| 项 | 版本 |
| --- | --- |
| Flutter | 3.41.9（stable，已验证） |
| Dart | 3.11 |
| JDK | 17 |
| Android SDK | 由 Flutter 自动解析（compileSdk = flutter.compileSdkVersion） |

## 独立仓库说明

本仓库是**独立 Git 项目**，不再位于后端仓库的跟踪范围内（后端 `.gitignore` 已忽略 `apps/flutter_client`）。
克隆后即可单独构建，不需要后端源码：

```bash
git clone https://github.com/GINKA-Star123/aiagent-frontend.git
cd aiagent-frontend
flutter pub get
```

账号由后端 `/auth/register` 与 `/auth/login` 提供；移动端不再使用激活码。



## 账号与登录

- 注册：邮箱 + 用户名 + 密码
- 登录：邮箱或用户名 + 密码
- 不含激活码、邀请码输入
- 服务器地址在登录页填写，登录成功后保存到设置

### 本版本的边界

本轮后端只同步调整了用户名 Unicode 校验（支持中文和中间空格），账号/邮箱/验证码行为未改。现有后端仍只支持用户名/密码账号，没有 email 字段、邮箱登录或验证码接口，因此：

- 邮箱保存在本机，作为**本机登录别名**；换设备/清空数据后邮箱登录不可用
- 邮箱唯一性只在本机校验；跨设备真正邮箱身份需要后端改造
- 用户名仍由后端唯一约束；同名账号会被后端拒绝，中文用户名已支持
- 长期记忆按后端返回的 `user_id` 隔离；聊天历史、发件箱、反馈也已改为按 `user_id` 分区
- 后端需设置 `AUTH_REGISTRATION_ENABLED=true`，并保持 `AUTH_INVITE_CODE` 为空（配置项，不需改代码）
- 验证码发送不可用，可行性见 [docs/email-verification-feasibility.md](docs/email-verification-feasibility.md)
- WSL 后端启动/隧道/排障指令见 [docs/wsl-backend-startup.md](docs/wsl-backend-startup.md)

## 2.3 登录容错与中文用户名

### 默认后端地址

- 新安装默认使用 `https://perfect-dallas-venue-directed.trycloudflare.com`
- 登录页默认不展开服务器地址，避免要求用户手动输入
- 需要更换隧道时，点击登录页「修改」或进入「设置 → 服务器」编辑
- 旧的 localhost 或旧 trycloudflare 地址会在升级后迁移到新默认；自定义域名保留

### 服务器不可达时进入本地模式

- 登录/注册遇到连接失败、连接超时、DNS 失败或服务端 5xx 时，错误提示会区分“账号密码错误”和“服务器连接失败”
- 登录页始终提供「不登录，先本地进入」；连接失败后按钮变为「继续进入聊天（本地模式）」
- 本地模式不携带 token，不伪造已登录身份，也不会向 `/chat` 发送消息
- 本地消息只保存在本机，聊天页顶部显示「本地模式 · 消息不会发送到服务器」
- 本地模式下普通聊天界面、历史、搜索、收藏可用；记忆、会话等依赖服务器的功能会显示降级错误
- 网络恢复后可从顶部「登录」进入登录页，登录成功后切换回正常账号

### 中文用户名

- 用户名允许纯中文、中文 + 字母/数字、中间空格，例如：`月筝 Ling`、`测试用户`
- 前端按 Unicode code point 计算 2–32 个字符，不再用 ASCII 正则
- 后端 `apps/api/auth_store.py` 同步放宽为 Unicode 用户名校验，拒绝首尾空格、控制字符和超长用户名
- 登录时中文用户名直接提交，不做 ASCII 拦截
- 验证：`pytest tests/api/test_auth_contract.py -q` 覆盖纯中文、中英混合、中文用户名登录

## 2.2 品牌与界面

- App 显示名称统一为 **Ling Agent**
- 新图标来自角色图 `YUE27.png`，生成 Android 自适应图标、iOS/Web/Windows/macOS 图标
- 采用纸张、墨色、朱砂与鼠尾草绿的克制配色，去除紫蓝渐变、霓虹与玻璃拟态
- 聊天气泡、输入区、登录页、关于页、设置分区统一为更安静的产品化样式

### 暂时隐藏的语音入口

- ASR 录音/语音识别入口默认隐藏
- realtime 流式语音通话入口默认隐藏
- 代码、接口和录音权限保留，可用构建参数恢复：
  ```powershell
  flutter build apk --release --dart-define=ASR_ENABLED=true --dart-define=REALTIME_VOICE_ENABLED=true
  ```
- 普通 TTS 语音播放不受影响

## 功能总览

### 聊天

- QQ 风格全屏消息流、左右气泡、自定义头像、时间胶囊、日期分隔
- 正在输入指示、回到底部、键盘弹出自动贴底、启动定位最新消息
- 长消息折叠（10 行 / 320 字）、未读标记与分隔线、引用回复、复制引用
- 多选：全选、批量复制、删除、分享、收藏
- 消息长按：重试、引用、复制、分享、收藏、标记未读、删除
- 按日期跳转、聊天统计、导出 Markdown

### 输入与语音

- 草稿自动保存与恢复
- 图片选择/拍照
- 普通 TTS 回复语音可播放，支持进度拖动、倍速 1.0x–2.0x、断点续播
- ASR 录制与 realtime 入口当前默认隐藏，代码保留

### 媒体

- 图片全屏查看：左右切换、缩放/拖动、双击 2 倍放大/复位
- 图片分享、保存到相册、长按快捷操作

### 搜索与收藏

- 聊天搜索：发送者/类型筛选、结果计数、最近搜索、搜索历史记忆、点击定位
- 收藏夹：搜索、发送者/类型筛选、时间排序、批量收藏、清空

### 外观与设置

- 聊天背景：自定义图片、5 套渐变预设、暗度（20%–90%）、模糊（0–20）
- 字号 13–20、合并连续头像（可选）、自动播放语音
- 头像上传/重置、服务器地址配置、登录/退出账号

### 质量

- 消息读屏语义、输入中 live region、关键按钮 tooltip
- 离线发件箱、多入口故障切换、降级回复、遥测与反馈
- 图片/偏好按用户隔离；收藏、未读、草稿、背景、头像持久化

> 完整版本记录见 [CHANGELOG.md](CHANGELOG.md)。


## 本地运行

```powershell
flutter pub get
flutter run
```

App 首屏显示登录/注册页；填写服务器地址后登录。

## 测试

```powershell
flutter analyze
flutter test
```

覆盖：登录注册输入校验、发件箱/退避、多入口切换、降级 503 当回复、网络错误分类、遥测批量与失败保留、音频 URL token。

## 构建 release

```powershell
# 按 ABI 拆分（推荐分发）
flutter build apk --release --split-per-abi

# 通用包（不知道手机 ABI 时用）
flutter build apk --release

# 上架用 AAB（可选）
flutter build appbundle --release
```

产物：

```text
build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk
build/app/outputs/flutter-apk/app-x86_64-release.apk
build/app/outputs/flutter-apk/app-release.apk
build/app/outputs/bundle/release/app-release.aab
```

版本号在 `pubspec.yaml`：

```yaml
version: 2.3.1+52  # versionName+versionCode
```

每次发版递增 `+1` 的 versionCode。

## 签名配置（独立仓库必读）

### 1. 生成 keystore（只做一次）

```powershell
keytool -genkeypair -v ^
  -keystore android/app/aiagent-release.jks ^
  -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 ^
  -alias aiagent ^
  -storepass <你的密码> -keypass <你的密码> ^
  -dname "CN=AIAgent, OU=Mobile, O=AIAgent, L=Local, S=Local, C=CN"
```

### 2. 配置 `android/key.properties`

```properties
storePassword=<你的密码>
keyPassword=<你的密码>
keyAlias=aiagent
storeFile=aiagent-release.jks
```

`storeFile` 相对 `android/app/` 解析，所以 `aiagent-release.jks` 放在 `android/app/aiagent-release.jks`。

### 3. 不要提交密钥

以下文件已被 `android/.gitignore` 忽略，**不要**加进 Git：

```text
android/key.properties
android/app/*.jks
android/app/*.keystore
android/local.properties
```

> 没有 `android/key.properties` 时，Gradle 会回退到 debug 签名，APK 仍能安装，但不能用于正式升级分发。
> **务必备份 keystore 和密码**；丢失后已安装用户无法覆盖升级。

## GitHub Actions 自动 release

工作流：`.github/workflows/flutter-release.yml`

触发方式：

1. 打 tag：`git tag v2.3.1 && git push origin v2.3.1`
2. 或在 GitHub Actions 页面手动 **Run workflow**

构建内容：

- `flutter analyze` + `flutter test`
- 按 ABI 拆分 APK + 通用 APK
- tag 触发时自动附加到 GitHub Release
- 每次运行上传 `flutter-release-apk` artifact

### 配置签名 Secrets

在仓库 **Settings → Secrets and variables → Actions** 添加：

| Secret | 内容 |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | `aiagent-release.jks` 的 Base64 |
| `ANDROID_STORE_PASSWORD` | keystore 密码 |
| `ANDROID_KEY_PASSWORD` | key 密码 |
| `ANDROID_KEY_ALIAS` | 例如 `aiagent` |

生成 Base64（PowerShell）：

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("android/app/aiagent-release.jks")) | Set-Clipboard
```

- 手动 **Run workflow**：未配置 `ANDROID_KEYSTORE_BASE64` 时会警告并使用 debug 签名（仅自测）。
- 推送 `v*` tag：**必须**配置签名 Secrets，否则工作流直接失败，避免发出 debug 签名的正式 release。

## 目录结构

```text
lib/
  api/           Dio 客户端、模型、降级解析
  app/           主页面与聊天 UI
  auth/          登录/注册页
  chat/          消息模型、历史、错误文案、操作菜单
  core/          功能开关、发件箱、遥测、反馈
  audio/         录音与播放
  memory/        记忆页
  settings/      设置
  theme/         主题与设计 token
  assets/branding/  Ling Agent 图标源文件
android/         Android 壳、签名、图标
test/            单元/契约测试
```

## 已知说明

- 默认允许明文 HTTP（`android:usesCleartextTraffic="true"`），便于内网/隧道联调；正式分发建议 HTTPS。
- 邮箱目前为本机别名，不是服务端验证身份；详见邮箱验证可行性文档。
- 旧的激活码历史文件/本地账号不会自动迁移到新账号体系。
- 普通 TTS 语音播放地址会自动附加 `access_token` 查询参数（后端 `/audio/*` 支持）。
- ASR 与 realtime 入口通过 `lib/core/features.dart` 的编译期开关隐藏，默认 false。
- 快速隧道（trycloudflare）每次重启 URL 会变，需要在登录页更新服务器地址。
