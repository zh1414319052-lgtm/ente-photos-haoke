import "package:intl/intl.dart";
import "package:photos/services/rewind/rewind_edition.dart";
import "package:photos/src/rust/api/rewind_api.dart" as rust;
import "package:photos/ui/rewind/copy/rewind_copy.dart";

final _decimal = NumberFormat.decimalPattern("zh_CN");

const _months = [
  "一月",
  "二月",
  "三月",
  "四月",
  "五月",
  "六月",
  "七月",
  "八月",
  "九月",
  "十月",
  "十一月",
  "十二月",
];

const _weekdays = [
  "周一",
  "周二",
  "周三",
  "周四",
  "周五",
  "周六",
  "周日",
];

const _weekdayInitials = ["一", "二", "三", "四", "五", "六", "日"];

class ChineseRewindCopy extends RewindCopy {
  const ChineseRewindCopy();

  @override
  String number(int value) => _decimal.format(value);

  @override
  String photoTally(String number, int count) => "$number 张照片";

  @override
  String photoUnit(int count) => "张照片";

  @override
  String shortDate(int day, int month, int year) => "$year年$month月$day日";

  @override
  String monthBanner(int month) => "$month月";

  @override
  String monthName(int month) => _months[month - 1];

  @override
  String get close => "关闭";

  @override
  String get playMusic => "播放音乐";

  @override
  String get muteMusic => "静音";

  @override
  String get share => "分享";

  @override
  String get shareVideo => "分享视频";

  @override
  String get nextCard => "下一张";

  @override
  String pageOf(int page, int count) => "第 $page / $count 页";

  @override
  String get dismiss => "关闭";

  @override
  String get watch => "观看";

  @override
  String get watchAgain => "再看一遍";

  @override
  String get resume => "继续观看";

  @override
  String get newStatus => "新";

  @override
  String get newSticker => "新";

  @override
  String progress(int page, int count) => "$page / $count";

  @override
  String get readyTitle => "你的 ${RewindEdition.year} 年度回顾已就绪";

  @override
  String get readyBody => "这一年的光影记忆，随时等你开启。";

  @override
  String get newCardsTitle => "你的 ${RewindEdition.year} 年度回顾有新卡片";

  @override
  String get newCardsBody => "再次打开，看看新增了哪些内容。";

  @override
  RewindLines get coverTagline =>
      (you: "你的年度光影记忆", me: "我的年度光影记忆");

  @override
  String get tapToStart => "轻触开始";

  @override
  RewindSetupLines setup(RewindSetup setup) => switch (setup) {
    RewindSetup.palette => (
      headlines: ["这一年，\n有专属色彩"],
      callout: "这抹颜色\n很适合你！",
    ),
    RewindSetup.places => (
      headlines: ["这一年，\n走过不少地方。"],
      callout: "镜头也\n一路相随。",
    ),
    RewindSetup.people => (
      headlines: ["总有些面孔，\n反复出现在\n镜头里。"],
      callout: "真的超多次！",
    ),
    RewindSetup.busiestDay => (
      headlines: ["有那么一天，\n你的快门\n停不下来。"],
      callout: "咔嚓不停！",
    ),
    RewindSetup.newFaces => (
      headlines: ["镜头里的\n新面孔变多了"],
      callout: "欢迎入镜！",
    ),
    RewindSetup.favourites => (
      headlines: ["精选中的\n精选瞬间。"],
      callout: "值得点亮星标！",
    ),
    RewindSetup.ritual => (
      headlines: ["有些习惯，\n你坚持得像", "时钟一样准。"],
      callout: "时间快到了！",
    ),
    RewindSetup.ritualStreak => (
      headlines: ["你养成了\n记录的仪式感。"],
      callout: "每天定格一张。",
    ),
    RewindSetup.likes => (
      headlines: ["这一年的动态\n人气满满！"],
      callout: "尤其是这一张。",
    ),
    RewindSetup.mosaic => (
      headlines: ["点滴瞬间，\n汇聚成一整年。"],
      callout: "一张又一张。",
    ),
    RewindSetup.badge => (
      headlines: ["走过这样的\n一年之后……"],
      callout: "你值得一枚徽章！",
    ),
  };

  @override
  String tunnelAgo(int days) =>
      days < 1 ? "今天早些时候" : "${number(days)} 天前";

  @override
  String get tunnelStartTitle => "故事从这里开始";

  @override
  RewindLines get tunnelStartBody =>
      (you: "你今年拍下的第一张照片。", me: "我今年拍下的第一张照片。");

  @override
  String get tunnelGoOnHint => "轻触或上滑继续";

  @override
  String get tunnelFlyBackHint => "下滑倒带回看";

  @override
  String tunnelMomentEyebrow(DateTime day) =>
      "${monthName(day.month)}的某个${_weekdays[day.weekday - 1]}";

  @override
  String get tunnelMomentTitle => "还记得这一刻吗？";

  @override
  RewindLines get tunnelMomentBody =>
      (you: "你今年珍藏的一个片段。", me: "我今年珍藏的一个片段。");

  @override
  String get tunnelLoading => "正在加载回忆胶片";

  @override
  String get tunnelFlyAgain => "再穿梭一次";

  @override
  RewindLines get photosCountKicker => (
    you: "${RewindEdition.year} 年，你一共按下快门",
    me: "${RewindEdition.year} 年，我一共按下快门",
  );

  @override
  String memoriesUnit(int count) => "段回忆";

  @override
  RewindLines get topPercentKicker =>
      (you: "在所有 Ente 用户中，你位列", me: "在所有 Ente 用户中，我位列");

  @override
  String topPercent(int percent) => "前 $percent%";

  @override
  String memoriesSaved(int count) => "已珍藏 ${number(count)} 段回忆，精彩还在继续！";

  @override
  String get placesQuestion => "你在哪里拍得最多？";

  @override
  String get placesHint => "点一枚邮票猜猜看。";

  @override
  String placesPicked(String city) => "$city？让我们查查\n邮戳记录。";

  @override
  RewindLines placesHeading({required bool travelled}) => travelled
      ? (you: "你的照片走过", me: "我的照片走过")
      : (you: "你最常拍摄的地点", me: "我最常拍摄的地点");

  @override
  String distance(int km) => "${number(km)} 公里";

  @override
  String placesWon(String city, int photos) =>
      "$city 以 ${number(photos)} 张照片拔得头筹。";

  @override
  String placesNext(List<String> cities) => switch (cities) {
    [final next] => "紧随其后的是 $next。",
    [final first, final second, ...] => "紧随其后的是 $first 和 $second。",
    _ => "",
  };

  @override
  String placesPlaced(String city, int place) =>
      "$city 排名第${place == 2 ? "二" : "三"}。";

  @override
  String placesHad(String city, int photos) => "$city 共有 ${number(photos)} 张。";

  @override
  RewindLines get globeKicker =>
      (you: "你的照片飞跃了", me: "我的照片飞跃了");

  @override
  String globeLaps(double laps) =>
      "相当于绕地球 ${laps.toStringAsFixed(1)} 圈。";

  @override
  String globeLapShare(int percent) => "相当于绕地球一圈的 $percent%。";

  @override
  String get globeHint => "拖动旋转地球";

  @override
  String globeLabel(int km, String laps) =>
      "你的照片一共跨越了 ${number(km)} 公里。$laps";

  @override
  String globeTally(int cities, int countries) =>
      "${number(cities)} 座城市  ·  ${number(countries)} 个国家/地区";

  @override
  String get raceQuestion => "谁在镜头里出镜最多？";

  @override
  String get raceHint => "点一张头像猜猜看。";

  @override
  String racePicked(String name) => "$name？好大胆的猜测";

  @override
  String raceOvertakes(String passer, String passed) =>
      "$passer 反超了 $passed！";

  @override
  String raceWinner(String name) => "$name 出镜最多！";

  @override
  RewindLines get raceCalledIt => (you: "猜得太准了！", me: "我猜中了！");

  @override
  String get raceClose => "差一点点！";

  @override
  String get raceMissed => "今年不是 Ta 哦！";

  @override
  RewindLines get racePick => (you: "你的选择", me: "我的选择");

  @override
  RewindLines boothBilling(int place) => switch (place) {
    0 => (you: "你的年度第一", me: "我的年度第一"),
    1 => (you: "始终伴你左右", me: "始终伴我左右"),
    _ => (
      you: "因为有 Ta，${RewindEdition.year} 更精彩",
      me: "因为有 Ta，${RewindEdition.year} 更精彩",
    ),
  };

  @override
  String boothPhotos(int count) => "今年共 ${number(count)} 张！";

  @override
  RewindLines busiestDayKicker(int day, int month) {
    final onDay = "$month 月 $day 日这一天";
    return (you: "$onDay，你拍下了", me: "$onDay，我拍下了");
  }

  @override
  String get busiestDayLine => "真是难忘的一天！";

  @override
  String newFacesTitle(int count) => "${number(count)} 张新面孔";

  @override
  RewindLines newFacesLine(int count) => (
    you: "今年首次出现在你的相册里。",
    me: "今年首次出现在我的相册里。",
  );

  @override
  String colourName(rust.RewindColour colour) => switch (colour) {
    rust.RewindColour.cherryBomb => "樱桃炸弹",
    rust.RewindColour.tangerinePop => "橘子汽水",
    rust.RewindColour.lemonDrop => "柠檬糖",
    rust.RewindColour.pistachio => "开心果绿",
    rust.RewindColour.berryBlue => "浆果蓝",
    rust.RewindColour.lavenderFizz => "薰衣草紫",
    rust.RewindColour.bubblegum => "泡泡糖粉",
    rust.RewindColour.hotCocoa => "热可可棕",
    rust.RewindColour.marshmallow => "棉花糖白",
    rust.RewindColour.midnightCola => "午夜可乐黑",
  };

  String _colourWord(rust.RewindColour colour) => switch (colour) {
    rust.RewindColour.cherryBomb => "红色",
    rust.RewindColour.tangerinePop => "橙色",
    rust.RewindColour.lemonDrop => "黄色",
    rust.RewindColour.pistachio => "绿色",
    rust.RewindColour.berryBlue => "蓝色",
    rust.RewindColour.lavenderFizz => "紫色",
    rust.RewindColour.bubblegum => "粉色",
    rust.RewindColour.hotCocoa => "棕色",
    rust.RewindColour.marshmallow => "白色",
    rust.RewindColour.midnightCola => "黑色",
  };

  @override
  RewindLines colourLine(int percent, rust.RewindColour colour) => (
    you: "你的照片中有 $percent% 以${_colourWord(colour)}为主调。",
    me: "我的照片中有 $percent% 以${_colourWord(colour)}为主调。",
  );

  @override
  String get favouritesTitle => "你的最爱";

  @override
  String get myFavouritesTitle => "我的最爱";

  @override
  String get myFavouriteTitle => "我的最爱";

  @override
  String get favouritesLine => "值得细细珍藏的回忆。";

  @override
  String get favouriteLine => "值得细细珍藏的一段回忆。";

  @override
  String get favouritesLabel => "你的最爱。$favouritesLine";

  @override
  RewindLines get habitKicker =>
      (you: "你的每周拍照习惯", me: "我的每周拍照习惯");

  @override
  String clockHour(int hour) {
    final twelve = hour % 12 == 0 ? 12 : hour % 12;
    return "${hour < 12 ? "上午" : "下午"} $twelve 点";
  }

  @override
  String habitTitle(int weekday, int hour) =>
      "每${_weekdays[weekday - 1]} ${clockHour(hour)}";

  @override
  RewindLines habitLine(int percent, int weekday) => (
    you: "你今年有 $percent% 的照片拍于${_weekdays[weekday - 1]}。",
    me: "我今年有 $percent% 的照片拍于${_weekdays[weekday - 1]}。",
  );

  @override
  String habitLabel(String title, String line) => "你的每周习惯：$title。$line";

  @override
  String weekdayInitial(int weekday) => _weekdayInitials[weekday - 1];

  @override
  String get crowdFavouriteTitle => "最受欢迎的一张";

  @override
  RewindLines get crowdFavouriteLine =>
      (you: "你获赞最多的照片。", me: "我获赞最多的照片。");

  @override
  String get crowdFavouriteLabel => "最受欢迎的照片。${crowdFavouriteLine.you}";

  @override
  RewindLines get streakKicker =>
      (you: "你的最长连续记录", me: "我的最长连续记录");

  @override
  String checkInsLabel(int count) => "今年\n打卡次数";

  @override
  String ritualsContinuedLabel(int count) => "仍在\n坚持中";

  @override
  String get mostActiveMonthLabel => "最活跃\n月份";

  @override
  String streakLabel({
    required int streak,
    required int checkIns,
    required int month,
    required int continued,
  }) =>
      "你的最长连续打卡记录：${number(streak)}。"
      "今年共打卡 ${number(checkIns)} 次，其中 ${monthName(month)} 最多，"
      "仍有 ${number(continued)} 项习惯在坚持。";

  @override
  RewindLines get mosaicSelf => (you: "你", me: "我");

  @override
  String get familiarFace => "熟悉的面孔";

  @override
  String mosaicMoments(int count) => "共出现于 ${number(count)} 个瞬间。";

  @override
  String get mosaicHint => "轻触或双指缩放探索";

  @override
  RewindBadgeCopy badge(rust.RewindBadge badge) => switch (badge) {
    rust.RewindBadge.sunChaser => (
      title: "追光者",
      pronunciation: "zhuī guāng zhě",
      definition: "总爱拍下日出、日落与黄金时刻光线的人。",
    ),
    rust.RewindBadge.consistencyChamp => (
      title: "坚持冠军",
      pronunciation: "jiān chí guàn jūn",
      definition: "无论晴雨，每个月都在相册里认真打卡的人。",
    ),
    rust.RewindBadge.unpaidPhotographer => (
      title: "义务\n摄影师",
      pronunciation: "yì wù shè yǐng shī",
      definition: "群聊里能有合照全靠 Ta 的幕后英雄。",
    ),
    rust.RewindBadge.mainCharacter => (
      title: "主角光环",
      pronunciation: "zhǔ jué guāng huán",
      definition: "天生爱入镜，有 Ta 的每一帧都更生动。",
    ),
    rust.RewindBadge.earlyBird => (
      title: "早起鸟",
      pronunciation: "zǎo qǐ niǎo",
      definition: "比闹钟更早醒来，比人群更早出门记录清晨。",
    ),
    rust.RewindBadge.nightOwl => (
      title: "夜猫子",
      pronunciation: "yè māo zi",
      definition: "相机拥有丰富多彩夜生活的记录者。",
    ),
    rust.RewindBadge.weekendStar => (
      title: "周末之星",
      pronunciation: "zhōu mò zhī xīng",
      definition: "周一到周五只是彩排，周末才是正式开拍。",
    ),
    rust.RewindBadge.pawparazzi => (
      title: "萌宠狗仔",
      pronunciation: "méng chǒng gǒu zǎi",
      definition: "自家毛孩子的写真数量堪比大明星。",
    ),
    rust.RewindBadge.foodie => (
      title: "美食家",
      pronunciation: "měi shí jiā",
      definition: "每顿饭都要先让手机“尝一口”的人。",
    ),
    rust.RewindBadge.plantParent => (
      title: "绿植家长",
      pronunciation: "lǜ zhí jiā zhǎng",
      definition: "会为每一朵花驻足、向每一片叶问好的人。",
    ),
    rust.RewindBadge.buildingBuff => (
      title: "建筑迷",
      pronunciation: "jiàn zhù mí",
      definition: "总能在拱门、阶梯与天际线里发现美的人。",
    ),
    rust.RewindBadge.screenshotCollector => (
      title: "截图\n收藏家",
      pronunciation: "jié tú shōu cáng jiā",
      definition: "账单、食谱与精彩聊天记录的忠实守护者。",
    ),
    rust.RewindBadge.hobbyHopper => (
      title: "兴趣达人",
      pronunciation: "xìng qù dá rén",
      definition: "多才多艺、爱玩会玩，每隔几个月解锁新热爱。",
    ),
    rust.RewindBadge.indoorKid => (
      title: "宅家玩家",
      pronunciation: "zhái jiā wán jiā",
      definition: "深谙舒适之道，最暖的瞬间都在家里与挚爱共度。",
    ),
    rust.RewindBadge.outOfOffice => (
      title: "在路上",
      pronunciation: "zài lù shàng",
      definition: "今年行李箱几乎没怎么收起来过的探索者。",
    ),
    rust.RewindBadge.fullThrottle => (
      title: "火力全开",
      pronunciation: "huǒ lì quán kāi",
      definition: "闲不下来的行动派，球场、山径与终点线都有身影。",
    ),
    rust.RewindBadge.eventHopper => (
      title: "活动达人",
      pronunciation: "huó dòng dá rén",
      definition: "日程最满的朋友，哪里热闹哪里就有 Ta。",
    ),
    rust.RewindBadge.alwaysRolling => (
      title: "开机不停",
      pronunciation: "kāi jī bù tíng",
      definition: "拍的视频比照片还多，每一帧动态都很珍贵。",
    ),
    rust.RewindBadge.fitCheck => (
      title: "穿搭达人",
      pronunciation: "chuān dā dá rén",
      definition: "从不浪费一套好穿搭，每次造型都认真留念。",
    ),
    rust.RewindBadge.artLover => (
      title: "艺术爱好者",
      pronunciation: "yì shù ài hào zhě",
      definition: "从美术馆到街角，处处都能发现艺术的人。",
    ),
    rust.RewindBadge.limitedEdition => (
      title: "限量版",
      pronunciation: "xiàn liàng bǎn",
      definition: "不轻易按快门，只定格最打动人心的画面。",
    ),
    rust.RewindBadge.happySnapper => (
      title: "随手拍星人",
      pronunciation: "suí shǒu pāi xīng rén",
      definition: "热爱记录万物，因为平凡日常同样闪闪发光。",
    ),
    rust.RewindBadge.openingCredits => (
      title: "故事序章",
      pronunciation: "gù shì xù zhāng",
      definition: "旅程才刚刚开始，序章如此精彩，未来更值得期待。",
    ),
    rust.RewindBadge.guestStar => (
      title: "特邀嘉宾",
      pronunciation: "tè yāo jiā bīn",
      definition: "把快门留给重要时刻，出手便全力以赴。",
    ),
    rust.RewindBadge.mixedBag => (
      title: "百变风格",
      pronunciation: "bǎi biàn fēng gé",
      definition: "无法被单一标签定义，而这正是你最迷人的地方。",
    ),
  };

  @override
  String badgePronunciation(String pronunciation) => "$pronunciation · 名词";

  @override
  String get badgeHeading => "我的照片\n这样形容我";

  @override
  String get badgeHeadingLabel => "我的照片这样形容我";

  @override
  String badgeLabel(String title) => "$title 徽章";

  @override
  String get badgeHint => "双击再次翻转";

  @override
  String get scrapbookPhotos => "拍摄照片";

  @override
  String get scrapbookColour => "年度色彩";

  @override
  String get scrapbookPeople => "常拍人物";

  @override
  String get scrapbookPlaces => "常去地点";

  @override
  String get scrapbookTop => "年度";

  @override
  String get finaleTop => "多棒的";

  @override
  String get finaleBottom => "一年！";

  @override
  String get finaleLabel => "多棒的一年！";

  @override
  String get saveVideo => "保存视频";

  @override
  String get savedVideo => "已保存";

  @override
  String get shareRewind => "分享你的年度回顾";

  @override
  String get endCardTagline => "与恩特照片一起\n回望这一年";

  @override
  String get videoTitle => "正在生成你的视频";

  @override
  List<String> get videoQuips => const [
    "正在倒带回忆胶片",
    "挑选最精彩的瞬间",
    "让小鸭帮忙剪辑中",
    "正在配上背景音乐",
    "细致打磨每一帧",
    "准备滚动片尾字幕",
  ];

  @override
  String get videoPreparing => "正在准备你的照片";

  @override
  String get videoWrapped => "大功告成！";

  @override
  String get videoDone => "全部完成";

  @override
  String get videoAlmostDone => "马上就好";

  @override
  String get videoKeepOpen => "请保持应用在前台，很快就好";

  @override
  String get cancel => "取消";

  @override
  String get alreadySaved => "已保存";

  @override
  String get backingUp => "正在备份至 Ente";

  @override
  String get savedAndBackingUp => "已保存到相册，正在备份至 Ente";
}
