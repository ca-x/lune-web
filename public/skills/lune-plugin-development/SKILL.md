---
name: lune-plugin-development
description: Use when a developer builds, reviews or troubleshoots a 月白 LUNE plugin, signed plugins.json catalog, Rust cdylib ABI 2, lune-lists/v1 feed, sandbox settings page, Web account menu shortcut, or desktop, mobile and TV plugin integration.
---

# 月白插件开发 · LUNE 0.5.25

**插件声明能力和内容，宿主控制身份、授权与操作入口。** 先区分服务端原生模块、Web 设置页和客户端视图。客户端不下载安装 `.so`，也不解析插件 HTML。

## 选择契约

| 目标 | 实现 | 不要混用 |
| --- | --- | --- |
| 推荐片单 | `lists` → `plugin_content_call`，返回 `lune-lists/v1` | 只给片名；宿主负责按用户权限找源 |
| 视频源 | `source` → `plugin_content_call` | 需单独实现搜索、详情等操作；片单示例不是源 SDK |
| HLS 处理 | `hls` → `plugin_clean_playlist(input, base)`，两个借用的 C 字符串，返回新播放列表 | 不能注册宿主私有学习接口 |
| 可选 Web 设置 | 单文件 `index.html` → 签名条目 `page`，最多 65,536 UTF-8 字节 | 不是新能力，不授予 HTTP、文件或站长权限 |
| 原生端 | 读取 `lune-plugin-client/v1`，按 `actions` 渲染 | 不执行脚本，不从授权版本名推断可用性 |

第三方每包一种能力，`id=package` 为小写反向域名，最长 96 字节，每段以字母开头、只含小写字母数字和内部连字符，最长 63 字节。避开 `org.cax.lune.*`。`library`（小雅）、`parental`、`content` 是宿主专用，不能复制。缺少能力时提出协议扩展，不伪造官方身份。第三方包默认按账号关闭。

## 唯一示例：每周片单

在空目录创建 `plugins/org.example.weekly/Cargo.toml` 和同级 `src/lib.rs`。以下为发布输入条目，不是已签名目录。`manifest` 是构建路径，不放进最终签名条目。

```json
{
  "id":"org.example.weekly", "package":"org.example.weekly", "capability":"lists",
  "name":"Weekly Picks", "description":"A weekly film list", "license":"free",
  "manifest":"plugins/org.example.weekly/Cargo.toml",
  "profile":{
    "schema":1, "minHost":"0.5.24", "icon":"film",
    "zh":{"name":"每周片单","description":"每周推荐一部影片","start":"启用后到片库查看片单。"},
    "en":{"name":"Weekly Picks","description":"One film each week","start":"Enable and open the library."}
  }
}
```

```toml
[package]
name = "weekly-picks"
version = "0.1.0"
edition = "2024"
[lib]
crate-type = ["cdylib"]
[dependencies]
serde_json = "1"
```

```rust
use serde_json::{Value, json};
use std::ffi::{CStr, CString, c_char};

#[unsafe(no_mangle)]
pub extern "C" fn plugin_api_version() -> u32 { 2 }

/// # Safety
/// The host lends a NUL-terminated string for this call only, or null.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn plugin_content_call(input: *const c_char) -> *mut c_char {
    let reply = std::panic::catch_unwind(|| {
        let req: Value = if input.is_null() { Value::Null } else {
            let bytes = unsafe { CStr::from_ptr(input) }.to_bytes();
            serde_json::from_slice(bytes).unwrap_or(Value::Null)
        };
        if req["op"] != "lists" || !req["params"].is_object() {
            return json!({"ok":false,"error":"expected lists"});
        }
        json!({"ok":true,"data":{"schema":"lune-lists/v1","lists":[{
            "id":"weekly","name":"每周片单",
            "items":[{"title":"月球之旅","year":1902}]
        }]}})
    }).unwrap_or_else(|_| json!({"ok":false,"error":"internal error"}));
    CString::new(reply.to_string()).map_or(std::ptr::null_mut(), CString::into_raw)
}

/// # Safety
/// Only null or a live result from this module. Free each result once.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn plugin_free(ptr: *mut c_char) {
    if !ptr.is_null() { drop(unsafe { CString::from_raw(ptr) }); }
}
```

运行 `cargo build --release --manifest-path plugins/org.example.weekly/Cargo.toml`。在 Linux 用 `nm -D` 核对三个导出。ABI 2 使用 C 调用约定；输入借用、不可保留或释放。宿主复制 NUL 结尾的 UTF-8 输出后，调用**同一模块**的 `plugin_free` 一次，不能以系统 free 代替。并发调用不共享用户状态，禁止 panic 穿越 FFI。

输入 `{"op":"lists","params":{},"storage":{}}`，storage 是该用户的插件设置。输出 `data` 有 1–8 个片单，每单 1–50 项；唯一片单 ID 匹配 `[A-Za-z0-9._-]{1,96}`，名称/片名最多 120/240 UTF-8 字节，年份可省略或 1888–9999。单和项可标 `mature:true`。拒绝多余字段、空项和控制字符。失败返回 `ok:false`，不要返回 URL 或空片单冒充成功。单个片单插件等待上限 4 秒，超时不代表 native 被终止；自行限制总耗时。默认不重试，不自动重放非幂等写入。

## 界面与授权

- `profile.schema=1`，`minHost` 为不带 v 的稳定版本；图标 `film/tv/network/shield/package`。`zh`、`en` 均须提供纯文本 `name/description/start`（最大 160/1000/600 UTF-8 字节，无控制字符）。保留顶层回退文案。旧宿主不理解新约束，破坏性变更要另行协商。
- Web 在无同源权限的 iframe 运行，脚本和样式内联，图片用 data URI。`lune.lang` 取 zh/en。先 `await lune.call('settings.read')`，再 `await lune.call('settings.write',{revision,values:{...values, enabled:true}})`；整体替换，有冲突保留草稿重读。不要存密钥或直接 fetch。测试窄屏、键盘、暗色、双语、两账号与并发保存。
- 登录后 GET `/api/plugins/client?expectedUser=账号`，读取 `schema` 和 `plugins[]`。`preferred` 与有效开关 `enabled` 分离。`toggle` 通过 PUT `/api/plugins?expectedUser=账号` 发送 `{id,enabled}`；`chooseMirror` 只保存设备线路；`webSettings` 引导在同站点 Web 配置。只认宿主允许的路径，不传会话。TV 支持方向键和返回。未知动作忽略，旧服务端没有接口则隐藏入口。0.3.6 客户端未提供管理页。
- `license` 仅 `free` 或 `professional`。宿主实时校验 `access.allowed` 和角色，插件不能自授 slot。专业插件为 2001，小雅基础免费，增强 4001 独立。安装和使用不是一个权限。

## 可选：在 Web 账户菜单中打开设置

需要快捷方式时，在签名条目 `page` 对应的 `index.html` **第一个字节**开始写以下声明，后接原设置页。不要在前面放 BOM、空格或 doctype；检查打包工具没有删除注释。

```html
<!-- lune:account-menu:settings:v1 -->
```

Web 0.5.25 起，用户可在「插件」中勾选「在账户菜单中显示」。新入口默认隐藏，只出现在头像菜单，不往首页或工具栏插按钮。宿主决定设置目标；第三方插件点开后展开自己的沙箱设置页，不接受自定义 URL。旧宿主忽略注释，不能依赖菜单作为唯一入口。改声明也要升版签名。

验收：启用插件后勾选，刷新并从头像菜单进入，确认只有一个入口且能打开本插件；禁用后入口消失。切换账号不继承偏好，隐藏快捷方式不应改变插件启用状态。未知声明版本不应创建入口。

## 发布检查与常见错误

1. 产出 Linux `linux-x86_64` 与 `linux-aarch64` 的 `.so`，每个 ≤16 MiB。记录每个平台的 `{name,sha256}` 到 `binaries`，添加插件 `version` 如 `v0.1.0`。API 2 目录为 `{api:2,repository,tag,plugins:[...]}`，稳定 `vX.Y.Z`，最多 64 项、256 KiB。改页面或资料也要升插件版本。
2. 目录需经宿主信任的仓库签名流程。离线包包含 `plugin-key.json`、`plugin-key.json.sig`、`plugins.json`、`plugins.json.sig` 和对应架构 `.so`。没有受信任签发路径就停在本地验证并联系维护者；**自签、无签名、可在 GitHub 搜到均不等于可安装**。签名后不要重排 JSON。原生库与服务器同进程，不是沙箱。
3. 本地先测 ABI 版本、有效/损坏请求和成对释放；取得签名后在隔离站验证安装、重启、权限撤销、禁用、升级保留偏好、拒绝损坏与降级。片单不显示时按账号开关、角色/来源权限、JSON 约束、超时顺序排查。不要靠自动重试掩盖错误。
