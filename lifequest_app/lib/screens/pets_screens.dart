import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';
import '../l10n/app_l10n.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app_scope.dart';
import '../data/app_store.dart';
import '../data/models.dart';
import '../routes.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/reset_button.dart';

class PetsScreen extends StatelessWidget {
  const PetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return PageScaffold(
      title: '宠物',
      bottomSafe: true,
      actions: moduleTopActions(
        context,
        module: '宠物',
        onClear: () {
          AppScope.read(context).resetPets();
          showToast(context, '宠物档案已清空');
        },
        onRestore: () {
          AppScope.read(context).resetPets(sample: true);
          showToast(context, '已恢复示例宠物');
        },
      ),
      floatingActionButton: HandFab(
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.petForm),
      ),
      child: store.pets.isEmpty
          ? const _PetEmpty()
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              children: [
                const SectionLabel('我的宠物'),
                const SizedBox(height: 8),
                for (final pet in store.pets) ...[
                  _PetCard(
                    pet: pet,
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.petProfile, arguments: pet.id),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 20),
                const Text(
                  '它们也在过自己的小日子。',
                  textAlign: TextAlign.center,
                  style: AppText.tiny,
                ),
              ],
            ),
    );
  }
}

class _PetEmpty extends StatelessWidget {
  const _PetEmpty();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SizedBox(
            height: constraints.maxHeight,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 316,
                  height: 338,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 20,
                        top: 20,
                        width: 296,
                        height: 318,
                        child: Transform.rotate(
                          angle: .018,
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFDED8EF),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: const Color(0x802A2620),
                                width: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 10,
                        top: 10,
                        width: 296,
                        height: 318,
                        child: Transform.rotate(
                          angle: -.012,
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFC8BFE0),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: const Color(0x802A2620),
                                width: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        top: 0,
                        width: 296,
                        height: 318,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.lavender,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: const Color(0xFF2A2620),
                              width: 1.4,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SvgPicture.asset(
                                'assets/illustrations/pet_empty.svg',
                                width: 254,
                              ),
                              const SizedBox(height: 12),
                              GestureDetector(
                                onTap: () => Navigator.of(
                                  context,
                                ).pushNamed(AppRoutes.petForm),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.paper,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: const Color(0xFF2A2620),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: const Text(
                                    '添加宠物',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: const Text('开始记录关于它的一切', style: AppText.small),
                ),
                const SizedBox(height: 9),
                const Text('名字、生日、疫苗和每一个小习惯', style: AppText.tiny),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PetCard extends StatelessWidget {
  const _PetCard({required this.pet, required this.onTap});

  final Pet pet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: PaperCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Hero(
              tag: 'pet-${pet.id}',
              child: PetAvatar(
                kind: pet.avatarKind,
                index: pet.avatarIndex,
                size: 60,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        pet.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.ink,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          pet.age,
                          style: const TextStyle(
                            fontSize: 8.5,
                            color: AppColors.paper,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${pet.weight.toStringAsFixed(1)} kg · ${pet.vaccineName.isEmpty ? '还没有疫苗记录' : pet.vaccineName}',
                    style: AppText.tiny,
                  ),
                ],
              ),
            ),
            const HandIcon('chev', size: 14, color: Color(0xFFB7B1A2)),
          ],
        ),
      ),
    );
  }
}

class PetFormScreen extends StatefulWidget {
  const PetFormScreen({super.key, this.pet});

  final Pet? pet;

  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  late final TextEditingController _name;
  late final TextEditingController _internal;
  late final TextEditingController _external;
  late final TextEditingController _litter;
  late final TextEditingController _vaccine;
  late final TextEditingController _note;

  late DateTime _birthday;
  DateTime? _nextVaccine;
  late String _avatarKind;
  late int _avatarIndex;

  bool get _isEdit => widget.pet != null;

  @override
  void initState() {
    super.initState();
    final pet = widget.pet;
    _name = TextEditingController(text: pet?.name ?? '');
    _internal = TextEditingController(
      text: pet == null || pet.internalDays == 0 ? '' : '${pet.internalDays}',
    );
    _external = TextEditingController(
      text: pet == null || pet.externalDays == 0 ? '' : '${pet.externalDays}',
    );
    _litter = TextEditingController(
      text: pet == null || pet.litterDays == 0 ? '' : '${pet.litterDays}',
    );
    _vaccine = TextEditingController(text: pet?.vaccineName ?? '');
    _note = TextEditingController(text: pet?.note ?? '');
    _birthday = pet?.birthday ?? DateTime.now();
    _nextVaccine = pet?.nextVaccine;
    _avatarKind = pet?.avatarKind ?? 'cat';
    _avatarIndex = pet?.avatarIndex ?? 0;
  }

  @override
  void dispose() {
    _name.dispose();
    _internal.dispose();
    _external.dispose();
    _litter.dispose();
    _vaccine.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickBirthday() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthday,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _birthday = picked);
  }

  Future<void> _pickVaccineDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _nextVaccine ?? now.add(const Duration(days: 365)),
      firstDate: now,
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _nextVaccine = picked);
  }

  int _days(TextEditingController controller) =>
      int.tryParse(controller.text.trim()) ?? 0;

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      showToast(context, '先给小家伙起个名字吧');
      return;
    }
    final store = AppScope.read(context);
    final now = dateOnly(DateTime.now());
    final internalDays = _days(_internal);
    final externalDays = _days(_external);
    final litterDays = _days(_litter);
    final vaccineName = _vaccine.text.trim();
    final old = widget.pet;

    final pet = Pet(
      id: old?.id ?? newId('pet'),
      name: name,
      birthday: _birthday,
      avatarKind: _avatarKind,
      avatarIndex: _avatarIndex,
      createdAt: old?.createdAt ?? now,
      weight: old?.weight ?? 0,
      weightDate: old?.weightDate,
      internalDays: internalDays,
      externalDays: externalDays,
      litterDays: litterDays,
      nextInternal: internalDays > 0
          ? (old != null && old.internalDays == internalDays
                ? old.nextInternal
                : now.add(Duration(days: internalDays)))
          : null,
      nextExternal: externalDays > 0
          ? (old != null && old.externalDays == externalDays
                ? old.nextExternal
                : now.add(Duration(days: externalDays)))
          : null,
      nextLitter: litterDays > 0
          ? (old != null && old.litterDays == litterDays
                ? old.nextLitter
                : now.add(Duration(days: litterDays)))
          : null,
      nextVaccine: vaccineName.isEmpty
          ? null
          : (_nextVaccine ?? now.add(const Duration(days: 365))),
      vaccineName: vaccineName,
      note: _note.text.trim(),
    );

    if (old == null) {
      store.addPet(pet);
    } else {
      store.updatePet(pet);
    }
    showToast(context, old == null ? '「$name」已经住进人生副本' : '已经改好了');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: _isEdit ? '编辑宠物' : '新增宠物',
      bottomSafe: true,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _FormCard(
                    children: [
                      _FormRow(
                        label: '名字',
                        child: TextField(
                          controller: _name,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.ink,
                          ),
                          decoration: InputDecoration.collapsed(
                            hintText: L10n.instance.t('未命名'),
                            hintStyle: TextStyle(
                              fontSize: 13,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ),
                      _FormRow(
                        label: '出生日期',
                        onTap: _pickBirthday,
                        value: fmtDate(_birthday),
                        showChevron: true,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 10, bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '头像',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text('猫猫 · 8 款', style: AppText.tiny),
                            const SizedBox(height: 5),
                            _AvatarRow(
                              kind: 'cat',
                              selected: _avatarKind == 'cat'
                                  ? _avatarIndex
                                  : -1,
                              onSelect: (index) => setState(() {
                                _avatarKind = 'cat';
                                _avatarIndex = index;
                              }),
                            ),
                            const SizedBox(height: 9),
                            const Text('狗狗 · 8 款', style: AppText.tiny),
                            const SizedBox(height: 5),
                            _AvatarRow(
                              kind: 'dog',
                              selected: _avatarKind == 'dog'
                                  ? _avatarIndex
                                  : -1,
                              onSelect: (index) => setState(() {
                                _avatarKind = 'dog';
                                _avatarIndex = index;
                              }),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _FormCard(
                    children: [
                      _IntervalRow(
                        label: '内驱间隔',
                        controller: _internal,
                        hint: '未设置',
                      ),
                      _IntervalRow(
                        label: '外驱间隔',
                        controller: _external,
                        hint: '未设置',
                      ),
                      _IntervalRow(
                        label: '猫砂间隔',
                        controller: _litter,
                        hint: '未设置',
                        last: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _FormCard(
                    children: [
                      _FormRow(
                        label: '疫苗',
                        child: TextField(
                          controller: _vaccine,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.ink,
                          ),
                          decoration: InputDecoration.collapsed(
                            hintText: L10n.instance.t('未设置'),
                            hintStyle: TextStyle(
                              fontSize: 13,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ),
                      _FormRow(
                        label: '下次疫苗',
                        onTap: _pickVaccineDate,
                        value: _nextVaccine == null
                            ? '未设置'
                            : fmtDate(_nextVaccine!),
                        showChevron: true,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '备注',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _note,
                              maxLines: 3,
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: AppColors.ink,
                                height: 1.6,
                              ),
                              decoration: InputDecoration.collapsed(
                                hintText: L10n.instance.t('喜欢被摸哪里、洗澡会不会躲起来……'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '养护周期不确定也没关系，之后随时可以改。',
                    textAlign: TextAlign.center,
                    style: AppText.tiny,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
            child: Row(
              children: [
                SizedBox(
                  width: 96,
                  child: OutlinePillButton(
                    label: '取消',
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkPillButton(label: '保存', height: 44, onTap: _save),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDED8C8)),
      ),
      child: Column(children: children),
    );
  }
}

class _FormRow extends StatelessWidget {
  const _FormRow({
    required this.label,
    this.child,
    this.value,
    this.onTap,
    this.showChevron = false,
  });

  final String label;
  final Widget? child;
  final String? value;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 13.5, color: AppColors.ink),
            ),
            const SizedBox(width: 16),
            Expanded(
              child:
                  child ??
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      value ?? '',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.gray,
                      ),
                    ),
                  ),
            ),
            if (showChevron)
              const Padding(
                padding: EdgeInsets.only(left: 2),
                child: HandIcon('chev', size: 13, color: AppColors.muted),
              ),
          ],
        ),
      ),
    );
  }
}

class _IntervalRow extends StatelessWidget {
  const _IntervalRow({
    required this.label,
    required this.controller,
    required this.hint,
    this.last = false,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13.5, color: AppColors.ink),
          ),
          const Spacer(),
          SizedBox(
            width: 72,
            child: TextField(
              controller: controller,
              textAlign: TextAlign.right,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 12.5, color: AppColors.ink),
              decoration: InputDecoration(
                hintText: L10n.instance.t(hint),
                hintStyle: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.muted,
                ),
                isDense: true,
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(width: 4),
          const Text(
            '天',
            style: TextStyle(fontSize: 11, color: AppColors.gray),
          ),
        ],
      ),
    );
  }
}

class _AvatarRow extends StatelessWidget {
  const _AvatarRow({
    required this.kind,
    required this.selected,
    required this.onSelect,
  });

  final String kind;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var row = 0; row < 2; row++) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = row * 4; i < row * 4 + 4; i++) ...[
                GestureDetector(
                  onTap: () => onSelect(i),
                  child: PetAvatar(
                    kind: kind,
                    index: i,
                    size: 56,
                    ring: selected == i,
                  ),
                ),
                if (i != row * 4 + 3) const SizedBox(width: 18),
              ],
            ],
          ),
          if (row == 0) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class PetProfileScreen extends StatelessWidget {
  const PetProfileScreen({super.key, required this.petId});

  final String petId;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final matches = store.pets.where((pet) => pet.id == petId);
    if (matches.isEmpty) {
      return PageScaffold(
        title: '宠物档案',
        child: Center(child: Text('这份档案不在了', style: AppText.small)),
      );
    }
    final pet = matches.first;

    return PageScaffold(
      title: '宠物档案',
      bottomSafe: true,
      floatingActionButton: HandFab(
        onTap: () => _showCareSheet(context, store, pet),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
        child: Column(
          children: [
            _PetProfileCard(
              pet: pet,
              onDelete: () => _deletePet(context, store, pet),
              onWeight: () => _logWeight(context, store, pet),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const HandIcon('paw', size: 14, color: AppColors.muted),
                const SizedBox(width: 7),
                const Text('今天也要记得摸摸它。', style: AppText.small),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              '养护记录会保存在本地，换设备前记得导出数据。',
              textAlign: TextAlign.center,
              style: AppText.tiny,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deletePet(BuildContext context, AppStore store, Pet pet) async {
    final confirmed = await showConfirm(
      context,
      title: '要和「${pet.name}」的档案说再见吗？',
      message: '删除后，这份档案和养护记录都不会再出现。',
      confirmLabel: '删除档案',
    );
    if (!confirmed || !context.mounted) return;
    store.deletePet(pet.id);
    Navigator.of(context).pop();
  }

  Future<void> _logWeight(BuildContext context, AppStore store, Pet pet) async {
    final controller = TextEditingController(
      text: pet.weight == 0 ? '' : pet.weight.toString(),
    );
    final value = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          '记录体重',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: L10n.instance.t('今天多少 kg'),
            suffixText: 'kg',
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消', style: TextStyle(color: AppColors.gray)),
          ),
          TextButton(
            onPressed: () => Navigator.of(
              dialogContext,
            ).pop(double.tryParse(controller.text.trim())),
            child: const Text(
              '记下',
              style: TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
    if (value == null || value <= 0 || !context.mounted) return;
    store.logWeight(pet.id, value);
    showToast(context, '已经记下 ${value.toStringAsFixed(1)} kg');
  }

  Future<void> _showCareSheet(
    BuildContext context,
    AppStore store,
    Pet pet,
  ) async {
    final choice = await showAppSheet<String>(
      context,
      SheetShell(
        title: '记录一次照顾',
        subtitle: '做过什么，就轻轻记一下。',
        child: Column(
          children: [
            _CareOption(
              label: '记录体重',
              hint: '${pet.weight.toStringAsFixed(1)} kg',
              onTap: () => Navigator.of(context).pop('weight'),
            ),
            _CareOption(
              label: '完成一次内驱',
              hint:
                  '间隔 ${pet.internalDays == 0 ? '未设置' : '${pet.internalDays} 天'}',
              onTap: () => Navigator.of(context).pop('internal'),
            ),
            _CareOption(
              label: '完成一次外驱',
              hint:
                  '间隔 ${pet.externalDays == 0 ? '未设置' : '${pet.externalDays} 天'}',
              onTap: () => Navigator.of(context).pop('external'),
            ),
            _CareOption(
              label: '换一次猫砂',
              hint: '间隔 ${pet.litterDays == 0 ? '未设置' : '${pet.litterDays} 天'}',
              onTap: () => Navigator.of(context).pop('litter'),
            ),
            _CareOption(
              label: '记录一次疫苗',
              hint: pet.vaccineName.isEmpty ? '疫苗' : pet.vaccineName,
              onTap: () => Navigator.of(context).pop('vaccine'),
              last: true,
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || choice == null) return;
    if (choice == 'weight') {
      await _logWeight(context, store, pet);
      return;
    }
    store.completeCare(pet.id, choice);
    final labels = {
      'internal': '内驱',
      'external': '外驱',
      'litter': '猫砂',
      'vaccine': '疫苗',
    };
    showToast(context, '已经记下${labels[choice]}，下一次也别忘了');
  }
}

class _CareOption extends StatelessWidget {
  const _CareOption({
    required this.label,
    required this.hint,
    required this.onTap,
    this.last = false,
  });

  final String label;
  final String hint;
  final VoidCallback onTap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          border: last
              ? null
              : const Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: AppColors.ink),
            ),
            const Spacer(),
            Text(hint, style: AppText.tiny),
            const SizedBox(width: 6),
            const HandIcon('chev', size: 12, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

class _PetProfileCard extends StatelessWidget {
  const _PetProfileCard({
    required this.pet,
    required this.onDelete,
    required this.onWeight,
  });

  final Pet pet;
  final VoidCallback onDelete;
  final VoidCallback onWeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 15, 14, 8),
      decoration: BoxDecoration(
        color: AppColors.tan,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF2A2620), width: 1.3),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                pet.name,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                  letterSpacing: .5,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  pet.age,
                  style: const TextStyle(fontSize: 9, color: AppColors.paper),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: onDelete,
                child: const HandIcon('trash', size: 17, color: AppColors.ink2),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        pet.weight == 0 ? '—' : pet.weight.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                          height: 1.1,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 3, bottom: 4),
                        child: Text(
                          'kg',
                          style: TextStyle(fontSize: 10, color: AppColors.ink2),
                        ),
                      ),
                      GestureDetector(
                        onTap: onWeight,
                        child: Container(
                          width: 21,
                          height: 21,
                          margin: const EdgeInsets.only(left: 6, bottom: 4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.ink2,
                              width: 1.2,
                            ),
                          ),
                          child: const Center(
                            child: HandIcon(
                              'plus',
                              size: 12,
                              color: AppColors.ink2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${fmtDate(pet.weightDate)} 称重',
                    style: const TextStyle(
                      fontSize: 8.5,
                      color: Color(0xFF8B7F68),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                width: 86,
                height: 86,
                decoration: BoxDecoration(
                  color: AppColors.butter,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFD9C88F)),
                ),
                child: Center(
                  child: Hero(
                    tag: 'pet-${pet.id}',
                    child: PetAvatar(
                      kind: pet.avatarKind,
                      index: pet.avatarIndex,
                      size: 70,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _CareLine(label: '内驱', next: pet.nextInternal),
          _CareLine(label: '外驱', next: pet.nextExternal),
          _CareLine(label: '猫砂', next: pet.nextLitter),
          _CareLine(
            label: '疫苗',
            next: pet.nextVaccine,
            prefix: pet.vaccineName.isEmpty ? null : pet.vaccineName,
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 8, bottom: 5),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0x332A2620))),
            ),
            child: Text.rich(
              TextSpan(
                text: '备注  ',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
                children: [
                  TextSpan(
                    text: pet.note.isEmpty ? '还没有写下关于它的小事。' : pet.note,
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF6E6453),
                      height: 1.7,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CareLine extends StatelessWidget {
  const _CareLine({required this.label, required this.next, this.prefix});

  final String label;
  final DateTime? next;
  final String? prefix;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0x332A2620))),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          if (prefix != null) ...[
            const SizedBox(width: 8),
            Text(
              prefix!,
              style: const TextStyle(fontSize: 9, color: Color(0xFF8B7F68)),
            ),
          ],
          const Spacer(),
          if (next == null)
            const Text(
              '还没有设置',
              style: TextStyle(fontSize: 9, color: Color(0xFF8B7F68)),
            )
          else ...[
            const Text(
              '下次',
              style: TextStyle(fontSize: 8.5, color: Color(0xFF8B7F68)),
            ),
            const SizedBox(width: 7),
            Text(
              fmtDate(next!),
              style: const TextStyle(fontSize: 10, color: Color(0xFF6E6453)),
            ),
          ],
        ],
      ),
    );
  }
}
