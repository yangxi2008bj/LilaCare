import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../providers/settings_store.dart';

/// Minimal i18n: Chinese + English.
class S {
  final String _lang;
  const S._(this._lang);

  factory S.of(BuildContext context) {
    // 使用 read 而非 watch：S.of 既在 build 内调用，也在事件回调（build 之外）
    // 调用（如按钮 onPressed 里打开弹窗），watch 在 build 之外会抛断言异常。
    final lang = context.read<SettingsStore>().locale.languageCode;
    return S._(lang);
  }

  factory S.fromLocale(Locale locale) => S._(locale.languageCode);

  String _t(String zh, String en) => _lang == 'en' ? en : zh;

  // ---- Navigation ----
  String get home => _t('首页', 'Home');
  String get diet => _t('饮食', 'Diet');
  String get growth => _t('生长', 'Growth');
  String get insights => _t('洞察', 'Insights');
  String get more => _t('更多', 'More');

  // ---- Common actions ----
  String get save => _t('保存', 'Save');
  String get cancel => _t('取消', 'Cancel');
  String get confirm => _t('确定', 'OK');
  String get delete => _t('删除', 'Delete');
  String get edit => _t('编辑', 'Edit');
  String get add => _t('添加', 'Add');

  // ---- More tab ----
  String get currentAccount => _t('当前账号（数据按账号存在本机）', 'Current account (data stored locally)');
  String get babyProfile => _t('宝宝档案', 'Baby Profile');
  String get milestones => _t('里程碑', 'Milestones');
  String get vaccination => _t('疫苗', 'Vaccination');
  String get settings => _t('设置', 'Settings');
  String get signOut => _t('退出登录', 'Sign Out');
  String get signOutDesc => _t('本账号数据仍保留在本机，下次登录可继续', 'Data is kept locally; you can sign in again later');
  String get signOutConfirm => _t('退出登录？', 'Sign out?');
  String get signOutBody => _t('不会删除已保存的宝宝与记录，仅退出当前会话。', 'This won\'t delete saved data, only ends the current session.');
  String get clearData => _t('清除当前账号数据', 'Clear Account Data');
  String get clearDataDesc => _t('删除当前登录用户下的宝宝与全部记录，不可恢复', 'Delete baby profile and all records. Cannot be undone.');
  String get clearDataConfirm => _t('确认清除？', 'Confirm clear?');
  String get clearDataBody => _t('将删除当前账号在本机的宝宝档案、生长与饮食记录。', 'This will delete baby profile, growth and diet records for this account.');
  String get clear => _t('清除', 'Clear');

  // ---- Password verification ----
  String get verifyPassword => _t('验证密码', 'Verify Password');
  String get verifyPasswordHint => _t('请输入登录密码以修改宝宝档案', 'Enter your login password to edit baby profile');
  String get passwordLabel => _t('登录密码', 'Password');
  String get passwordWrong => _t('密码错误，请重试', 'Incorrect password, please try again');

  // ---- Milestones ----
  String get milestonesTitle => _t('成长里程碑', 'Milestones');
  String get addMilestone => _t('添加自定义里程碑', 'Add Custom Milestone');
  String get milestoneName => _t('里程碑名称', 'Milestone name');
  String get pickDate => _t('选择日期', 'Pick a date');
  String get achieved => _t('已达成', 'Achieved');
  String get notYet => _t('未达成', 'Not yet');

  // ---- Vaccination ----
  String get vaccinationTitle => _t('疫苗接种', 'Vaccination');
  String get doseN => _t('第 %d 剂', 'Dose %d');
  String get recorded => _t('已接种', 'Done');
  String get pending => _t('待接种', 'Pending');
  String get tapToRecord => _t('点击记录接种日期', 'Tap to record date');
  String get removeRecord => _t('取消记录', 'Remove record');

  // ---- Settings ----
  String get settingsTitle => _t('设置', 'Settings');
  String get general => _t('通用', 'General');
  String get reminders => _t('提醒通知', 'Reminders');
  String get remindersDesc => _t('疫苗接种、体检提醒', 'Vaccination & checkup reminders');
  String get language => _t('语言', 'Language');
  String get chinese => _t('简体中文', 'Chinese');
  String get english => _t('English', 'English');
  String get darkMode => _t('深色模式', 'Dark Mode');
  String get followSystem => _t('跟随系统', 'Follow system');
  String get lightMode => _t('浅色模式', 'Light');
  String get darkModeOn => _t('深色模式', 'Dark');
  String get data => _t('数据', 'Data');
  String get backup => _t('备份数据', 'Backup');
  String get backupDesc => _t('导出到本地', 'Export locally');
  String get restore => _t('恢复数据', 'Restore');
  String get restoreDesc => _t('从备份恢复', 'Restore from backup');
  String get about => _t('关于', 'About');
  String get aboutApp => _t('关于 LilaCare', 'About LilaCare');
  String get privacy => _t('隐私政策', 'Privacy Policy');
  String get upcomingReminders => _t('近期提醒', 'Upcoming Reminders');
  String get noUpcoming => _t('近期无待办提醒', 'No upcoming reminders');
  String get overdue => _t('已到期', 'Overdue');
  String get upcoming => _t('即将到期', 'Upcoming');

  // ---- Diet ----
  String get dietRecords => _t('饮食记录', 'Diet Records');
  String get todayDietSummary => _t('今日饮食小结', 'Today\'s Diet Summary');
  String get recordOverview => _t('记录概览', 'Overview');
  String get whoTipsForAge => _t('WHO 建议（适龄）', 'WHO tips (age-appropriate)');
  String get tipsFromTodayRecords => _t('结合今日记录的提示', 'Tips based on today\'s records');
  String get moreTipsHint => _t('记录增多后，这里会结合月龄与当餐类型给出参考提示。', 'As you log more, tips based on age and meal type will appear here.');
  String get dietSummaryDisclaimer => _t('以上供家庭养育参考，不构成医疗诊断；个体差异大，以儿保与医生意见为准。', 'For parenting reference only, not a medical diagnosis; individual variation is large, defer to your pediatrician.');

  // ---- Diet tab ----
  String get dietHint => _t('还没有记录\n母乳/配方奶请填写毫升数；其他类型可填文字描述', 'No records yet.\nEnter milk volume in ml; use text for other food types.');
  String get addDietRecordFor => _t('添加 · ', 'Add ');
  String get feedingTime => _t('进食时间', 'Time');
  String get milkAmount => _t('奶量（ml）', 'Milk amount (ml)');
  String get milkAmountHint => _t('仅填数字，例如 120（上限 300）', 'Numbers only, e.g. 120 (max 300)');
  String get pleaseFillMilkAmount => _t('请填写奶量（毫升，仅数字）', 'Please enter milk amount (ml, numbers only)');
  String get pleaseFillPositiveMilkAmount => _t('请输入大于 0 的整数毫升', 'Please enter a positive integer for ml');
  String get milkAmountTooLarge => _t('单次奶量通常不超过 300 ml，请确认后重新输入', 'A single feeding usually does not exceed 300 ml. Please confirm and re-enter');
  String get foodAmountDesc => _t('食量说明', 'Food amount description');
  String get foodAmountHint => _t('例如：半碗米粉、2 勺肉泥', 'E.g., half bowl of rice cereal, 2 spoons of meat paste');
  String get pleaseFillFoodAmount => _t('请填写食量描述，例如 半碗米粉、半根香蕉', 'Please describe the food amount, e.g., half bowl of rice cereal, half a banana');

  // ---- Dashboard ----
  String get hello => _t('你好，', 'Hello, ');
  String get todayMeals => _t('今日进餐', 'Meals today');
  String get growthRecords => _t('生长记录', 'Growth records');
  String get addDiet => _t('记一笔饮食', 'Log diet');
  String get addGrowth => _t('记生长', 'Log growth');
  String get whoSummaryTitle => _t('WHO 生长与喂养摘要', 'WHO Growth & Feeding Summary');
  String get weightReference => _t('体重参考', 'Weight ref.');
  String get lengthReference => _t('身长/身高参考', 'Length/Height ref.');
  String get withYourRecords => _t('结合您的记录', 'Based on your records');
  String get feedingSuggestions => _t('进食建议', 'Feeding tips');
  String get growthAndMeasurement => _t('生长与测量', 'Growth & measurement');
  String get whoDisclaimer => _t(
      '以上为科普性摘要，依据 WHO Child Growth Standards 中位数简化计算，不等同临床诊断。若担心生长或营养，请咨询儿科或儿保医生。',
      'This is an informational summary based on a simplified median calculation from WHO Child Growth Standards; it is not a clinical diagnosis. If you are concerned about growth or nutrition, consult a pediatrician.');
  String get tips => _t('小提示', 'Tips');
  String get dashboardTip => _t(
      '坚持在「生长」里记测量、在「饮食」里打卡，曲线会更清晰；「洞察」里可生成文字解读。',
      'Keep logging measurements in Growth and meals in Diet for clearer curves; generate a written reading in Insights.');
  String medianSubtitle(String age, String sex) =>
      _t('$age · $sex · WHO 标准中位数（P50）', '$age · $sex · WHO median (P50)');
  String timesUnit(int n) => _t('$n 次', '$n');
  String recordsUnit(int n) => _t('$n 条', '$n');


  // ---- Growth tab ----
  String get growthCurve => _t('生长曲线', 'Growth Curve');
  String get addMeasurement => _t('新增测量', 'Add Measurement');
  String get growthChartHint =>
      _t('至少 2 次有体重的记录即可看到趋势折线。\n身高、头围可随时补充。', 'At least 2 weight records are needed to see the trend line.\nHeight and head circumference can be added at any time.');
  String get history => _t('历史', 'History');
  String get noMeasurementData => _t('暂无测量数据', 'No measurement data yet');
  String get headCircumference => _t('头围', 'Head Circ.');
  String get date => _t('日期', 'Date');
  String get weightKg => _t('体重 (kg)', 'Weight (kg)');
  String get heightCm => _t('身高 (cm)', 'Height (cm)');
  String get headCm => _t('头围 (cm)', 'Head Circ. (cm)');
  String get pleaseFillOne => _t('请至少填写一项', 'Please fill at least one item');
  String get deleteRecordConfirm => _t('删除这条记录？', 'Delete this record?');
  String get deleteRecordBody => _t('删除后无法恢复。', 'This cannot be undone.');

  // ---- Common (edit / actions) ----
  String get editMeasurement => _t('编辑测量', 'Edit Measurement');
  String get editDietRecordFor => _t('编辑 · ', 'Edit ');
  String get swipeToDelete => _t('左滑可删除', 'Swipe left to delete');

  // ---- Diet meal types ----
  String get mealBreastMilk => _t('母乳', 'Breast milk');
  String get mealFormula => _t('配方奶', 'Formula');
  String get mealSolid => _t('辅食', 'Solid food');
  String get mealSnack => _t('点心', 'Snack');
  String get mealWater => _t('水 / 稀释饮品', 'Water / drink');
  String mealLabel(DietMealTypeName t) => switch (t) {
        DietMealTypeName.breastMilk => mealBreastMilk,
        DietMealTypeName.formula => mealFormula,
        DietMealTypeName.solid => mealSolid,
        DietMealTypeName.snack => mealSnack,
        DietMealTypeName.water => mealWater,
      };

  // ---- Growth chart ----
  String get weightTrend => _t('体重趋势', 'Weight Trend');
  String get lengthTrend => _t('身长/身高趋势', 'Length/Height Trend');
  String get referenceCurves => _t('WHO 参考百分位', 'WHO Reference Percentiles');
  String get yourRecord => _t('宝宝记录', 'Baby\'s record');
  String get percentileForBoys => _t('男孩百分位', 'Percentiles (boys)');
  String get percentileForGirls => _t('女孩百分位', 'Percentiles (girls)');
  String get needTwoWeightPoints => _t('至少 2 次体重记录后显示趋势', 'Add at least 2 weight records to see the trend');
  String percentileOfRecord(String p) => _t('当前约 $p', 'Around $p');

  // ---- Insights ----
  String get insightsTitle => _t('成长洞察', 'Growth Insights');
  String get insightsIntro => _t('综合生长测量、饮食、发育里程碑、疫苗与体检记录，由大模型生成个性化解读。', 'Combining growth, diet, milestones, vaccination and checkup records, an AI model generates a personalized reading.');
  String get generateAnalysis => _t('生成分析', 'Generate Analysis');
  String get analyzing => _t('分析中…', 'Analyzing…');
  String get smartReading => _t('智能解读', 'Smart Reading');
  String get basicReading => _t('基础解读', 'Basic Reading');
  String get suggestions => _t('建议', 'Suggestions');
  String get backendHint => _t('请确认已启动后端（见项目 backend/README），\n模拟器默认连接 10.0.2.2:8000。', 'Make sure the backend is running (see backend/README).\nEmulator connects to 10.0.2.2:8000 by default.');
  String get saveFailed => _t('保存失败，请稍后重试', 'Save failed, please try again later');
  String get regenerateAnalysis => _t('重新分析', 'Re-analyze');
  String lastAnalyzedAt(String time) => _t('上次分析：$time', 'Last analyzed: $time');

  // ---- Onboarding ----
  String get onboardTitle => _t('先认识一下\n小宝宝吧', 'Let\'s get to know\nyour little one');
  String get onboardIntro => _t('用于计算月龄、生长曲线与饮食记录上下文。信息仅存于本机。', 'Used to calculate age, growth curves and diet context. Data stays on this device.');
  String get nickname => _t('昵称', 'Nickname');
  String get nicknameHint => _t('例如：果果', 'e.g., Guoguo');
  String get gender => _t('性别', 'Gender');
  String get boy => _t('男孩', 'Boy');
  String get girl => _t('女孩', 'Girl');
  String get birthDate => _t('出生日期', 'Date of birth');
  String get startRecording => _t('开始记录', 'Start');
  String get pleaseFillNickname => _t('请填写宝宝昵称', 'Please enter a nickname');

  // ---- Age labels ----
  String bornDaysAgo(int d) => _t('出生第 $d 天', 'Day $d');
  String aboutMonths(int m) => _t('约 $m 个月', 'About $m months');
  String aboutYears(int y, int m) => m > 0
      ? _t('约 $y 岁 $m 个月', 'About ${y}y ${m}m')
      : _t('约 $y 岁', 'About ${y}y');

  // ---- Login / Auth ----
  String get login => _t('登录', 'Sign In');
  String get register => _t('注册', 'Sign Up');
  String get loginTagline => _t('0–2 岁饮食与生长记录\n登录后数据仅保存在本机，并按账号隔离', 'Diet & growth tracking for ages 0–2.\nData is stored locally on this device, isolated per account.');
  String get username => _t('用户名', 'Username');
  String get usernameHint => _t('至少 2 个字', 'At least 2 characters');
  String get password => _t('密码', 'Password');
  String get passwordHint => _t('至少 4 位', 'At least 4 characters');
  String get confirmPassword => _t('确认密码', 'Confirm password');
  String get registerAndEnter => _t('注册并进入', 'Sign up & continue');
  String get enterUserAndPass => _t('请输入用户名和密码', 'Please enter username and password');
  String get enterUsername => _t('请输入用户名', 'Please enter a username');
  String get enterPassword => _t('请输入密码', 'Please enter a password');
  String get usernameTooShort => _t('用户名至少 2 个字', 'Username must be at least 2 characters');
  String get passwordTooShort => _t('密码至少 4 位', 'Password must be at least 4 characters');
  String get enterPasswordAgain => _t('请再次输入密码以确认', 'Please re-enter the password to confirm');
  String get passwordMismatch => _t('两次输入的密码不一致，请重新确认', 'The passwords do not match, please try again');
  String get operationFailed => _t('操作失败，请稍后重试', 'Operation failed, please try again later');
  String get userNotFound => _t('该用户名尚未注册，请检查拼写，或切换到「注册」创建账号', 'This username is not registered. Check the spelling or switch to Sign Up to create an account');
  String get goRegister => _t('去注册', 'Sign up');
  String get wrongPassword => _t('密码不正确，请重新输入', 'Incorrect password, please try again');
  String get networkError => _t('无法连接服务器，请确认后端服务已启动后重试', 'Cannot reach the server. Make sure the backend is running and try again');
  String get usernameTooShortRetry => _t('用户名至少 2 个字，请重新输入', 'Username must be at least 2 characters, please try again');
  String get passwordTooShortRetry => _t('密码至少 4 位，请设置更长的密码', 'Password must be at least 4 characters, please choose a longer one');
  String get usernameTaken => _t('该用户名已被注册，请更换用户名，或直接登录', 'This username is taken. Choose another one or sign in instead');
  String get goLogin => _t('去登录', 'Sign in');
}

/// 供 [S.mealLabel] 使用的餐次类型枚举（与 DietMealType 一一对应，避免 strings 反向依赖 model）。
enum DietMealTypeName { breastMilk, formula, solid, snack, water }
