import 'dart:ui';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'data/app_store.dart';
import 'data/auth_store.dart';
import 'l10n/app_l10n.dart';
import 'l10n/locale_store.dart';
import 'l10n/ui_text.dart';
import 'routes.dart';
import 'screens/login_screen.dart';
import 'screens/root_shell.dart';
import 'services/app_errors.dart';
import 'theme.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.paper,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppErrors.report(details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppErrors.report(error, stack);
    return true;
  };

  final auth = AuthStore();
  await auth.load();
  await LocaleStore.instance.load();
  runApp(LifeQuestApp(auth: auth));
}

class LifeQuestApp extends StatefulWidget {
  const LifeQuestApp({super.key, required this.auth});

  final AuthStore auth;

  @override
  State<LifeQuestApp> createState() => _LifeQuestAppState();
}

class _LifeQuestAppState extends State<LifeQuestApp> {
  AppStore? _store;
  String? _storeUser;
  String? _loadingUser;

  @override
  void initState() {
    super.initState();
    widget.auth.addListener(_handleAuth);
    LocaleStore.instance.addListener(_handleLanguage);
    _handleAuth();
  }

  @override
  void dispose() {
    widget.auth.removeListener(_handleAuth);
    LocaleStore.instance.removeListener(_handleLanguage);
    _store?.dispose();
    super.dispose();
  }

  void _handleLanguage() {
    if (mounted) setState(() {});
  }

  void _handleAuth() {
    final user = widget.auth.currentUser;
    if (user == null) {
      _loadingUser = null;
      final old = _store;
      if (old == null && _storeUser == null) return;
      setState(() {
        _store = null;
        _storeUser = null;
      });
      old?.dispose();
      return;
    }
    if (_storeUser == user || _loadingUser == user) return;
    _loadStore(user);
  }

  Future<void> _loadStore(String user) async {
    _loadingUser = user;
    final store = AppStore(
      storageKey: AuthStore.dataKeyFor(user),
      legacyKey: user == widget.auth.firstAccount
          ? AuthStore.legacyDataKey
          : null,
      nameHint: user,
    );
    await store.load();
    if (!mounted || widget.auth.currentUser != user) {
      store.dispose();
      return;
    }
    final old = _store;
    setState(() {
      _store = store;
      _storeUser = user;
      _loadingUser = null;
    });
    if (old != null) old.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.auth.currentUser;
    final language = LocaleStore.instance.language;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthStore>.value(value: widget.auth),
        if (_store != null)
          ChangeNotifierProvider<AppStore>.value(value: _store!),
      ],
      child: MaterialApp(
        key: ValueKey('lifequest-${language.code}'),
        onGenerateTitle: (context) => L10n.instance.t('LifeQuest 人生副本'),
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        locale: Locale(language.code),
        supportedLocales: const [
          Locale('zh'),
          Locale('en'),
          Locale('th'),
          Locale('fa'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        scaffoldMessengerKey: appMessengerKey,
        builder: (context, child) => MobileViewport(child: child!),
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: user == null
            ? const LoginScreen()
            : AnimatedSwitcher(
                duration: const Duration(milliseconds: 420),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(
                      begin: .992,
                      end: 1,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: _store == null
                    ? const _LoadingPage(key: ValueKey('loading'))
                    : const RootShell(key: ValueKey('shell')),
              ),
      ),
    );
  }
}

class _LoadingPage extends StatelessWidget {
  const _LoadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeOut,
          builder: (context, value, child) => Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 8 * (1 - value)),
              child: child,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: AppColors.lavender,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF2A2620),
                    width: 1.2,
                  ),
                ),
                child: const Center(child: HandIcon('home-f', size: 32)),
              ),
              const SizedBox(height: 18),
              const Text('正在打开你的副本…', style: AppText.small),
              const SizedBox(height: 14),
              const SizedBox(
                width: 120,
                child: LinearProgressIndicator(
                  minHeight: 3,
                  backgroundColor: AppColors.line,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Windows / 网页端保持移动端纵向逻辑，只把内容收在中间的窄栏里。
class MobileViewport extends StatelessWidget {
  const MobileViewport({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width <= 480) return child;
        final frameWidth = width > 860 ? 860.0 : width;

        return Stack(
          children: [
            const Positioned.fill(
              child: ColoredBox(color: AppColors.paperDeep),
            ),
            if (width > 1000) ...[
              Positioned(
                left: 42,
                top: 78,
                child: IgnorePointer(
                  child: Floating(
                    amplitude: 6,
                    duration: const Duration(seconds: 9),
                    child: const HandIcon(
                      'sun',
                      size: 54,
                      color: Color(0x33C9A64B),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 46,
                top: 190,
                child: IgnorePointer(
                  child: Floating(
                    amplitude: 5,
                    duration: const Duration(seconds: 11),
                    rotation: .025,
                    child: const HandIcon(
                      'cloud',
                      size: 78,
                      color: Color(0x2E2A2620),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 74,
                bottom: 96,
                child: IgnorePointer(
                  child: Floating(
                    amplitude: 3,
                    duration: const Duration(seconds: 6),
                    delay: const Duration(seconds: 1),
                    child: const HandIcon(
                      'sparkle',
                      size: 22,
                      color: Color(0x44C9A64B),
                    ),
                  ),
                ),
              ),
            ],
            Center(
              child: Container(
                width: frameWidth,
                height: constraints.maxHeight,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.paper,
                  border: Border.symmetric(
                    vertical: BorderSide(
                      color: Colors.black.withValues(alpha: .06),
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .07),
                      blurRadius: 40,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: child,
              ),
            ),
          ],
        );
      },
    );
  }
}
