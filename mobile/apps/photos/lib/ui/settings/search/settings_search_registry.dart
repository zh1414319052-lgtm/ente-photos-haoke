import "dart:io";

import "package:ente_components/hugeicons.dart";
import "package:ente_strings/ente_strings.dart";
import "package:ente_ui/models/settings_search_item.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:photos/core/configuration.dart";
import "package:photos/service_locator.dart";
import "package:photos/ui/settings/about/about_us_page.dart";
import "package:photos/ui/settings/account/account_settings_page.dart";
import "package:photos/ui/settings/appearance/appearance_settings_page.dart";
import "package:photos/ui/settings/backup/backup_settings_page.dart";
import "package:photos/ui/settings/backup/backup_status_screen.dart";
import "package:photos/ui/settings/backup/free_space_options.dart";
import "package:photos/ui/settings/gallery_settings_screen.dart";
import "package:photos/ui/settings/memories_settings_screen.dart";
import "package:photos/ui/settings/ml/machine_learning_settings_page.dart";
import "package:photos/ui/settings/notification_settings_screen.dart";
import "package:photos/ui/settings/security/security_settings_page.dart";
import "package:photos/ui/settings/self_hosted_server_page.dart";
import "package:photos/ui/settings/streaming/video_streaming_settings_page.dart";
import "package:photos/ui/settings/support/help_support_page.dart";
import "package:photos/ui/settings/widget_settings_screen.dart";
import "package:photos/ui/tools/local_cleanup_page.dart";

class SettingsSearchRegistry {
  static List<SettingsSearchItem> getSearchableItems(BuildContext context) {
    final l10n = context.strings;
    final isZh = l10n.localeName.toLowerCase().startsWith("zh");
    List<String> kw(List<String> en, List<String> zh) =>
        isZh ? [...en, ...zh] : en;
    final hasLoggedIn = Configuration.instance.isLoggedIn();
    final isLocalGallery = isLocalGalleryMode;
    final showThemeControls = Platform.isAndroid || kDebugMode;
    final items = <SettingsSearchItem>[];

    if (hasLoggedIn && !isLocalGallery) {
      items.add(
        SettingsSearchItem(
          title: l10n.account,
          sectionPath: l10n.account,
          icon: HugeIcons.strokeRoundedUser,
          routeBuilder: (_) => const AccountSettingsPage(),
          keywords: kw(["email", "password", "delete", "subscription"], ["账号", "账户", "邮箱", "密码", "订阅", "注销", "个人"]),
        ),
      );

      items.addAll([
        SettingsSearchItem(
          title: l10n.manageSubscription,
          subtitle: l10n.account,
          sectionPath: l10n.account,
          icon: HugeIcons.strokeRoundedCreditCard,
          routeBuilder: (_) => const AccountSettingsPage(),
          isSubPage: true,
          keywords: kw(["subscription", "plan", "billing", "payment"], ["订阅", "会员", "套餐", "账单", "付款", "容量", "空间"]),
        ),
        SettingsSearchItem(
          title: l10n.changeEmail,
          subtitle: l10n.account,
          sectionPath: l10n.account,
          icon: HugeIcons.strokeRoundedMail01,
          routeBuilder: (_) => const AccountSettingsPage(),
          isSubPage: true,
          keywords: kw(["email", "mail", "address"], ["邮箱", "电子邮件", "修改邮箱", "换绑"]),
        ),
        SettingsSearchItem(
          title: l10n.changePassword,
          subtitle: l10n.account,
          sectionPath: l10n.account,
          icon: HugeIcons.strokeRoundedLockPassword,
          routeBuilder: (_) => const AccountSettingsPage(),
          isSubPage: true,
          keywords: kw(["password", "passphrase", "credentials"], ["密码", "修改密码", "口令", "登录密码"]),
        ),
        SettingsSearchItem(
          title: l10n.recoveryKey,
          subtitle: l10n.account,
          sectionPath: l10n.account,
          icon: HugeIcons.strokeRoundedKey01,
          routeBuilder: (_) => const AccountSettingsPage(),
          isSubPage: true,
          keywords: kw(["recovery", "key", "backup key"], ["恢复密钥", "密钥", "助记词", "找回", "备份密钥"]),
        ),
        SettingsSearchItem(
          title: l10n.exportYourData,
          subtitle: l10n.account,
          sectionPath: l10n.account,
          icon: HugeIcons.strokeRoundedDownload04,
          routeBuilder: (_) => const AccountSettingsPage(),
          isSubPage: true,
          keywords: kw(["export", "download", "data"], ["导出", "导出数据", "下载", "备份下载", "迁移"]),
        ),
        SettingsSearchItem(
          title: l10n.deleteAccount,
          subtitle: l10n.account,
          sectionPath: l10n.account,
          icon: HugeIcons.strokeRoundedDelete02,
          routeBuilder: (_) => const AccountSettingsPage(),
          isSubPage: true,
          keywords: kw(["delete", "remove", "close account", "close"], ["注销", "删除账号", "永久删除", "关闭账号"]),
        ),
      ]);
    }

    if (hasLoggedIn && !isLocalGallery) {
      items.add(
        SettingsSearchItem(
          title: l10n.backup,
          sectionPath: l10n.backup,
          icon: HugeIcons.strokeRoundedCloudUpload,
          routeBuilder: (_) => const BackupSettingsPage(),
          keywords: kw(["sync", "upload", "photos", "videos"], ["备份", "同步", "上传", "云备份", "照片", "视频", "自动备份"]),
        ),
      );

      items.addAll([
        SettingsSearchItem(
          title: l10n.backedUpFolders,
          subtitle: l10n.backup,
          sectionPath: l10n.backup,
          icon: HugeIcons.strokeRoundedFolder01,
          routeBuilder: (_) => const BackupSettingsPage(),
          isSubPage: true,
          keywords: kw(["folders", "albums", "camera", "backup folders"], ["文件夹", "相册", "相机", "备份目录", "选择文件夹"]),
        ),
        SettingsSearchItem(
          title: l10n.backupStatus,
          subtitle: l10n.backup,
          sectionPath: l10n.backup,
          icon: HugeIcons.strokeRoundedCloudSavingDone01,
          routeBuilder: (_) => const BackupStatusScreen(),
          isSubPage: true,
          keywords: kw(["status", "progress", "queue", "sync status"], ["备份状态", "进度", "队列", "上传中", "同步状态", "未备份"]),
        ),
        SettingsSearchItem(
          title: l10n.backupSettings,
          subtitle: l10n.backup,
          sectionPath: l10n.backup,
          icon: HugeIcons.strokeRoundedSettings01,
          routeBuilder: (_) => const BackupSettingsPage(),
          isSubPage: true,
          keywords: kw(["mobile data", "videos", "only new", "resumable"], ["备份设置", "流量", "移动网络", "视频", "仅新照片", "断点续传"]),
        ),
        SettingsSearchItem(
          title: l10n.backupOverMobileData,
          subtitle: l10n.backupSettings,
          sectionPath: "${l10n.backup} > ${l10n.backupSettings}",
          icon: HugeIcons.strokeRoundedSettings01,
          routeBuilder: (_) => const BackupSettingsPage(),
          isSubPage: true,
          keywords: kw(["mobile data", "cellular", "network"], ["流量", "移动数据", "蜂窝网络", "4g", "5g", "wifi"]),
        ),
        SettingsSearchItem(
          title: l10n.backupVideos,
          subtitle: l10n.backupSettings,
          sectionPath: "${l10n.backup} > ${l10n.backupSettings}",
          icon: HugeIcons.strokeRoundedVideoCameraAi,
          routeBuilder: (_) => const BackupSettingsPage(),
          isSubPage: true,
          keywords: kw(["videos", "movies", "backup video"], ["视频", "备份视频", "录像", "影片"]),
        ),
        SettingsSearchItem(
          title: l10n.backupOnlyNewPhotos,
          subtitle: l10n.backupSettings,
          sectionPath: "${l10n.backup} > ${l10n.backupSettings}",
          icon: HugeIcons.strokeRoundedSettings01,
          routeBuilder: (_) => const BackupSettingsPage(),
          isSubPage: true,
          keywords: kw(["only new", "new photos", "since now"], ["仅新照片", "新照片", "只备份新拍摄", "增量"]),
        ),
        if (flagService.enableMobMultiPart)
          SettingsSearchItem(
            title: l10n.resumableUploads,
            subtitle: l10n.backupSettings,
            sectionPath: "${l10n.backup} > ${l10n.backupSettings}",
            icon: HugeIcons.strokeRoundedCloudUpload,
            routeBuilder: (_) => const BackupSettingsPage(),
            isSubPage: true,
            keywords: kw(["resumable", "multipart", "uploads"], ["断点续传", "分片上传", "大文件上传", "续传"]),
          ),
      ]);
    }

    items.add(
      SettingsSearchItem(
        title: l10n.security,
        sectionPath: l10n.security,
        icon: HugeIcons.strokeRoundedSecurityCheck,
        routeBuilder: (_) => const SecuritySettingsPage(),
        keywords: kw([
          "lock",
          "pin",
          "biometric",
          "fingerprint",
          "face id",
          "app lock",
          "2fa",
          "two factor",
          "authentication",
          "recovery key",
        ], ["安全", "隐私", "应用锁", "锁屏", "密码锁", "指纹", "面容", "生物识别", "两步验证", "恢复密钥"]),
      ),
    );

    items.addAll([
      if (Configuration.instance.hasConfiguredAccount() && !isLocalGallery)
        SettingsSearchItem(
          title: l10n.twofactor,
          subtitle: l10n.security,
          sectionPath: l10n.security,
          icon: HugeIcons.strokeRoundedSmartPhone01,
          routeBuilder: (_) => const SecuritySettingsPage(),
          isSubPage: true,
          keywords: kw(["2fa", "two factor", "authenticator", "otp"], ["两步验证", "双重验证", "二次验证", "验证器", "动态口令", "令牌"]),
        ),
      if (Configuration.instance.hasConfiguredAccount() && !isLocalGallery)
        SettingsSearchItem(
          title: l10n.emailVerificationToggle,
          subtitle: l10n.security,
          sectionPath: l10n.security,
          icon: HugeIcons.strokeRoundedMailSecure01,
          routeBuilder: (_) => const SecuritySettingsPage(),
          isSubPage: true,
          keywords: kw(["email", "verification", "mfa"], ["邮箱验证", "验证码", "登录验证", "二次验证"]),
        ),
      if (Configuration.instance.hasConfiguredAccount() && !isLocalGallery)
        SettingsSearchItem(
          title: context.strings.passkey,
          subtitle: l10n.security,
          sectionPath: l10n.security,
          icon: HugeIcons.strokeRoundedFingerAccess,
          routeBuilder: (_) => const SecuritySettingsPage(),
          isSubPage: true,
          keywords: kw(["passkey", "webauthn", "biometric"], ["通行密钥", "无密码", "密钥登录", "指纹", "面容"]),
        ),
      SettingsSearchItem(
        title: l10n.crashReporting,
        subtitle: l10n.security,
        sectionPath: l10n.security,
        icon: HugeIcons.strokeRoundedBug02,
        routeBuilder: (_) => const SecuritySettingsPage(),
        isSubPage: true,
        keywords: kw(["crash", "reporting", "diagnostics"], ["崩溃报告", "错误报告", "诊断", "上报", "隐私"]),
      ),
      SettingsSearchItem(
        title: l10n.appLock,
        subtitle: l10n.security,
        sectionPath: l10n.security,
        icon: HugeIcons.strokeRoundedSquareLock02,
        routeBuilder: (_) => const SecuritySettingsPage(),
        isSubPage: true,
        keywords: kw(["lock", "pin", "biometric", "face id", "fingerprint"], ["应用锁", "锁屏", "隐私锁", "指纹", "面容", "密码", "解锁"]),
      ),
      if (Configuration.instance.hasConfiguredAccount() && !isLocalGallery)
        SettingsSearchItem(
          title: l10n.activeSessions,
          subtitle: l10n.security,
          sectionPath: l10n.security,
          icon: HugeIcons.strokeRoundedComputerPhoneSync,
          routeBuilder: (_) => const SecuritySettingsPage(),
          isSubPage: true,
          keywords: kw(["sessions", "devices", "logins"], ["设备", "登录设备", "会话", "在线设备", "下线"]),
        ),
    ]);

    items.add(
      SettingsSearchItem(
        title: l10n.appearance,
        sectionPath: l10n.appearance,
        icon: HugeIcons.strokeRoundedPaintBoard,
        routeBuilder: (_) => const AppearanceSettingsPage(),
        keywords: kw(
          showThemeControls
              ? ["theme", "dark mode", "light mode", "app icon"]
              : ["app icon"],
          ["外观", "主题", "深色模式", "暗黑模式", "浅色模式", "图标", "界面", "显示"],
        ),
      ),
    );

    if (showThemeControls) {
      items.add(
        SettingsSearchItem(
          title: l10n.theme,
          subtitle: l10n.appearance,
          sectionPath: l10n.appearance,
          icon: HugeIcons.strokeRoundedMoon02,
          routeBuilder: (_) => const AppearanceSettingsPage(),
          isSubPage: true,
          keywords: kw(["theme", "dark mode", "light mode", "system"], ["主题", "深色模式", "暗黑", "夜间模式", "浅色", "跟随系统"]),
        ),
      );
    }

    items.addAll([
      SettingsSearchItem(
        title: l10n.appIcon,
        subtitle: l10n.appearance,
        sectionPath: l10n.appearance,
        icon: HugeIcons.strokeRoundedImage02,
        routeBuilder: (_) => const AppearanceSettingsPage(),
        isSubPage: true,
        keywords: kw(["icon", "app icon"], ["图标", "应用图标", "桌面图标", "更换图标"]),
      ),
      SettingsSearchItem(
        title: l10n.language,
        subtitle: l10n.appearance,
        sectionPath: l10n.appearance,
        icon: HugeIcons.strokeRoundedTranslation,
        routeBuilder: (_) => const AppearanceSettingsPage(),
        isSubPage: true,
        keywords: kw(["language", "locale", "translation"], ["语言", "中文", "英文", "多语言", "地区", "翻译", "切换语言"]),
      ),
    ]);

    items.add(
      SettingsSearchItem(
        title: l10n.gallery,
        subtitle: l10n.appearance,
        sectionPath: "${l10n.appearance} > ${l10n.gallery}",
        icon: HugeIcons.strokeRoundedDashboardSquare02,
        routeBuilder: (_) =>
            const GallerySettingsScreen(fromGalleryLayoutSettingsCTA: false),
        isSubPage: true,
        keywords: kw(["grid size", "group by", "layout", "justified"], ["图库", "相册", "网格", "布局", "分组", "排版", "瀑布流"]),
      ),
    );

    items.add(
      SettingsSearchItem(
        title: l10n.layout,
        subtitle: l10n.gallery,
        sectionPath: "${l10n.appearance} > ${l10n.gallery}",
        icon: HugeIcons.strokeRoundedDashboardSquare02,
        routeBuilder: (_) =>
            const GallerySettingsScreen(fromGalleryLayoutSettingsCTA: false),
        isSubPage: true,
        keywords: kw(["layout", "grid", "justified"], ["布局", "网格", "瀑布流", "对齐", "排版"]),
      ),
    );

    items.add(
      SettingsSearchItem(
        title: l10n.photosPerRow,
        subtitle: l10n.gallery,
        sectionPath: "${l10n.appearance} > ${l10n.gallery}",
        icon: HugeIcons.strokeRoundedDashboardSquare02,
        routeBuilder: (_) =>
            const GallerySettingsScreen(fromGalleryLayoutSettingsCTA: false),
        isSubPage: true,
        keywords: kw(["grid", "size", "columns", "thumbnail"], ["每行", "列数", "缩略图", "大小", "网格密度"]),
      ),
    );

    items.add(
      SettingsSearchItem(
        title: l10n.groupBy,
        subtitle: l10n.gallery,
        sectionPath: "${l10n.appearance} > ${l10n.gallery}",
        icon: HugeIcons.strokeRoundedDashboardSquare02,
        routeBuilder: (_) =>
            const GallerySettingsScreen(fromGalleryLayoutSettingsCTA: false),
        isSubPage: true,
        keywords: kw(["group", "day", "month", "year"], ["分组", "按天", "按月", "按年", "时间线", "日期"]),
      ),
    );

    if (isLocalGallery) {
      items.add(
        SettingsSearchItem(
          title: l10n.hideLocalGalleryPromptsTitle,
          subtitle: l10n.gallery,
          sectionPath: "${l10n.appearance} > ${l10n.gallery}",
          icon: HugeIcons.strokeRoundedDashboardSquare02,
          routeBuilder: (_) =>
              const GallerySettingsScreen(fromGalleryLayoutSettingsCTA: false),
          isSubPage: true,
          keywords: kw(
            ["local gallery", "hide", "banner", "sign up", "prompts", "offline"],
            ["本地图库", "纯本地", "隐藏", "提示", "横幅", "登录", "注册", "离线"],
          ),
        ),
      );
    }

    if (!isLocalGallery) {
      items.add(
        SettingsSearchItem(
          title: l10n.hideSharedItemsFromHomeGallery,
          subtitle: l10n.gallery,
          sectionPath: "${l10n.appearance} > ${l10n.gallery}",
          icon: HugeIcons.strokeRoundedImage01,
          routeBuilder: (_) =>
              const GallerySettingsScreen(fromGalleryLayoutSettingsCTA: false),
          isSubPage: true,
          keywords: kw(["shared", "hide", "home gallery"], ["隐藏", "共享", "分享", "首页图库"]),
        ),
      );
    }

    if (hasLoggedIn || isLocalGallery) {
      items.add(
        SettingsSearchItem(
          title: l10n.machineLearning,
          sectionPath: l10n.machineLearning,
          icon: HugeIcons.strokeRoundedMagicWand01,
          routeBuilder: (_) => const MachineLearningSettingsPage(),
          keywords: kw([
            "ml",
            "ai",
            "faces",
            "people",
            "magic search",
            "similar images",
            "duplicates",
          ], ["机器学习", "人工智能", "人脸", "人物", "人像", "魔法搜索", "识图", "相似照片", "重复"]),
        ),
      );

      items.add(
        SettingsSearchItem(
          title: l10n.localIndexing,
          subtitle: l10n.machineLearning,
          sectionPath: l10n.machineLearning,
          icon: HugeIcons.strokeRoundedDatabase01,
          routeBuilder: (_) => const MachineLearningSettingsPage(),
          isSubPage: true,
          keywords: kw(["indexing", "local", "on-device"], ["本地索引", "索引", "离线识别", "端侧", "本地处理"]),
        ),
      );
    }

    if (hasLoggedIn || isLocalGallery) {
      items.addAll([
        SettingsSearchItem(
          title: l10n.memories,
          sectionPath: l10n.memories,
          icon: HugeIcons.strokeRoundedSparkles,
          routeBuilder: (_) => const MemoriesSettingsScreen(),
          keywords: kw(["flashback", "reminder", "highlights"], ["回忆", "精选", "往年今日", "纪念", "回顾"]),
        ),
        SettingsSearchItem(
          title: l10n.showMemories,
          subtitle: l10n.memories,
          sectionPath: l10n.memories,
          icon: HugeIcons.strokeRoundedSparkles,
          routeBuilder: (_) => const MemoriesSettingsScreen(),
          isSubPage: true,
          keywords: kw(["show", "memories", "highlights"], ["显示回忆", "回忆", "关闭回忆", "精选"]),
        ),
        if (memoriesCacheService.curatedMemoriesOption)
          SettingsSearchItem(
            title: l10n.curatedMemories,
            subtitle: l10n.memories,
            sectionPath: l10n.memories,
            icon: HugeIcons.strokeRoundedSparkles,
            routeBuilder: (_) => const MemoriesSettingsScreen(),
            isSubPage: true,
            keywords: kw(["curated", "smart", "memories"], ["精选回忆", "智能回忆", "推荐"]),
          ),
      ]);
    }

    if (hasLoggedIn && !isLocalGallery) {
      items.addAll([
        SettingsSearchItem(
          title: l10n.notifications,
          sectionPath: l10n.notifications,
          icon: HugeIcons.strokeRoundedNotification01,
          routeBuilder: (_) => const NotificationSettingsScreen(),
          keywords: kw(["alerts", "push", "reminders"], ["通知", "推送", "提醒", "消息"]),
        ),
        SettingsSearchItem(
          title: l10n.sharedPhotoNotifications,
          subtitle: l10n.notifications,
          sectionPath: l10n.notifications,
          icon: HugeIcons.strokeRoundedNotification01,
          routeBuilder: (_) => const NotificationSettingsScreen(),
          isSubPage: true,
          keywords: kw(["shared", "notifications", "shares"], ["共享通知", "分享提醒", "相册通知"]),
        ),
        SettingsSearchItem(
          title: l10n.socialNotifications,
          subtitle: l10n.notifications,
          sectionPath: l10n.notifications,
          icon: HugeIcons.strokeRoundedNotification01,
          routeBuilder: (_) => const NotificationSettingsScreen(),
          isSubPage: true,
          keywords: kw([
            "social",
            "comment",
            "comments",
            "like",
            "likes",
            "reply",
            "replies",
            "notifications",
          ], ["社交", "评论", "点赞", "回复", "互动通知"]),
        ),
        SettingsSearchItem(
          title: l10n.onThisDayMemories,
          subtitle: l10n.notifications,
          sectionPath: l10n.notifications,
          icon: HugeIcons.strokeRoundedNotification01,
          routeBuilder: (_) => const NotificationSettingsScreen(),
          isSubPage: true,
          keywords: kw(["on this day", "memories", "reminders"], ["那年今日", "往年今日", "回忆提醒"]),
        ),
        SettingsSearchItem(
          title: l10n.birthdays,
          subtitle: l10n.notifications,
          sectionPath: l10n.notifications,
          icon: HugeIcons.strokeRoundedNotification01,
          routeBuilder: (_) => const NotificationSettingsScreen(),
          isSubPage: true,
          keywords: kw(["birthday", "birthdays", "reminders"], ["生日", "生日提醒", "纪念日"]),
        ),
      ]);

      items.addAll([
        SettingsSearchItem(
          title: l10n.widgets,
          sectionPath: l10n.widgets,
          icon: HugeIcons.strokeRoundedAlignBoxBottomRight,
          routeBuilder: (_) => const WidgetSettingsScreen(),
          keywords: kw(["home screen", "homescreen"], ["小组件", "桌面小组件", "挂件", "主屏幕"]),
        ),
        SettingsSearchItem(
          title: l10n.people,
          subtitle: l10n.widgets,
          sectionPath: l10n.widgets,
          icon: HugeIcons.strokeRoundedUserMultiple,
          routeBuilder: (_) => const WidgetSettingsScreen(),
          isSubPage: true,
          keywords: kw(["people", "faces", "widget"], ["人物", "人脸", "人像", "小组件"]),
        ),
        SettingsSearchItem(
          title: l10n.albums,
          subtitle: l10n.widgets,
          sectionPath: l10n.widgets,
          icon: HugeIcons.strokeRoundedFolder01,
          routeBuilder: (_) => const WidgetSettingsScreen(),
          isSubPage: true,
          keywords: kw(["albums", "collections", "widget"], ["相册", "专辑", "收藏", "小组件"]),
        ),
        SettingsSearchItem(
          title: l10n.memories,
          subtitle: l10n.widgets,
          sectionPath: l10n.widgets,
          icon: HugeIcons.strokeRoundedSparkles,
          routeBuilder: (_) => const WidgetSettingsScreen(),
          isSubPage: true,
          keywords: kw(["memories", "widget"], ["回忆", "小组件", "桌面"]),
        ),
      ]);

      items.addAll([
        SettingsSearchItem(
          title: l10n.videoStreaming,
          sectionPath: l10n.videoStreaming,
          icon: HugeIcons.strokeRoundedVideoCameraAi,
          routeBuilder: (_) => const VideoStreamingSettingsPage(),
          keywords: kw(["stream", "playback", "video"], ["视频", "流媒体", "在线播放", "串流", "播放"]),
        ),
        SettingsSearchItem(
          title: l10n.enabled,
          subtitle: l10n.videoStreaming,
          sectionPath: l10n.videoStreaming,
          icon: HugeIcons.strokeRoundedVideoCameraAi,
          routeBuilder: (_) => const VideoStreamingSettingsPage(),
          isSubPage: true,
          keywords: kw(["enable", "streaming"], ["启用", "开启", "流媒体", "视频播放"]),
        ),
      ]);
    }

    if (hasLoggedIn && !isLocalGallery) {
      items.add(
        SettingsSearchItem(
          title: l10n.freeUpSpace,
          sectionPath: l10n.freeUpSpace,
          icon: HugeIcons.strokeRoundedRocket01,
          routeBuilder: (_) => const FreeUpSpaceOptionsScreen(),
          keywords: kw(["storage", "space", "clean", "delete", "local", "device"], ["释放空间", "清理", "存储", "空间", "瘦身", "删除", "本地", "手机空间"]),
        ),
      );

      items.addAll([
        SettingsSearchItem(
          title: l10n.trash,
          subtitle: l10n.freeUpSpace,
          sectionPath: l10n.freeUpSpace,
          icon: HugeIcons.strokeRoundedDelete01,
          routeBuilder: (_) => const FreeUpSpaceOptionsScreen(),
          isSubPage: true,
          keywords: kw([
            "trash",
            "recently deleted",
            "restore",
            "permanently delete",
          ], ["回收站", "最近删除", "恢复", "还原", "永久删除", "废纸篓"]),
        ),
        SettingsSearchItem(
          title: l10n.freeUpDeviceSpace,
          subtitle: l10n.freeUpSpace,
          sectionPath: l10n.freeUpSpace,
          icon: HugeIcons.strokeRoundedRocket01,
          routeBuilder: (_) => const FreeUpSpaceOptionsScreen(),
          isSubPage: true,
          sectionItemPriority: 1,
          keywords: kw(["device space", "storage", "delete"], ["设备空间", "手机存储", "释放空间", "清理本地"]),
        ),
        SettingsSearchItem(
          title: l10n.removeDuplicates,
          subtitle: l10n.freeUpSpace,
          sectionPath: l10n.freeUpSpace,
          icon: HugeIcons.strokeRoundedRocket01,
          routeBuilder: (_) => const FreeUpSpaceOptionsScreen(),
          isSubPage: true,
          keywords: kw([
            "duplicate",
            "duplicates",
            "same",
            "identical",
            "copy",
            "copies",
          ], ["重复", "重复照片", "去重", "相同", "副本", "清理"]),
        ),
        if (flagService.enableVectorDb)
          SettingsSearchItem(
            title: l10n.similarImages,
            subtitle: l10n.freeUpSpace,
            sectionPath: l10n.freeUpSpace,
            icon: HugeIcons.strokeRoundedRocket01,
            routeBuilder: (_) => const FreeUpSpaceOptionsScreen(),
            isSubPage: true,
            keywords: kw(["similar", "alike", "resembling", "cleanup"], ["相似", "相似照片", "连拍", "清理"]),
          ),
        SettingsSearchItem(
          title: l10n.viewLargeFiles,
          subtitle: l10n.freeUpSpace,
          sectionPath: l10n.freeUpSpace,
          icon: HugeIcons.strokeRoundedFile01,
          routeBuilder: (_) => const FreeUpSpaceOptionsScreen(),
          isSubPage: true,
          keywords: kw(["large files", "big", "size", "storage"], ["大文件", "大视频", "占用", "体积", "存储"]),
        ),
        SettingsSearchItem(
          title: l10n.deleteSuggestions,
          subtitle: l10n.freeUpSpace,
          sectionPath: l10n.freeUpSpace,
          icon: HugeIcons.strokeRoundedDelete02,
          routeBuilder: (_) => const FreeUpSpaceOptionsScreen(),
          isSubPage: true,
          sectionItemPriority: 0,
          keywords: kw(["delete", "suggestions", "cleanup"], ["删除建议", "清理建议", "推荐清理"]),
        ),
        SettingsSearchItem(
          title: l10n.manageDeviceStorage,
          subtitle: l10n.freeUpSpace,
          sectionPath: l10n.freeUpSpace,
          icon: HugeIcons.strokeRoundedSettings01,
          routeBuilder: (_) => const FreeUpSpaceOptionsScreen(),
          isSubPage: true,
          keywords: kw(["storage", "device", "cache"], ["存储管理", "缓存", "设备存储", "空间"]),
        ),
      ]);
    }

    if (hasLoggedIn || isLocalGallery) {
      items.add(
        SettingsSearchItem(
          title: l10n.localCleanupTitle,
          sectionPath: l10n.localCleanupTitle,
          icon: HugeIcons.strokeRoundedDelete02,
          routeBuilder: (_) => const LocalCleanupPage(),
          keywords: kw(
            ["local", "cleanup", "duplicates", "large files", "screenshots", "storage", "space"],
            ["本地清理", "清理", "重复照片", "去重", "大文件", "截图", "截屏", "存储", "释放空间", "瘦身"],
          ),
        ),
      );
    }

    items.add(
      SettingsSearchItem(
        title: l10n.selfHostedServer,
        sectionPath: l10n.selfHostedServer,
        icon: HugeIcons.strokeRoundedDatabase01,
        routeBuilder: (_) => const SelfHostedServerPage(),
        keywords: kw(
          ["server", "self-hosted", "endpoint", "museum", "url", "nas", "custom"],
          ["自托管", "服务器", "自定义服务器", "私有云", "地址", "接口", "域名", "切换服务器"],
        ),
      ),
    );

    items.add(
      SettingsSearchItem(
        title: l10n.helpAndSupport,
        sectionPath: l10n.helpAndSupport,
        icon: HugeIcons.strokeRoundedHelpCircle,
        routeBuilder: (_) => const HelpSupportPage(),
        keywords: kw(["help", "faq", "contact", "feedback", "bug"], ["帮助", "支持", "常见问题", "反馈", "联系", "客服", "故障"]),
      ),
    );

    items.addAll([
      SettingsSearchItem(
        title: l10n.browseHelpPages,
        subtitle: l10n.helpAndSupport,
        sectionPath: l10n.helpAndSupport,
        icon: HugeIcons.strokeRoundedHelpCircle,
        routeBuilder: (_) => const HelpSupportPage(),
        isSubPage: true,
        keywords: kw(["help", "faq", "guide"], ["帮助文档", "指南", "教程", "常见问题"]),
      ),
      SettingsSearchItem(
        title: l10n.reportAnIssue,
        subtitle: l10n.helpAndSupport,
        sectionPath: l10n.helpAndSupport,
        icon: HugeIcons.strokeRoundedBug02,
        routeBuilder: (_) => const HelpSupportPage(),
        isSubPage: true,
        keywords: kw(["bug", "issue", "crash"], ["反馈问题", "报错", "故障", "崩溃", "提交问题"]),
      ),
      SettingsSearchItem(
        title: l10n.askAQuestion,
        subtitle: l10n.helpAndSupport,
        sectionPath: l10n.helpAndSupport,
        icon: HugeIcons.strokeRoundedHelpCircle,
        routeBuilder: (_) => const HelpSupportPage(),
        isSubPage: true,
        keywords: kw(["contact", "support", "email"], ["提问", "联系", "支持", "客服", "邮件"]),
      ),
      SettingsSearchItem(
        title: l10n.requestAFeature,
        subtitle: l10n.helpAndSupport,
        sectionPath: l10n.helpAndSupport,
        icon: HugeIcons.strokeRoundedIdea01,
        routeBuilder: (_) => const HelpSupportPage(),
        isSubPage: true,
        keywords: kw(["suggest", "feature request", "feedback"], ["建议", "功能建议", "许愿", "反馈"]),
      ),
      SettingsSearchItem(
        title: l10n.exportLogs,
        subtitle: l10n.helpAndSupport,
        sectionPath: l10n.helpAndSupport,
        icon: HugeIcons.strokeRoundedDownload04,
        routeBuilder: (_) => const HelpSupportPage(),
        isSubPage: true,
        keywords: kw(["logs", "export", "diagnostics"], ["日志", "导出日志", "诊断", "排错"]),
      ),
    ]);

    items.add(
      SettingsSearchItem(
        title: l10n.about,
        sectionPath: l10n.about,
        icon: HugeIcons.strokeRoundedInformationCircle,
        routeBuilder: (_) => const AboutUsPage(),
        keywords: kw(["version", "privacy", "terms", "license"], ["关于", "版本", "版本号", "隐私", "条款", "协议", "许可证", "开源", "浩科"]),
      ),
    );

    items.addAll([
      SettingsSearchItem(
        title: l10n.whatsNew,
        subtitle: l10n.about,
        sectionPath: l10n.about,
        icon: HugeIcons.strokeRoundedParty,
        routeBuilder: (_) => const AboutUsPage(),
        isSubPage: true,
        keywords: kw(["changelog", "updates", "new"], ["更新日志", "新功能", "更新内容", "动态"]),
      ),
      SettingsSearchItem(
        title: l10n.weAreOpenSource,
        subtitle: l10n.about,
        sectionPath: l10n.about,
        icon: HugeIcons.strokeRoundedGithub,
        routeBuilder: (_) => const AboutUsPage(),
        isSubPage: true,
        keywords: kw(["open source", "github", "code"], ["开源", "源代码", "代码", "许可证"]),
      ),
      SettingsSearchItem(
        title: l10n.blog,
        subtitle: l10n.about,
        sectionPath: l10n.about,
        icon: HugeIcons.strokeRoundedPencilEdit01,
        routeBuilder: (_) => const AboutUsPage(),
        isSubPage: true,
        keywords: kw(["blog", "news", "updates"], ["博客", "资讯", "文章", "动态"]),
      ),
      SettingsSearchItem(
        title: l10n.privacy,
        subtitle: l10n.about,
        sectionPath: l10n.about,
        icon: HugeIcons.strokeRoundedShield01,
        routeBuilder: (_) => const AboutUsPage(),
        isSubPage: true,
        keywords: kw(["privacy", "policy"], ["隐私", "隐私政策", "安全"]),
      ),
      SettingsSearchItem(
        title: l10n.termsOfServicesTitle,
        subtitle: l10n.about,
        sectionPath: l10n.about,
        icon: HugeIcons.strokeRoundedFile01,
        routeBuilder: (_) => const AboutUsPage(),
        isSubPage: true,
        keywords: kw(["terms", "tos", "service"], ["服务条款", "用户协议", "条款"]),
      ),
      if (updateService.isIndependent() || updateService.isHaokeFlavor())
        SettingsSearchItem(
          title: l10n.checkForUpdates,
          subtitle: l10n.about,
          sectionPath: l10n.about,
          icon: HugeIcons.strokeRoundedDownload04,
          routeBuilder: (_) => const AboutUsPage(),
          isSubPage: true,
          keywords: kw(["updates", "version", "check"], ["检查更新", "更新", "升级", "新版本"]),
        ),
    ]);

    return items;
  }

  static List<SettingsSearchSuggestion> getSuggestions(BuildContext context) {
    final l10n = context.strings;
    final hasLoggedIn = Configuration.instance.isLoggedIn();
    final isLocalGallery = isLocalGalleryMode;

    return [
      SettingsSearchSuggestion(
        title: l10n.gallery,
        routeBuilder: (_) =>
            const GallerySettingsScreen(fromGalleryLayoutSettingsCTA: false),
      ),
      SettingsSearchSuggestion(
        title: l10n.appLock,
        routeBuilder: (_) => const SecuritySettingsPage(),
      ),
      if (hasLoggedIn && !isLocalGallery)
        SettingsSearchSuggestion(
          title: l10n.freeUpDeviceSpace,
          routeBuilder: (_) => const FreeUpSpaceOptionsScreen(),
        ),
      if (hasLoggedIn && !isLocalGallery)
        SettingsSearchSuggestion(
          title: l10n.backupSettings,
          routeBuilder: (_) => const BackupSettingsPage(),
        ),
      if (isLocalGallery)
        SettingsSearchSuggestion(
          title: l10n.localCleanupTitle,
          routeBuilder: (_) => const LocalCleanupPage(),
        ),
      SettingsSearchSuggestion(
        title: l10n.selfHostedServer,
        routeBuilder: (_) => const SelfHostedServerPage(),
      ),
    ];
  }
}
