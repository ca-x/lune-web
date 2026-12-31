# 月白 · LUNE

[中文官网](https://ca-x.github.io/lune-web/) · [English](https://ca-x.github.io/lune-web/en/) · [Linux 下载](https://github.com/ca-x/lune-web/releases/latest)

月白是自托管影视聚合服务。镜像 `ghcr.io/ca-x/lune:latest` 支持 Linux amd64 和 arm64。请使用自有或已获授权的媒体。软件许可见 [license.txt](public/license.txt)。

本仓库维护双语 Astro 官网和公开的 Linux 发行包。GitHub 自动生成的源码压缩包只包含官网代码。运行网站使用 Node.js 24、`npm ci` 和 `npm run dev`，构建使用 `npm run build`。演示片库图像来自 [NASA](https://images.nasa.gov/)。

## 发布

在 Actions 中手动运行 Release Lune（`vX.Y.Z`）或 LUNE client（`client-vX.Y.Z`），填写已存在的版本标签。勾选 verify 只构建不发布。没有定时检查或跨仓库触发。GitHub Actions 从指定版本构建 Linux 双架构镜像、Linux 归档和各平台客户端，直接发布到本仓库 Releases。客户端使用 `client-v` 标签，不改变服务端 Latest。发布成功后 Website 自动更新官网和签名更新清单，也可手动运行 Website。网站下载链接只使用公开 Release 的已上传文件。

Apple Silicon 客户端在 Ubuntu 上使用 [apple-cross-action](https://github.com/ShintoKosei/apple-cross-action) 交叉编译、签名并生成 DMG 和更新归档，不占用 macOS runner。仅在仓库所有者接受 [Apple SDK 协议](https://www.apple.com/legal/sla/docs/xcode.pdf) 并确认有权在该 CI 环境使用 SDK 后，才可设置 Actions 变量 `LUNE_APPLE_SDK_LICENSE_ACCEPTED=true`。未设置时可勾选 `skip_macos` 先发布其他平台，之后对同一标签单独勾选 `add_macos` 补发，已有安装包不重建。

## 代码授权与使用范围 · Code licensing

[中文授权说明](https://ca-x.github.io/lune-web/#license) · [English licensing guide](https://ca-x.github.io/lune-web/en/#license)

- 月白自 v0.3.14 起采用[软件许可条款](public/license.txt)。个人非商业自托管须遵守账号限额。商业使用、专业版和旗舰版需要授权。购买付费版不会自动授予源码访问权或再分发权。
- 已按 [Apache License 2.0](public/apache-2.0.txt) 发布的代码保留原授权。可选 qBittorrent 适配器采用 [AGPL-3.0-only](public/agpl-3.0.txt)，对应源码随 Linux 发行包和容器提供。第三方组件和素材保留各自许可。
- 本仓库的自有官网代码未授予通用开源许可。GitHub 自动生成的 Source code 归档只包含官网代码。复用或商业授权请联系 [fnme@duck.com](mailto:fnme@duck.com)。

GitHub’s Source code archives contain the website only. No general open-source license has been granted for the original website code. The [LUNE Software License Terms](public/license.txt) apply to LUNE from v0.3.14. Earlier grants and separate component licenses remain in effect. Contact [fnme@duck.com](mailto:fnme@duck.com) about reuse or commercial licensing.

## 国内镜像发布

- 稳定版以 `ghcr.io/ca-x/lune:X.Y.Z` 为准。发布完成后将同一摘要的完整镜像（linux/amd64 linux/arm64）同步至 `docker.cnb.cool/dot-me/ca-x/lune:X.Y.Z`，不修改 `latest`。同版摘要冲突或权限错误直接停止。
- 在 GitHub 组织允许本仓库读取 Actions secret `CNB_TOKEN`，仅授予指定 CNB 仓库镜像读写权限，并允许公开匿名拉取。同步不依赖私有源码凭据。上传后先匿名核对摘要、架构并实际拉取，再刷新 Pages；官网构建还会重新核对，不通过则隐藏国内地址。
- 失败时无需重发二进制，在 main 上重新运行 `gh workflow run cnb.yml -R ca-x/lune-web --ref main -f version=0.5.28`（替换为已发布的目标版本）。本地匿名检查：`bash .github/ci/cnb.sh verify 0.5.28`。仅在 Linux amd64 使用已固定校验值的 regctl。
