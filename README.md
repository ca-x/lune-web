# 月白 · LUNE

[中文官网](https://ca-x.github.io/lune-web/) · [English](https://ca-x.github.io/lune-web/en/) · [Linux 下载](https://github.com/ca-x/lune-web/releases/latest)

月白是自托管影视聚合服务。镜像 `ghcr.io/ca-x/lune:latest` 支持 Linux amd64 和 arm64。请使用自有或已获授权的媒体。软件许可见 [license.txt](public/license.txt)。

本仓库维护双语 Astro 官网和公开的 Linux 发行包。GitHub 自动生成的源码压缩包只包含官网代码。运行网站使用 Node.js 24、`npm ci` 和 `npm run dev`，构建使用 `npm run build`。演示片库图像来自 [NASA](https://images.nasa.gov/)。

## 发布

GitHub Actions 每 30 分钟检查一次公开 GHCR 的 `linux-downloads` 分发标签，也可手动运行 Website。工作流只提取 VERSION、SHA256SUMS 和两个固定名称的 Linux 归档。校验通过后发布稳定版并重新部署网站，已有版本不会覆盖。首个公开版本 v0.5.13 从原版发行包校验后导入。网站下载链接只使用公开 Release 的已上传文件。
