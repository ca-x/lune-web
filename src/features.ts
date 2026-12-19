export const features = [
  [
    "片库与订阅",
    "Libraries & feeds",
    [
      [
        "影视源",
        "Video feeds",
        "导入苹果 CMS JSON、Base58 编码订阅或 CupO-X。先预览再保存，可自动更新、检测可用性，或逐个停用。",
        "Preview Apple CMS JSON, Base58 and CupO-X subscriptions before importing. Refresh feeds on a schedule, check availability and toggle individual sources.",
      ],
      [
        "家里的 NAS",
        "Your NAS",
        "连接 SMB、WebDAV 或只读挂载目录。按类型、年代和目录筛选，连续剧自动合并，可在海报墙和文件列表之间切换。",
        "Scan SMB, WebDAV or read-only mounts. Group episodes into shows, filter by year or genre, and switch between posters and files.",
      ],
      [
        "Emby 与云盘",
        "Emby & cloud storage",
        "检索 Emby 媒体库并切换音轨。通过插件接入 OpenList、Dropbox 和 123 云盘，浏览目录、选择账号播放。",
        "Search Emby libraries and select audio tracks. Connect OpenList, Dropbox and 123 Cloud Drive through plugins to browse and play files.",
      ],
      [
        "直播与节目单",
        "Live TV & guide",
        "导入 M3U、TXT 和 TVBox 列表，打开频道查看 XMLTV 节目单。换设备后，从最近频道回到实时直播。",
        "Import M3U, TXT or TVBox lists. Read XMLTV schedules and reopen the last live channel on another device.",
      ],
    ],
  ],
  [
    "搜索与发现",
    "Search & discovery",
    [
      [
        "跨源搜索",
        "Federated search",
        "按 Ctrl / ⌘ + K 打开快捷搜索。支持繁简中文、已浏览片名的拼音首字母和逐源返回。返回结果页时保留筛选与浏览位置。",
        "Use Ctrl / ⌘ + K for quick search. Results stream in by source. Search known Chinese titles by initials and keep your filters when you return.",
      ],
      [
        "发现新片",
        "Find something new",
        "浏览豆瓣榜单、Bangumi 每日放送、TMDB、Bilibili、YouTube、短剧和 ACG。按喜好排列首页栏目，校正本地影片匹配。",
        "Explore Douban, Bangumi schedules, TMDB, Bilibili, YouTube, shorts and animation. Reorder home categories and correct local metadata matches.",
      ],
      [
        "推荐与提醒",
        "Suggestions & alerts",
        "配置兼容 OpenAI 的服务获取观影推荐。关注剧集、设置上映提醒，收到站内更新后可直接打开新集。",
        "Connect an OpenAI-compatible service for suggestions. Follow series, set release reminders and open new episodes from notifications.",
      ],
      [
        "资源检索",
        "Resource search",
        "配置 PanSou 或搜索订阅中的网盘目录。百度、夸克和 UC 分享在对应官网打开。可按账号启用磁力搜索引擎。",
        "Configure PanSou or search cloud directories from subscriptions. Baidu, Quark and UC links open on their own sites. Enable magnet engines per account.",
      ],
    ],
  ],
  [
    "播放与续看",
    "Playback & progress",
    [
      [
        "智能选源",
        "Source selection",
        "对比首包延迟和吞吐，按速度排序。可并行准备备用源，切换时匹配集号或标题，确认匹配后接着看。",
        "Compare latency and throughput. Prepare fallback sources in parallel and keep your position when episode titles or numbers match.",
      ],
      [
        "播放器",
        "Player controls",
        "支持 HLS、直链视频和浏览器可解码的 FLV、MPEG-TS。选择画质、字幕、音轨和倍速，切换剧场、画中画或全屏。",
        "Play HLS, direct video and browser-compatible FLV or MPEG-TS. Choose quality, subtitles, audio and speed. Use theater, picture-in-picture or fullscreen.",
      ],
      [
        "追剧设置",
        "Episode controls",
        "按整部剧或单集标记片头片尾，设置跳过与倒计时连播。开启弹幕后查看密度、按时间跳转，也可配置自建弹幕服务。",
        "Mark intros and credits for a series or episode. Skip segments, auto-play after a countdown and jump through timed comments. Custom comment servers are supported.",
      ],
      [
        "跨设备进度",
        "Pick up where you left off",
        "各账号独立保存收藏、观看历史和统计。进度断线补传，默认看完 90% 后优先续播下一集，站长可调整阈值。",
        "Each account has favorites, history and stats. Sync progress after reconnecting. By default, reaching 90% advances to the next episode. Owners can adjust this.",
      ],
    ],
  ],
  [
    "下载与缓存",
    "Downloads & cache",
    [
      [
        "缓冲策略",
        "Buffering",
        "自动、省流、稳播三种策略。服务端可合并相同分段的请求，并从已验证的 HLS 镜像并行读取。",
        "Choose adaptive, data saver or stability mode. The server coalesces identical segment requests and can read from verified HLS mirrors.",
      ],
      [
        "视频缓存",
        "Video cache",
        "按集缓存、查看进度和速度、固定要保留的内容。按容量或天数清理，也可为已看完的电影和剧集分别设置延迟清理。",
        "Cache episodes, track speeds and pin favorites. Set size and age limits or separate cleanup delays for watched movies and episodes.",
      ],
      [
        "导出视频",
        "Video export",
        "站长允许后，可导出直链文件或有限时长的 HLS。支持 ZIP，符合条件的分片可导出为 TS 或 MP4。",
        "When enabled by the owner, export direct files or finite HLS streams as ZIP, or as TS or MP4 for compatible segments.",
      ],
      [
        "磁力与远程下载",
        "Magnets & remote tasks",
        "从种子中选择可播放的视频，或把任务发给 qBittorrent。站长可连接多台下载器，测试连接并控制成员访问范围。",
        "Select a playable video from a torrent or send it to qBittorrent. Owners can test multiple downloaders and control member access.",
      ],
    ],
  ],
  [
    "家庭与协作",
    "Family & friends",
    [
      [
        "一起看",
        "Watch together",
        "建立观影房同步播放、聊天、语音和共享屏幕。房主控制播放。跨网络语音和共享可能需要 TURN 服务。",
        "Host a room with synchronized playback, chat, voice and screen sharing. The host controls playback. Some networks require TURN.",
      ],
      [
        "儿童账号",
        "Child profiles",
        "独立登录与片库。按工作日和周末设置时长、可看时段和内容范围，暂停不计时。额度用完时休息或退出。",
        "Give children separate logins and libraries. Set weekday and weekend budgets, schedules and content rules. Pauses stop the timer. Show a break screen or sign out at the limit.",
      ],
      [
        "账号与权限",
        "Access controls",
        "邀请注册、用户组、管理员和独立会话。可分别分配影视源与 Emby 权限，按成员控制插件和订阅。",
        "Manage invitations, groups, admins and sessions. Assign separate video and Emby permissions and control plugin and feed access.",
      ],
      [
        "多端体验",
        "Across screens",
        "中英文界面，月光、潮汐、琥珀配色，浅色与深色随系统切换。可安装为 PWA，电视盒可用 TVBox 专用凭证接入。",
        "Chinese and English interfaces, three palettes and automatic light or dark mode. Install as a PWA or connect TVBox with a dedicated credential.",
      ],
    ],
  ],
  [
    "扩展与运维",
    "Plugins & operations",
    [
      [
        "插件市场",
        "Plugin marketplace",
        "按账号配置插件，支持签名校验、手动安装和定时更新。可选 HLS 广告过滤、资料与图片加速、每日壁纸等扩展。",
        "Configure plugins per account, verify signatures and schedule updates. Optional extensions cover HLS ad filtering, metadata and image acceleration, and daily wallpapers.",
      ],
      [
        "身份接入",
        "Identity providers",
        "本地密码与外部身份可并用。支持 Google OIDC、GitHub OAuth、自定义 OIDC、Telegram 与懒猫登录。",
        "Use local passwords alongside Google OIDC, GitHub OAuth, custom OIDC, Telegram and LazyCat login.",
      ],
      [
        "数据与性能",
        "Data & performance",
        "默认 SQLite，可接 PostgreSQL。Redis、Valkey 或 Kvrocks 可缓存目录、搜索与节目单。后台查看命中情况、分类清理缓存。",
        "Use SQLite or PostgreSQL. Cache catalogs, searches and schedules with Redis, Valkey or Kvrocks. Inspect hits and clear categories in the console.",
      ],
      [
        "备份与迁移",
        "Backup & recovery",
        "下载加密快照或定时备份至 WebDAV、S3 兼容存储。支持识别部分 LunaTV 加密备份。授权文件和设备密钥要另外保管。",
        "Download encrypted snapshots or schedule WebDAV and S3-compatible backups. Import supported encrypted LunaTV backups. Save license and device keys separately.",
      ],
    ],
  ],
] as const;
