import 'package:flutter/material.dart' hide Text;
import 'package:lifequest/l10n/app_l10n.dart';
import 'package:lifequest/l10n/app_language.dart';
import 'package:lifequest/l10n/locale_store.dart';
import 'package:lifequest/l10n/ui_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifequest/data/app_store.dart';
import 'package:lifequest/data/auth_store.dart';
import 'package:lifequest/data/models.dart';
import 'package:lifequest/main.dart';
import 'package:lifequest/routes.dart';
import 'package:lifequest/screens/pets_screens.dart';
import 'package:lifequest/screens/quick_note_screen.dart';
import 'package:lifequest/screens/life_nodes_screen.dart';
import 'package:lifequest/screens/me_screen.dart';
import 'package:lifequest/screens/workout_screen.dart';
import 'package:lifequest/theme.dart';
import 'package:lifequest/widgets/common.dart';
import 'package:lifequest/widgets/reset_button.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder findText(String text) => find.byWidgetPredicate(
  (widget) =>
      widget is Text &&
      (widget.data == text ||
          (widget.translate
                  ? L10n.instance.t(widget.data ?? '')
                  : widget.data ?? '') ==
              text),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('首次启动会装好一本完整的初始手账', () async {
    SharedPreferences.setMockInitialValues({});
    final store = AppStore();
    await store.load();

    expect(store.loaded, isTrue);
    expect(store.dishes, isNotEmpty);
    expect(store.packingTotal, 17);
    expect(store.pets, isNotEmpty);
    expect(store.visitedCount, 9);
    expect(store.noteBook.pages.length, 4);
  });

  test('日常操作会正确修改手账数据', () async {
    SharedPreferences.setMockInitialValues({});
    final store = AppStore();
    await store.load();

    final doneBefore = store.packingDone;
    store.togglePackingItem('pack-carry', 'pack-lipstick');
    expect(store.packingDone, doneBefore + 1);

    store.toggleCity('北京');
    expect(store.visitedCount, 10);

    final today = DateTime.now();
    store.addEvent(NodeEvent(id: 'test-node', date: today, title: '今天的一件小事'));
    expect(store.eventsOn(today), isNotEmpty);

    store.addDish(
      Dish(id: 'test-dish', name: '测试菜', category: '素菜', art: 'veg'),
    );
    expect(store.dishes.first.name, '测试菜');

    store.setNotePage(0, '写一点测试文字');
    expect(store.noteBook.pages.first, '写一点测试文字');
  });

  test('本地账号加盐保存密码，并支持登录与退出', () async {
    SharedPreferences.setMockInitialValues({});
    final auth = AuthStore();
    await auth.load();
    expect(auth.hasAccounts, isFalse);

    final error = await auth.register(
      username: '小岛酱',
      password: 'secret123',
      confirm: 'secret123',
    );
    expect(error, isNull);
    expect(auth.currentUser, '小岛酱');

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('lifequest_accounts_v1') ?? '';
    expect(raw.contains('secret123'), isFalse);
    expect(raw.contains('hash'), isTrue);

    await auth.logout();
    expect(auth.loggedIn, isFalse);
    expect(await auth.login(username: '小岛酱', password: 'wrong123'), isNotNull);
    expect(await auth.login(username: '小岛酱', password: 'secret123'), isNull);
  });

  test('每个账号的数据互不干扰', () async {
    SharedPreferences.setMockInitialValues({});
    final first = AppStore(
      storageKey: AuthStore.dataKeyFor('a'),
      nameHint: 'a',
    );
    await first.load();
    expect(first.userName, 'a');
    first.setUserName('小岛');
    await first.flush();

    final second = AppStore(
      storageKey: AuthStore.dataKeyFor('b'),
      nameHint: 'b',
    );
    await second.load();
    expect(second.userName, 'b');

    final reload = AppStore(
      storageKey: AuthStore.dataKeyFor('a'),
      nameHint: 'a',
    );
    await reload.load();
    expect(reload.userName, '小岛');
    first.dispose();
    second.dispose();
    reload.dispose();
  });

  testWidgets('新用户可以注册并进入生活首页', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final auth = AuthStore();
    await auth.load();
    await tester.pumpWidget(LifeQuestApp(auth: auth));
    await tester.pump(const Duration(milliseconds: 900));

    expect(findText('人生副本'), findsOneWidget);
    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(3));

    await tester.enterText(fields.at(0), '测试小岛');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.enterText(fields.at(2), 'secret123');
    final submit = findText('创建本地账号');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 600));

    expect(auth.currentUser, '测试小岛');
    expect(findText('生活'), findsWidgets);
  });

  testWidgets('随手记可以切换四个模板', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = AppStore();
    await store.load();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppStore>.value(
        value: store,
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const QuickNoteScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (var i = 1; i < 4; i++) {
      final label = '模板${i + 1}';
      await tester.tap(findText(label));
      await tester.pumpAndSettle();
      expect(store.noteBook.template, i, reason: '点击 $label 后应切换到模板 $i');
    }
    store.dispose();
  });

  testWidgets('可以新增一只宠物', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = AppStore();
    await store.load();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppStore>.value(
        value: store,
        child: MaterialApp(
          theme: buildAppTheme(),
          onGenerateRoute: AppRoutes.onGenerateRoute,
          home: const PetsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(HandFab));
    await tester.pumpAndSettle();
    expect(findText('新增宠物'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '小满');
    await tester.tap(findText('保存'));
    await tester.pumpAndSettle();

    expect(store.pets.length, 2);
    expect(findText('小满'), findsOneWidget);
    store.dispose();
  });

  test('成就和纪念日可以增删并存档', () async {
    SharedPreferences.setMockInitialValues({});
    final store = AppStore();
    await store.load();
    expect(store.achievements, isNotEmpty);
    final achievementCount = store.achievements.length;

    store.addAchievement(
      Achievement(
        id: 'achv-test',
        title: '测试奖牌',
        date: DateTime(2026, 1, 2),
        level: 2,
      ),
    );
    store.addAnniversary(
      Anniversary(id: 'anniv-test', title: '测试纪念日', date: DateTime(2020, 5, 1)),
    );
    await store.flush();

    final reload = AppStore();
    await reload.load();
    expect(reload.achievements.length, achievementCount + 1);
    expect(reload.achievements.any((item) => item.id == 'achv-test'), isTrue);
    expect(reload.anniversaries.any((item) => item.id == 'anniv-test'), isTrue);

    for (final item in [...reload.achievements]) {
      reload.deleteAchievement(item.id);
    }
    await reload.flush();
    final cleared = AppStore();
    await cleared.load();
    expect(cleared.achievements, isEmpty);

    store.dispose();
    reload.dispose();
    cleared.dispose();
  });

  testWidgets('人生节点可以切换到成就墙和纪念日', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = AppStore();
    await store.load();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppStore>.value(
        value: store,
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const LifeNodesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(findText('成就墙'));
    await tester.pumpAndSettle();
    expect(findText('荣誉展览墙'), findsOneWidget);

    await tester.tap(findText('纪念日'));
    await tester.pumpAndSettle();
    expect(findText('纪念日'), findsWidgets);
    expect(findText('来到这座城市'), findsOneWidget);

    store.dispose();
  });

  testWidgets('运动健身可以一键清空并恢复示例数据', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = AppStore();
    await store.load();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppStore>.value(
        value: store,
        child: MaterialApp(theme: buildAppTheme(), home: const WorkoutScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ResetButton));
    await tester.pumpAndSettle();
    expect(findText('运动健身 · 一键重置'), findsOneWidget);

    await tester.tap(findText('清空全部记录'));
    await tester.pumpAndSettle();
    await tester.tap(findText('清空'));
    await tester.pump(const Duration(seconds: 3));
    expect(store.workouts, isEmpty);

    await tester.tap(find.byType(ResetButton));
    await tester.pumpAndSettle();
    await tester.tap(findText('恢复示例数据'));
    await tester.pump(const Duration(seconds: 3));
    expect(store.workouts, isNotEmpty);
    store.dispose();
  });

  testWidgets('我的头像可以自主更换', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = AppStore();
    await store.load();
    final auth = AuthStore();
    await auth.load();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppStore>.value(value: store),
          ChangeNotifierProvider<AuthStore>.value(value: auth),
        ],
        child: MaterialApp(theme: buildAppTheme(), home: const MeScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(store.avatarKind, 'cat');

    await tester.tap(find.byType(PetAvatar).first);
    await tester.pumpAndSettle();
    expect(findText('换一个头像'), findsOneWidget);

    await tester.tap(find.byType(PetAvatar).at(9));
    await tester.pumpAndSettle();
    expect(store.avatarKind, 'dog');
    expect(store.avatarIndex, 0);
    store.dispose();
  });

  testWidgets('语言可以在四种语言之间切换', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = AppStore();
    await store.load();

    Future<void> pumpScreen() async {
      await tester.pumpWidget(
        ChangeNotifierProvider<AppStore>.value(
          value: store,
          child: MaterialApp(
            theme: buildAppTheme(),
            home: const WorkoutScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await LocaleStore.instance.setLanguage(AppLanguage.zh);
    await pumpScreen();
    expect(findText('运动健身'), findsOneWidget);

    await LocaleStore.instance.setLanguage(AppLanguage.en);
    await pumpScreen();
    expect(findText('Workout'), findsOneWidget);

    await LocaleStore.instance.setLanguage(AppLanguage.th);
    await pumpScreen();
    expect(findText('ออกกำลังกาย'), findsOneWidget);

    await LocaleStore.instance.setLanguage(AppLanguage.fa);
    await pumpScreen();
    expect(findText('ورزش'), findsOneWidget);

    await LocaleStore.instance.setLanguage(AppLanguage.zh);
    store.dispose();
  });

  testWidgets('设置页提供四种语言可以选', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = AppStore();
    await store.load();
    final auth = AuthStore();
    await auth.load();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppStore>.value(value: store),
          ChangeNotifierProvider<AuthStore>.value(value: auth),
        ],
        child: MaterialApp(theme: buildAppTheme(), home: const SettingsPage()),
      ),
    );
    await tester.pumpAndSettle();

    for (final label in ['中文', 'English', 'ไทย', 'فارسی']) {
      expect(findText(label), findsOneWidget);
    }
    store.dispose();
  });

  testWidgets('日期和带变量的句子也会本地化', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocaleStore.instance.setLanguage(AppLanguage.en);

    expect(L10n.instance.t('2026 年 12 月 21 日'), '2026 / 12 / 21');
    expect(
      L10n.instance.t('第 2 个纪念日 · 还有 30 天'),
      'Anniversary #2 · 30 days to go',
    );
    expect(L10n.instance.t('周Mon'), 'Mon');

    await LocaleStore.instance.setLanguage(AppLanguage.zh);
  });

  testWidgets('切换语言后整个应用会刷新成新语言', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final auth = AuthStore();
    await auth.load();
    await auth.register(
      username: '语言测试',
      password: 'secret123',
      confirm: 'secret123',
    );
    await tester.pumpWidget(LifeQuestApp(auth: auth));
    await tester.pump(const Duration(seconds: 2));

    await LocaleStore.instance.setLanguage(AppLanguage.en);
    await tester.pump(const Duration(seconds: 1));
    expect(findText('Life'), findsWidgets);

    await tester.pump(const Duration(seconds: 5));
    await LocaleStore.instance.setLanguage(AppLanguage.zh);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('波斯语会把界面切换成从右到左', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final auth = AuthStore();
    await auth.load();
    await LocaleStore.instance.setLanguage(AppLanguage.fa);
    await tester.pumpWidget(LifeQuestApp(auth: auth));
    await tester.pump(const Duration(milliseconds: 900));

    final element = tester.element(find.byType(Text).first);
    expect(Directionality.of(element), TextDirection.rtl);

    await LocaleStore.instance.setLanguage(AppLanguage.zh);
  });
}
