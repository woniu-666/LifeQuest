import 'dart:math';

import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';
import '../l10n/app_l10n.dart';
import 'package:provider/provider.dart';

import '../data/auth_store.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.initialRegister});

  /// 为空时按是否已有账号自动决定；预览和测试可以强制指定。
  final bool? initialRegister;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _user = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  late final AnimationController _intro;
  late final AnimationController _shake;

  late bool _register;
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _register =
        widget.initialRegister ??
        context.read<AuthStore>().hasAccounts == false;
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 760),
    )..forward();
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void dispose() {
    _intro.dispose();
    _shake.dispose();
    _user.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _switchMode(bool register) {
    if (_register == register) return;
    setState(() {
      _register = register;
      _error = null;
    });
    _formKey.currentState?.reset();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) {
      _shake.forward(from: 0);
      return;
    }
    setState(() => _busy = true);
    final auth = context.read<AuthStore>();
    final error = _register
        ? await auth.register(
            username: _user.text,
            password: _password.text,
            confirm: _confirm.text,
          )
        : await auth.login(username: _user.text, password: _password.text);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _busy = false;
        _error = error;
      });
      _shake.forward(from: 0);
      return;
    }
    showToast(
      context,
      _register ? '账号已经建好，欢迎来到人生副本' : '欢迎回来，${auth.currentUser}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0, .8, curve: Curves.easeOut),
    );
    final slide = Tween<Offset>(
      begin: const Offset(0, .045),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _intro, curve: Curves.easeOutCubic));

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Stack(
          children: [
            const _LoginBackdrop(),
            FadeTransition(
              opacity: fade,
              child: SlideTransition(
                position: slide,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 18),
                      Center(
                        child: Container(
                          width: 86,
                          height: 86,
                          decoration: BoxDecoration(
                            color: AppColors.lavender,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF2A2620),
                              width: 1.3,
                            ),
                          ),
                          child: const Center(
                            child: HandIcon('home-f', size: 38),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        '人生副本',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'CartoonTitle',
                          fontSize: 33,
                          fontWeight: FontWeight.w400,
                          color: AppColors.ink,
                          letterSpacing: 2.5,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        '按自己喜欢的方式，慢慢记录',
                        textAlign: TextAlign.center,
                        style: AppText.sub,
                      ),
                      const SizedBox(height: 26),
                      AnimatedBuilder(
                        animation: _shake,
                        builder: (context, child) {
                          final t = _shake.value;
                          final dx = t == 0
                              ? 0.0
                              : sin(t * pi * 5) * (1 - t) * 8;
                          return Transform.translate(
                            offset: Offset(dx, 0),
                            child: child,
                          );
                        },
                        child: _buildCard(),
                      ),
                      const SizedBox(height: 18),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          HandIcon('info', size: 13, color: AppColors.muted),
                          SizedBox(width: 6),
                          Text('本地账号 · 密码只保存加密摘要，不上传', style: AppText.tiny),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .66),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFDED7C6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ModeSwitch(register: _register, onChanged: _switchMode),
            const SizedBox(height: 18),
            AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Column(
                children: [
                  _AuthField(
                    controller: _user,
                    label: '用户名',
                    hint: '3-16 位，中文 / 字母 / 数字',
                    icon: 'user',
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      final error = context.read<AuthStore>().validateName(
                        value ?? '',
                      );
                      return error == null ? null : L10n.instance.t(error);
                    },
                  ),
                  const SizedBox(height: 12),
                  _AuthField(
                    controller: _password,
                    label: '密码',
                    hint: '至少 6 位',
                    icon: 'ledger',
                    obscure: _obscure,
                    textInputAction: _register
                        ? TextInputAction.next
                        : TextInputAction.done,
                    onSubmitted: _register ? null : (_) => _submit(),
                    validator: (value) {
                      final error = context.read<AuthStore>().validatePassword(
                        value ?? '',
                      );
                      return error == null ? null : L10n.instance.t(error);
                    },
                    suffix: GestureDetector(
                      onTap: () => setState(() => _obscure = !_obscure),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Text(
                          _obscure ? '显示' : '隐藏',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.gray,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_register) ...[
                    const SizedBox(height: 12),
                    _AuthField(
                      controller: _confirm,
                      label: '再输一次密码',
                      hint: '确认没有打错',
                      icon: 'check',
                      obscure: _obscure,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      validator: (value) => value == _password.text
                          ? null
                          : L10n.instance.t('两次输入的密码不一样'),
                    ),
                  ],
                ],
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              child: _error == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7E3DD),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: const Color(0xFFE9C4B9)),
                        ),
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.danger,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 18),
            InkPillButton(
              label: _busy ? '稍等一下…' : (_register ? '创建本地账号' : '登录'),
              icon: _register ? 'plus' : 'check',
              onTap: _busy ? null : _submit,
            ),
            const SizedBox(height: 12),
            Text(
              _register
                  ? '账号只保存在这台设备，忘记密码无法找回。\n第一次注册会接手这台设备上原有的记录。'
                  : '下次打开会自动登录，也可以在设置里退出。',
              textAlign: TextAlign.center,
              style: AppText.tiny,
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.register, required this.onChanged});

  final bool register;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.paperDeep.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line2),
      ),
      child: Row(
        children: [
          for (var i = 0; i < 2; i++) ...[
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i == 1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                    color: (i == 1) == register
                        ? AppColors.ink
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 240),
                      style: TextStyle(
                        fontFamily: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.fontFamily,
                        fontSize: 11.5,
                        fontWeight: (i == 1) == register
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: (i == 1) == register
                            ? AppColors.paper
                            : AppColors.ink2,
                      ),
                      child: Text(i == 0 ? '登录' : '注册'),
                    ),
                  ),
                ),
              ),
            ),
            if (i == 0) const SizedBox(width: 4),
          ],
        ],
      ),
    );
  }
}

class _AuthField extends StatelessWidget {
  const _AuthField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.validator,
    this.obscure = false,
    this.textInputAction,
    this.onSubmitted,
    this.suffix,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final String icon;
  final FormFieldValidator<String> validator;
  final bool obscure;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      textInputAction: textInputAction,
      onFieldSubmitted: onSubmitted,
      style: const TextStyle(fontSize: 14, color: AppColors.ink, height: 1.5),
      cursorColor: AppColors.ink,
      decoration: InputDecoration(
        labelText: L10n.instance.t(label),
        hintText: L10n.instance.t(hint),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 12, right: 8),
          child: HandIcon(icon, size: 17, color: AppColors.gray),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 38),
        suffixIcon: suffix,
        suffixIconConstraints: const BoxConstraints(
          minWidth: 54,
          minHeight: 48,
        ),
        labelStyle: const TextStyle(fontSize: 13, color: AppColors.gray),
        floatingLabelStyle: const TextStyle(
          fontSize: 13,
          color: AppColors.ink2,
        ),
        hintStyle: const TextStyle(fontSize: 12, color: AppColors.muted),
        filled: true,
        fillColor: AppColors.paper.withValues(alpha: .72),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: AppColors.line2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: AppColors.line2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: AppColors.ink, width: 1.2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFFD9A99C)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.2),
        ),
        errorStyle: const TextStyle(fontSize: 11, color: AppColors.danger),
      ),
    );
  }
}

class _LoginBackdrop extends StatelessWidget {
  const _LoginBackdrop();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            right: -70,
            top: -40,
            child: Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                color: AppColors.lavender.withValues(alpha: .35),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -90,
            top: 210,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                color: AppColors.butter.withValues(alpha: .3),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 22,
            bottom: 46,
            child: Transform.rotate(
              angle: -.2,
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: AppColors.sage.withValues(alpha: .26),
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
