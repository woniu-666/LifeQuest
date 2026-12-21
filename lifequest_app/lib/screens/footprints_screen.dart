import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';
import '../l10n/app_l10n.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';

import '../app_scope.dart';
import '../data/app_store.dart';
import '../data/models.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/reset_button.dart';

/// 中国范围，用于「回到中国」。
final LatLngBounds _chinaBounds = LatLngBounds(
  const LatLng(17.5, 73.5),
  const LatLng(53.8, 135.1),
);

const Map<String, Offset> _labelShifts = {
  '上海': Offset(-10, -17),
  '杭州': Offset(10, 17),
  '成都': Offset(-12, -15),
  '重庆': Offset(12, 18),
  '广州': Offset(8, -17),
  '香港': Offset(-4, 18),
  '大理': Offset(-10, -7),
  '昆明': Offset(10, 9),
  '哈尔滨': Offset(0, 10),
};

class FootprintsScreen extends StatelessWidget {
  const FootprintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final visited = store.visitedCount;
    final unvisited = store.unvisitedCount;

    return PageScaffold(
      title: '我的足迹',
      bottomSafe: true,
      actions: moduleTopActions(
        context,
        module: '我的足迹',
        onClear: () {
          AppScope.read(context).resetFootprints();
          showToast(context, '足迹已清零，城市都熄灭了');
        },
        onRestore: () {
          AppScope.read(context).resetFootprints(sample: true);
          showToast(context, '已恢复示例足迹');
        },
      ),
      floatingActionButton: HandFab(
        onTap: () =>
            showAppSheet(context, _AddMemorySheet(cities: store.cities)),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 100),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$visited',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                  height: 1.1,
                ),
              ),
              const SizedBox(width: 8),
              const Text('座城市已经亮起来', style: AppText.small),
            ],
          ),
          const SizedBox(height: 11),
          _MapCard(cities: store.cities),
          const SizedBox(height: 8),
          const Text(
            '点一下城市，就能点亮或熄灭它。地图来自 Esri，需要联网加载。',
            textAlign: TextAlign.center,
            style: AppText.tiny,
          ),
          const SizedBox(height: 16),
          SectionLabel(
            '沿途的回忆',
            trailing: Text('${store.memories.length} 条', style: AppText.tiny),
          ),
          const SizedBox(height: 8),
          if (store.memories.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 26),
              child: Text(
                '还没有回忆，点亮一座城市后写一句吧。',
                textAlign: TextAlign.center,
                style: AppText.small,
              ),
            )
          else
            for (final memory in store.memories) ...[
              _MemoryCard(
                memory: memory,
                onDelete: () => _deleteMemory(context, store, memory),
              ),
              const SizedBox(height: 10),
            ],
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Stat(label: '已点亮', value: visited),
              _Stat(label: '想去的地方', value: unvisited),
              _Stat(label: '沿途照片', value: store.memories.length),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _deleteMemory(
    BuildContext context,
    AppStore store,
    Memory memory,
  ) async {
    final confirmed = await showConfirm(
      context,
      title: '删掉这条回忆？',
      message: '照片和文字都会一起消失。',
      confirmLabel: '删掉',
    );
    if (!confirmed || !context.mounted) return;
    store.deleteMemory(memory.id);
  }
}

class _MapCard extends StatefulWidget {
  const _MapCard({required this.cities});

  final List<FootprintCity> cities;

  @override
  State<_MapCard> createState() => _MapCardState();
}

class _MapCardState extends State<_MapCard> {
  final MapController _controller = MapController();
  bool _tilesFailed = false;

  void _fitChina() {
    _controller.fitCamera(
      CameraFit.bounds(bounds: _chinaBounds, padding: const EdgeInsets.all(16)),
    );
  }

  void _zoom(double delta) {
    final camera = _controller.camera;
    _controller.move(camera.center, (camera.zoom + delta).clamp(2.5, 9.0));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return Container(
      height: 322,
      decoration: BoxDecoration(
        color: const Color(0xFFF1EBD8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDDD5C1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _controller,
              options: MapOptions(
                initialCenter: const LatLng(34.6, 104.2),
                initialZoom: 3.55,
                minZoom: 2.5,
                maxZoom: 9,
                backgroundColor: const Color(0xFFF1EBD8),
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}',
                  userAgentPackageName: 'com.lifequest.app',
                  maxNativeZoom: 17,
                  tileProvider: NetworkTileProvider(),
                  errorTileCallback: (tile, error, stackTrace) {
                    if (_tilesFailed) return;
                    _tilesFailed = true;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) setState(() {});
                    });
                  },
                ),
                MarkerLayer(
                  markers: [
                    for (final city in widget.cities)
                      Marker(
                        point: LatLng(city.lat, city.lng),
                        width: 52,
                        height: 30,
                        alignment: Alignment.topCenter,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            store.toggleCity(city.name);
                            showToast(
                              context,
                              city.visited
                                  ? '先熄灭了${city.name}，想再去时再点亮'
                                  : '点亮了${city.name}',
                            );
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Transform.translate(
                                offset: _labelShifts[city.name] ?? Offset.zero,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: city.visited
                                        ? AppColors.ink
                                        : AppColors.paper.withValues(alpha: .9),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: city.visited
                                          ? AppColors.ink
                                          : AppColors.line2,
                                      width: .8,
                                    ),
                                  ),
                                  child: Text(
                                    city.name,
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontSize: 7.5,
                                      height: 1.2,
                                      color: city.visited
                                          ? AppColors.paper
                                          : AppColors.ink2,
                                      fontWeight: city.visited
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Container(
                                width: city.visited ? 9 : 7,
                                height: city.visited ? 9 : 7,
                                decoration: BoxDecoration(
                                  color: city.visited
                                      ? AppColors.ink
                                      : AppColors.paper,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: city.visited
                                        ? AppColors.paper
                                        : AppColors.gray,
                                    width: 1.1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: .18,
                                      ),
                                      blurRadius: 2,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            left: 8,
            bottom: 28,
            child: Row(
              children: [
                _MapButton(icon: 'minus', onTap: () => _zoom(-.8), label: '缩小'),
                const SizedBox(width: 5),
                _MapButton(icon: 'plus', onTap: () => _zoom(.8), label: '放大'),
                const SizedBox(width: 5),
                _MapButton(
                  icon: 'target',
                  onTap: _fitChina,
                  label: '回到中国',
                  wide: true,
                ),
              ],
            ),
          ),
          Positioned(
            left: 8,
            bottom: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.paper.withValues(alpha: .82),
                borderRadius: BorderRadius.circular(3),
              ),
              child: const Text(
                '© Esri, HERE, Garmin',
                style: TextStyle(fontSize: 6.5, color: Color(0xFF6E6453)),
              ),
            ),
          ),
          if (_tilesFailed)
            Positioned(
              left: 8,
              right: 8,
              top: 8,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.paper.withValues(alpha: .92),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.line2),
                  ),
                  child: const Text(
                    '地图还没加载出来，检查一下网络，城市依然可以点亮',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 8, color: AppColors.gray),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({
    required this.icon,
    required this.onTap,
    required this.label,
    this.wide = false,
  });

  final String icon;
  final VoidCallback onTap;
  final String label;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Semantics(
        label: L10n.instance.t(label),
        button: true,
        child: Container(
          height: 27,
          padding: wide
              ? const EdgeInsets.symmetric(horizontal: 8)
              : EdgeInsets.zero,
          decoration: BoxDecoration(
            color: AppColors.paper.withValues(alpha: .94),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.line2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .08),
                blurRadius: 4,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: wide ? 22 : 27,
                child: Center(
                  child: HandIcon(icon, size: 13, color: AppColors.ink2),
                ),
              ),
              if (wide)
                const Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: Text(
                    '中国',
                    style: TextStyle(
                      fontSize: 8,
                      color: AppColors.ink2,
                      height: 1.2,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MemoryCard extends StatelessWidget {
  const _MemoryCard({required this.memory, required this.onDelete});

  final Memory memory;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return PaperCard(
      padding: const EdgeInsets.all(9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: SizedBox(
              width: 84,
              height: 70,
              child: SvgPicture.asset(
                'assets/illustrations/memory_sea.svg',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        memory.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: onDelete,
                      child: const Padding(
                        padding: EdgeInsets.all(2),
                        child: HandIcon('x', size: 11, color: AppColors.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  memory.text.isEmpty ? '只留下了一张照片。' : memory.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: AppColors.gray,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${fmtDate(memory.date)} · ${memory.city}',
                  style: const TextStyle(fontSize: 8.5, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(fontSize: 8.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _AddMemorySheet extends StatefulWidget {
  const _AddMemorySheet({required this.cities});

  final List<FootprintCity> cities;

  @override
  State<_AddMemorySheet> createState() => _AddMemorySheetState();
}

class _AddMemorySheetState extends State<_AddMemorySheet> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _text = TextEditingController();
  late String _city;

  @override
  void initState() {
    super.initState();
    _city = widget.cities.isEmpty ? '' : widget.cities.first.name;
  }

  @override
  void dispose() {
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SheetShell(
      title: '添一条回忆',
      subtitle: '一句话也好，一张照片也好。',
      scrollable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('在哪座城市', style: AppText.group),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final city in widget.cities)
                GestureDetector(
                  onTap: () => setState(() => _city = city.name),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _city == city.name
                          ? AppColors.ink
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: _city == city.name
                            ? AppColors.ink
                            : AppColors.line2,
                      ),
                    ),
                    child: Text(
                      city.name,
                      style: TextStyle(
                        fontSize: 11,
                        color: _city == city.name
                            ? AppColors.paper
                            : AppColors.ink2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          _MemoryField(
            controller: _title,
            hint: '给这段回忆起个名字',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          _MemoryField(
            controller: _text,
            hint: '那天发生了什么？',
            maxLines: 3,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.ink,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 20),
          InkPillButton(
            label: '收进回忆里',
            icon: 'check',
            onTap: () {
              final title = _title.text.trim();
              if (title.isEmpty) {
                showToast(context, '先给这段回忆起个名字吧');
                return;
              }
              AppScope.read(context).addMemory(
                Memory(
                  id: newId('memory'),
                  city: _city,
                  title: title,
                  text: _text.text.trim(),
                  date: DateTime.now(),
                ),
              );
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

class _MemoryField extends StatelessWidget {
  const _MemoryField({
    required this.controller,
    required this.hint,
    required this.style,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String hint;
  final TextStyle style;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: style,
        decoration: InputDecoration.collapsed(hintText: L10n.instance.t(hint)),
      ),
    );
  }
}
