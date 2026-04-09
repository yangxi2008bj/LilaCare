import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../providers/settings_store.dart';

/// Minimal i18n: Chinese + English.
class S {
  final String _lang;
  const S._(this._lang);

  factory S.of(BuildContext context) {
    final lang = context.watch<SettingsStore>().locale.languageCode;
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

  // ---- Dashboard ----
  String get hello => _t('你好，', 'Hello, ');
  String get todayMeals => _t('今日进餐', 'Meals today');
  String get growthRecords => _t('生长记录', 'Growth records');
  String get addDiet => _t('记一笔饮食', 'Log diet');
  String get addGrowth => _t('记生长', 'Log growth');
}
