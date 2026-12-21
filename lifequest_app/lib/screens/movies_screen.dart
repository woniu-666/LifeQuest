import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';
import '../l10n/app_l10n.dart';

import '../app_scope.dart';
import '../data/models.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/reset_button.dart';

const List<String> _statuses = ['全部', '想看', '在看', '看过'];

const Map<String, String> _statusLabels = {
  'want': '想看',
  'watching': '在看',
  'watched': '看过',
};

const List<String> _kinds = ['电影', '剧集', '动画', '纪录片'];

Color _kindColor(String kind) {
  switch (kind) {
    case '剧集':
      return AppColors.lavender;
    case '动画':
      return AppColors.butter;
    case '纪录片':
      return AppColors.sage;
    default:
      return AppColors.peach;
  }
}

String _statusOf(String status) => _statusLabels[status] ?? '想看';

class MoviesScreen extends StatefulWidget {
  const MoviesScreen({super.key, this.initialGrid = false});

  final bool initialGrid;

  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen> {
  final TextEditingController _search = TextEditingController();

  String _query = '';
  String _status = '全部';
  late bool _grid;

  @override
  void initState() {
    super.initState();
    _grid = widget.initialGrid;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  int _countFor(List<MovieItem> movies, String status) {
    if (status == '全部') return movies.length;
    return movies.where((movie) => _statusOf(movie.status) == status).length;
  }

  void _toggleFavorite(MovieItem movie) {
    AppScope.read(context).toggleMovieFavorite(movie.id);
    showToast(context, movie.favorite ? '收藏了「${movie.title}」' : '已取消收藏');
  }

  Future<void> _deleteMovie(MovieItem movie) async {
    final confirmed = await showConfirm(
      context,
      title: '从清单里删掉？',
      message: '「${movie.title}」和它的评分、备注都会消失。',
      confirmLabel: '删掉',
    );
    if (!confirmed || !mounted) return;
    AppScope.read(context).deleteMovie(movie.id);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final query = _query.trim();
    final lower = query.toLowerCase();
    bool hits(String value) =>
        value.contains(query) ||
        L10n.instance.t(value).toLowerCase().contains(lower);
    final movies = store.movies.where((movie) {
      final inStatus = _status == '全部' || _statusOf(movie.status) == _status;
      final inQuery =
          query.isEmpty ||
          hits(movie.title) ||
          hits(movie.kind) ||
          hits(movie.note);
      return inStatus && inQuery;
    }).toList();

    return PageScaffold(
      title: '影视清单',
      bottomSafe: true,
      actions: moduleTopActions(
        context,
        module: '影视清单',
        onClear: () {
          AppScope.read(context).resetMovies();
          showToast(context, '影视清单已清空');
        },
        onRestore: () {
          AppScope.read(context).resetMovies(sample: true);
          showToast(context, '已恢复示例片单');
        },
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 26),
        children: [
          const Text(
            '把想看的存起来，把看过的留在这一页。\n不赶进度，一部一部慢慢看。',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.gray,
              height: 1.8,
              letterSpacing: .2,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.ink, width: 1.3),
                    color: Colors.white.withValues(alpha: .35),
                  ),
                  child: Row(
                    children: [
                      const HandIcon('search', size: 16, color: AppColors.ink2),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _search,
                          onChanged: (value) => setState(() => _query = value),
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.ink,
                          ),
                          decoration: InputDecoration.collapsed(
                            hintText: L10n.instance.t('搜索片名、类型或备注'),
                            hintStyle: TextStyle(
                              color: AppColors.muted,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Pressable(
                onTap: () => setState(() => _grid = !_grid),
                scale: .92,
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: AppColors.ink, width: 1.2),
                    color: Colors.white.withValues(alpha: .35),
                  ),
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) =>
                          RotationTransition(
                            turns: Tween<double>(
                              begin: .85,
                              end: 1,
                            ).animate(animation),
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          ),
                      child: HandIcon(
                        _grid ? 'list' : 'grid',
                        key: ValueKey(_grid),
                        size: 19,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => showAppSheet(context, const _MovieSheet()),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Center(
                    child: HandIcon('plus', size: 19, color: AppColors.paper),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 0; i < _statuses.length; i++) ...[
                _StatusTab(
                  label: _statuses[i],
                  count: _countFor(store.movies, _statuses[i]),
                  selected: _status == _statuses[i],
                  onTap: () => setState(() => _status = _statuses[i]),
                ),
                if (i != _statuses.length - 1) const SizedBox(width: 18),
              ],
            ],
          ),
          const SizedBox(height: 14),
          if (movies.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 45),
              child: Column(
                children: [
                  const HandIcon('clap', size: 36, color: AppColors.muted),
                  const SizedBox(height: 14),
                  Text(
                    query.isEmpty ? '这里还没有片子' : '没有找到「$query」',
                    style: AppText.small,
                  ),
                  const SizedBox(height: 5),
                  const Text('添加一部想看的，今晚就有事做了。', style: AppText.tiny),
                ],
              ),
            )
          else
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: .985, end: 1).animate(animation),
                  child: child,
                ),
              ),
              child: _grid
                  ? GridView.builder(
                      key: const ValueKey('grid'),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 10,
                            childAspectRatio: .57,
                          ),
                      itemCount: movies.length,
                      itemBuilder: (context, index) => _MovieGridCard(
                        movie: movies[index],
                        onTap: () => showAppSheet(
                          context,
                          _MovieSheet(movie: movies[index]),
                        ),
                        onFavorite: () => _toggleFavorite(movies[index]),
                        onDelete: () => _deleteMovie(movies[index]),
                      ),
                    )
                  : Column(
                      key: const ValueKey('list'),
                      children: [
                        for (var i = 0; i < movies.length; i++) ...[
                          _MovieRow(
                            movie: movies[i],
                            onTap: () => showAppSheet(
                              context,
                              _MovieSheet(movie: movies[i]),
                            ),
                            onFavorite: () => _toggleFavorite(movies[i]),
                            onDelete: () => _deleteMovie(movies[i]),
                          ),
                          if (i != movies.length - 1) const Hairline(),
                        ],
                      ],
                    ),
            ),
          const SizedBox(height: 14),
          const Text(
            '双击海报收藏 · 长按条目删除',
            textAlign: TextAlign.center,
            style: AppText.tiny,
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .45),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line),
            ),
            child: const Text(
              '豆瓣没有开放的官方接口，所以这里没有做账号同步。\n片单是内置的示例，可以自己添加、改状态、打分和写备注，全部保存在本地。',
              style: TextStyle(
                fontSize: 10,
                color: AppColors.muted,
                height: 1.8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusTab extends StatelessWidget {
  const _StatusTab({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  color: selected ? AppColors.ink : AppColors.gray,
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -3),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Container(
            width: 20,
            height: 2,
            color: selected ? AppColors.ink : Colors.transparent,
          ),
        ],
      ),
    );
  }
}

class _MovieRow extends StatelessWidget {
  const _MovieRow({
    required this.movie,
    required this.onTap,
    required this.onFavorite,
    required this.onDelete,
  });

  final MovieItem movie;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onDoubleTap: onFavorite,
            child: _MoviePoster(movie: movie, width: 46, height: 62),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Pressable(
              onTap: onTap,
              onLongPress: onDelete,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                movie.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                            if (movie.favorite) ...[
                              const SizedBox(width: 5),
                              const HandIcon(
                                'star-f',
                                size: 12,
                                color: Color(0xFFC9A64B),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              '${movie.year} · ${movie.kind}',
                              style: AppText.tiny,
                            ),
                            const SizedBox(width: 8),
                            TagChip(_statusOf(movie.status)),
                            if (movie.rating > 0) ...[
                              const SizedBox(width: 6),
                              const HandIcon(
                                'star-f',
                                size: 10,
                                color: AppColors.gray,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                movie.rating.toStringAsFixed(
                                  movie.rating % 1 == 0 ? 0 : 1,
                                ),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.gray,
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (movie.note.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            movie.note,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const HandIcon('chev', size: 14, color: Color(0xFFB7B1A2)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MovieGridCard extends StatelessWidget {
  const _MovieGridCard({
    required this.movie,
    required this.onTap,
    required this.onFavorite,
    required this.onDelete,
  });

  final MovieItem movie;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onDelete,
      onDoubleTap: onFavorite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => _MoviePoster(
                movie: movie,
                width: constraints.maxWidth,
                height: constraints.maxHeight,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            movie.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(
                  movie.favorite
                      ? '已收藏 · ${_statusOf(movie.status)}'
                      : _statusOf(movie.status),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.muted,
                  ),
                ),
              ),
              if (movie.rating > 0) ...[
                const HandIcon('star-f', size: 8, color: AppColors.gray),
                const SizedBox(width: 2),
                Text(
                  movie.rating.toStringAsFixed(movie.rating % 1 == 0 ? 0 : 1),
                  style: const TextStyle(fontSize: 8, color: AppColors.gray),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _MoviePoster extends StatelessWidget {
  const _MoviePoster({
    required this.movie,
    required this.width,
    required this.height,
  });

  final MovieItem movie;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final color = _kindColor(movie.kind);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .5),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0x552A2620), width: 1),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 5,
            top: 4,
            bottom: 4,
            child: Container(width: 1, color: const Color(0x332A2620)),
          ),
          Center(
            child: Text(
              movie.title.isEmpty ? '影' : movie.title.substring(0, 1),
              style: TextStyle(
                fontSize: width > 80 ? 30 : 20,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
          Positioned(
            right: 4,
            bottom: 4,
            child: Text(
              '${movie.year}',
              style: TextStyle(
                fontSize: width > 80 ? 8 : 6.5,
                color: const Color(0xFF6E6453),
              ),
            ),
          ),
          if (movie.favorite)
            const Positioned(
              left: 5,
              top: 4,
              child: HandIcon('star-f', size: 10, color: Color(0xFF7A6A3E)),
            ),
        ],
      ),
    );
  }
}

class _MovieSheet extends StatefulWidget {
  const _MovieSheet({this.movie});

  final MovieItem? movie;

  @override
  State<_MovieSheet> createState() => _MovieSheetState();
}

class _MovieSheetState extends State<_MovieSheet> {
  late final TextEditingController _title;
  late final TextEditingController _year;
  late final TextEditingController _note;

  late String _kind;
  late String _status;
  late double _rating;

  bool get _isEdit => widget.movie != null;

  @override
  void initState() {
    super.initState();
    final movie = widget.movie;
    _title = TextEditingController(text: movie?.title ?? '');
    _year = TextEditingController(
      text: '${movie?.year ?? DateTime.now().year}',
    );
    _note = TextEditingController(text: movie?.note ?? '');
    _kind = movie?.kind ?? '电影';
    _status = movie?.status ?? 'want';
    _rating = movie?.rating ?? 0;
  }

  @override
  void dispose() {
    _title.dispose();
    _year.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      showToast(context, '先写一下片名吧');
      return;
    }
    final year = int.tryParse(_year.text.trim()) ?? DateTime.now().year;
    final store = AppScope.of(context);
    final movie = MovieItem(
      id: widget.movie?.id ?? newId('movie'),
      title: title,
      year: year,
      kind: _kind,
      status: _status,
      rating: _status == 'watched' ? _rating : 0,
      note: _note.text.trim(),
    );
    if (_isEdit) {
      store.updateMovie(movie);
    } else {
      store.addMovie(movie);
    }
    showToast(context, _isEdit ? '已经更新' : '「$title」已经加进清单');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SheetShell(
      title: _isEdit ? '编辑影片' : '添加影片',
      subtitle: _isEdit ? '看完了就改一下状态，写两句感受。' : '想看的、在看的，都可以放进来。',
      scrollable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SheetField(label: '片名', controller: _title, hint: '比如：海蒂和爷爷'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SheetField(
                  label: '年份',
                  controller: _year,
                  hint: '2024',
                  number: true,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('类型', style: AppText.group),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final kind in _kinds)
                          GestureDetector(
                            onTap: () => setState(() => _kind = kind),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _kind == kind
                                    ? AppColors.ink
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: _kind == kind
                                      ? AppColors.ink
                                      : AppColors.line2,
                                ),
                              ),
                              child: Text(
                                kind,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: _kind == kind
                                      ? AppColors.paper
                                      : AppColors.ink2,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text('状态', style: AppText.group),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final status in ['want', 'watching', 'watched']) ...[
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _status = status),
                    child: Container(
                      height: 32,
                      decoration: BoxDecoration(
                        color: _status == status
                            ? AppColors.ink
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: _status == status
                              ? AppColors.ink
                              : AppColors.line2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          _statusOf(status),
                          style: TextStyle(
                            fontSize: 10.5,
                            color: _status == status
                                ? AppColors.paper
                                : AppColors.ink2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (status != 'watched') const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Text('我的评分', style: AppText.group),
              const SizedBox(width: 10),
              if (_rating > 0)
                Text(
                  _rating.toStringAsFixed(_rating % 1 == 0 ? 0 : 1),
                  style: const TextStyle(fontSize: 10, color: AppColors.gray),
                ),
              const Spacer(),
              if (_rating > 0)
                GestureDetector(
                  onTap: () => setState(() => _rating = 0),
                  child: const Text(
                    '清除',
                    style: TextStyle(fontSize: 10, color: AppColors.muted),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          StarRating(
            value: _rating,
            onChanged: (value) => setState(() => _rating = value),
          ),
          const SizedBox(height: 14),
          _SheetField(
            label: '备注',
            controller: _note,
            hint: '一句感受，或者想看的理由……',
            maxLines: 2,
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              if (_isEdit) ...[
                SizedBox(
                  width: 96,
                  child: OutlinePillButton(
                    label: '删除',
                    icon: 'trash',
                    height: 44,
                    onTap: () async {
                      final confirmed = await showConfirm(
                        context,
                        title: '从清单里删掉？',
                        message: '「${widget.movie!.title}」和它的评分、备注都会消失。',
                        confirmLabel: '删掉',
                      );
                      if (!confirmed || !context.mounted) return;
                      AppScope.read(context).deleteMovie(widget.movie!.id);
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: InkPillButton(label: '保存', height: 44, onTap: _save),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SheetField extends StatelessWidget {
  const _SheetField({
    required this.label,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.number = false,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final bool number;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.group),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .55),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: AppColors.line),
          ),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: number ? TextInputType.number : TextInputType.text,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.ink,
              height: 1.5,
            ),
            decoration: InputDecoration.collapsed(
              hintText: L10n.instance.t(hint),
              hintStyle: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ),
        ),
      ],
    );
  }
}

class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 24,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) {
              final half = details.localPosition.dx < size / 2;
              final next = half ? i + 0.5 : i + 1.0;
              onChanged(next == value ? 0 : next);
            },
            child: SizedBox(
              width: size,
              height: size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  HandIcon('star', size: size, color: AppColors.line2),
                  if (value > i)
                    ClipPath(
                      clipper: _StarClip((value - i).clamp(0, 1).toDouble()),
                      child: HandIcon(
                        'star-f',
                        size: size,
                        color: AppColors.ink,
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _StarClip extends CustomClipper<Path> {
  _StarClip(this.factor);

  final double factor;

  @override
  Path getClip(Size size) =>
      Path()..addRect(Rect.fromLTWH(0, 0, size.width * factor, size.height));

  @override
  bool shouldReclip(covariant _StarClip oldClipper) =>
      oldClipper.factor != factor;
}
