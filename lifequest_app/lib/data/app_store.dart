import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'seed.dart';
import 'auth_store.dart';
import '../utils.dart';

class AppStore extends ChangeNotifier {
  AppStore({
    this.storageKey = AuthStore.legacyDataKey,
    this.legacyKey,
    this.nameHint,
  });

  final String storageKey;
  final String? legacyKey;
  final String? nameHint;

  final List<Dish> dishes = [];
  final List<PackingGroup> packing = [];
  final List<Pet> pets = [];
  final List<NodeEvent> events = [];
  final List<FootprintCity> cities = [];
  final List<Memory> memories = [];
  final List<WorkoutLog> workouts = [];
  final List<LedgerEntry> ledger = [];
  final List<ClothingItem> clothing = [];
  final List<MovieItem> movies = [];
  final List<Achievement> achievements = [];
  final List<Anniversary> anniversaries = [];
  final Map<String, String> measures = {};
  NoteBook noteBook = NoteBook();

  String userName = '小屿';
  String uid = '100298';
  String avatarKind = 'cat';
  int avatarIndex = 0;
  bool notificationsEnabled = false;
  bool dailyReminder = false;

  bool _loaded = false;
  Timer? _saveTimer;

  bool get loaded => _loaded;

  @override
  void dispose() {
    _saveTimer?.cancel();
    super.dispose();
  }

  int get packingDone => packing.fold(0, (sum, group) => sum + group.doneCount);
  int get packingTotal =>
      packing.fold(0, (sum, group) => sum + group.totalCount);

  int get visitedCount => cities.where((city) => city.visited).length;
  int get unvisitedCount => cities.where((city) => !city.visited).length;

  List<WorkoutLog> get workoutsSorted {
    final list = [...workouts]..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  int get weekWorkoutMinutes {
    final now = DateTime.now();
    final monday = dateOnly(now).subtract(Duration(days: now.weekday - 1));
    return workouts
        .where((log) => !dateOnly(log.date).isBefore(monday))
        .fold(0, (sum, log) => sum + log.minutes);
  }

  int get weekWorkoutCount {
    final now = DateTime.now();
    final monday = dateOnly(now).subtract(Duration(days: now.weekday - 1));
    return workouts.where((log) => !dateOnly(log.date).isBefore(monday)).length;
  }

  int get monthWorkoutMinutes {
    final now = DateTime.now();
    return workouts
        .where(
          (log) => log.date.year == now.year && log.date.month == now.month,
        )
        .fold(0, (sum, log) => sum + log.minutes);
  }

  List<LedgerEntry> ledgerInMonth(DateTime month) {
    final list =
        ledger
            .where(
              (entry) =>
                  entry.date.year == month.year &&
                  entry.date.month == month.month,
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<LedgerEntry> get ledgerSorted =>
      [...ledger]..sort((a, b) => b.date.compareTo(a.date));

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    var raw = prefs.getString(storageKey);
    if (raw == null && legacyKey != null) {
      raw = prefs.getString(legacyKey!);
      if (raw != null) {
        // 老版本数据只迁移一次，之后每个账号各存一份。
        await prefs.setString(storageKey, raw);
      }
    }
    if (raw != null) {
      try {
        _fromJson(jsonDecode(raw) as Map<String, dynamic>);
        _loaded = true;
        notifyListeners();
        return;
      } catch (_) {
        // 数据损坏时安静地回到初始手账。
      }
    }
    _seed();
    _loaded = true;
    notifyListeners();
    await _write();
  }

  void _seed() {
    dishes
      ..clear()
      ..addAll(seedDishes());
    packing
      ..clear()
      ..addAll(seedPacking());
    pets
      ..clear()
      ..add(seedPet());
    events
      ..clear()
      ..addAll(seedEvents());
    cities
      ..clear()
      ..addAll(seedCities());
    memories
      ..clear()
      ..addAll(seedMemories());
    workouts
      ..clear()
      ..addAll(seedWorkouts());
    ledger
      ..clear()
      ..addAll(seedLedger());
    clothing
      ..clear()
      ..addAll(seedClothing());
    movies
      ..clear()
      ..addAll(seedMovies());
    achievements
      ..clear()
      ..addAll(seedAchievements());
    anniversaries
      ..clear()
      ..addAll(seedAnniversaries());
    measures
      ..clear()
      ..addAll(seedMeasures());
    noteBook = seedNote();
    userName = nameHint ?? '小屿';
    uid = _uidFor(nameHint);
    avatarKind = 'cat';
    avatarIndex = 0;
    notificationsEnabled = false;
    dailyReminder = true;
  }

  static String _uidFor(String? name) {
    if (name == null) return '100298';
    var hash = 7;
    for (final code in name.codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }
    return '${100000 + hash % 900000}';
  }

  void _fromJson(Map<String, dynamic> map) {
    dishes
      ..clear()
      ..addAll(
        (map['dishes'] as List<dynamic>? ?? []).map(
          (item) => Dish.fromJson(item as Map<String, dynamic>),
        ),
      );

    packing
      ..clear()
      ..addAll(
        (map['packing'] as List<dynamic>? ?? []).map(
          (item) => PackingGroup.fromJson(item as Map<String, dynamic>),
        ),
      );

    pets
      ..clear()
      ..addAll(
        (map['pets'] as List<dynamic>? ?? []).map(
          (item) => Pet.fromJson(item as Map<String, dynamic>),
        ),
      );

    events
      ..clear()
      ..addAll(
        (map['events'] as List<dynamic>? ?? []).map(
          (item) => NodeEvent.fromJson(item as Map<String, dynamic>),
        ),
      );

    cities
      ..clear()
      ..addAll(
        (map['cities'] as List<dynamic>? ?? []).map(
          (item) => FootprintCity.fromJson(item as Map<String, dynamic>),
        ),
      );

    memories
      ..clear()
      ..addAll(
        (map['memories'] as List<dynamic>? ?? []).map(
          (item) => Memory.fromJson(item as Map<String, dynamic>),
        ),
      );

    workouts
      ..clear()
      ..addAll(
        (map['workouts'] as List<dynamic>? ?? []).map(
          (item) => WorkoutLog.fromJson(item as Map<String, dynamic>),
        ),
      );

    ledger
      ..clear()
      ..addAll(
        (map['ledger'] as List<dynamic>? ?? []).map(
          (item) => LedgerEntry.fromJson(item as Map<String, dynamic>),
        ),
      );

    clothing
      ..clear()
      ..addAll(
        (map['clothing'] as List<dynamic>? ?? []).map(
          (item) => ClothingItem.fromJson(item as Map<String, dynamic>),
        ),
      );

    movies
      ..clear()
      ..addAll(
        (map['movies'] as List<dynamic>? ?? []).map(
          (item) => MovieItem.fromJson(item as Map<String, dynamic>),
        ),
      );

    // 旧版本没有这两个字段时给一份示例；用户清空后仍然保持为空。
    achievements.clear();
    final achievementRaw = map['achievements'] as List<dynamic>?;
    if (achievementRaw == null) {
      achievements.addAll(seedAchievements());
    } else {
      achievements.addAll(
        achievementRaw.map(
          (item) => Achievement.fromJson(item as Map<String, dynamic>),
        ),
      );
    }

    anniversaries.clear();
    final anniversaryRaw = map['anniversaries'] as List<dynamic>?;
    if (anniversaryRaw == null) {
      anniversaries.addAll(seedAnniversaries());
    } else {
      anniversaries.addAll(
        anniversaryRaw.map(
          (item) => Anniversary.fromJson(item as Map<String, dynamic>),
        ),
      );
    }

    measures
      ..clear()
      ..addAll(
        (map['measures'] as Map<String, dynamic>? ?? {}).map(
          (key, value) => MapEntry(key, value as String? ?? ''),
        ),
      );

    noteBook = map['noteBook'] is Map<String, dynamic>
        ? NoteBook.fromJson(map['noteBook'] as Map<String, dynamic>)
        : seedNote();
    userName = map['userName'] as String? ?? '小屿';
    uid = map['uid'] as String? ?? '100298';
    avatarKind = map['avatarKind'] as String? ?? 'cat';
    avatarIndex = map['avatarIndex'] as int? ?? 0;
    notificationsEnabled = map['notificationsEnabled'] as bool? ?? false;
    dailyReminder = map['dailyReminder'] as bool? ?? true;

    if (dishes.isEmpty) {
      dishes.addAll(seedDishes());
    } else {
      // 新版本补充的菜品自动并入旧菜单，不动用户自己加的菜。
      final existing = dishes.map((dish) => dish.id).toSet();
      for (final dish in seedDishes()) {
        if (!existing.contains(dish.id)) dishes.add(dish);
      }
    }
    if (packing.isEmpty) packing.addAll(seedPacking());
    if (cities.isEmpty) {
      cities.addAll(seedCities());
    } else {
      // 旧版本只存了 8 座城市，补齐新城市但保持未点亮。
      for (final city in seedCities()) {
        if (!cities.any((item) => item.name == city.name)) {
          cities.add(
            FootprintCity(name: city.name, lat: city.lat, lng: city.lng),
          );
        }
      }
    }
    if (workouts.isEmpty) workouts.addAll(seedWorkouts());
    if (ledger.isEmpty) ledger.addAll(seedLedger());
    if (clothing.isEmpty) clothing.addAll(seedClothing());
    if (movies.isEmpty) movies.addAll(seedMovies());
    if (measures.isEmpty) measures.addAll(seedMeasures());
  }

  Map<String, dynamic> _toJson() => {
    'version': 1,
    'dishes': dishes.map((item) => item.toJson()).toList(),
    'packing': packing.map((item) => item.toJson()).toList(),
    'pets': pets.map((item) => item.toJson()).toList(),
    'events': events.map((item) => item.toJson()).toList(),
    'cities': cities.map((item) => item.toJson()).toList(),
    'memories': memories.map((item) => item.toJson()).toList(),
    'workouts': workouts.map((item) => item.toJson()).toList(),
    'ledger': ledger.map((item) => item.toJson()).toList(),
    'clothing': clothing.map((item) => item.toJson()).toList(),
    'movies': movies.map((item) => item.toJson()).toList(),
    'achievements': achievements.map((item) => item.toJson()).toList(),
    'anniversaries': anniversaries.map((item) => item.toJson()).toList(),
    'measures': measures,
    'noteBook': noteBook.toJson(),
    'userName': userName,
    'uid': uid,
    'avatarKind': avatarKind,
    'avatarIndex': avatarIndex,
    'notificationsEnabled': notificationsEnabled,
    'dailyReminder': dailyReminder,
  };

  Future<void> _write() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode(_toJson()));
  }

  void _changed({bool save = true}) {
    notifyListeners();
    if (!save) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 320), _write);
  }

  Future<void> flush() async {
    _saveTimer?.cancel();
    await _write();
  }

  // ---------- 菜单 ----------
  void addDish(Dish dish) {
    dishes.insert(0, dish);
    _changed();
  }

  void updateDish(Dish dish) {
    final index = dishes.indexWhere((item) => item.id == dish.id);
    if (index >= 0) dishes[index] = dish;
    _changed();
  }

  void toggleDishSaved(String id) {
    final dish = dishes.where((item) => item.id == id).firstOrNull;
    if (dish == null) return;
    dish.saved = !dish.saved;
    _changed();
  }

  void toggleDishPlan(String id, {required bool today}) {
    final dish = dishes.where((item) => item.id == id).firstOrNull;
    if (dish == null) return;
    if (today) {
      dish.plannedToday = !dish.plannedToday;
    } else {
      dish.plannedWeek = !dish.plannedWeek;
    }
    _changed();
  }

  // ---------- 行李 ----------
  void togglePackingItem(String groupId, String itemId) {
    final group = packing.where((item) => item.id == groupId).firstOrNull;
    if (group == null) return;
    final item = group.items.where((entry) => entry.id == itemId).firstOrNull;
    if (item == null) return;
    item.done = !item.done;
    _changed();
  }

  void deletePackingItem(String groupId, String itemId) {
    final group = packing.where((item) => item.id == groupId).firstOrNull;
    if (group == null) return;
    group.items.removeWhere((entry) => entry.id == itemId);
    _changed();
  }

  void addPackingItem(String groupId, String name) {
    final group = packing.where((item) => item.id == groupId).firstOrNull;
    if (group == null || name.trim().isEmpty) return;
    group.items.add(PackingItem(id: newId('pack'), name: name.trim()));
    _changed();
  }

  void addPackingGroup(String name) {
    if (name.trim().isEmpty) return;
    packing.add(PackingGroup(id: newId('group'), name: name.trim()));
    _changed();
  }

  void uncheckPacking() {
    for (final group in packing) {
      for (final item in group.items) {
        item.done = false;
      }
    }
    _changed();
  }

  // ---------- 宠物 ----------
  void addPet(Pet pet) {
    pets.add(pet);
    _changed();
  }

  void updatePet(Pet pet) {
    final index = pets.indexWhere((item) => item.id == pet.id);
    if (index >= 0) pets[index] = pet;
    _changed();
  }

  void deletePet(String id) {
    pets.removeWhere((pet) => pet.id == id);
    _changed();
  }

  void logWeight(String petId, double weight) {
    final pet = pets.where((item) => item.id == petId).firstOrNull;
    if (pet == null) return;
    pet.weight = weight;
    pet.weightDate = DateTime.now();
    _changed();
  }

  void completeCare(String petId, String type) {
    final pet = pets.where((item) => item.id == petId).firstOrNull;
    if (pet == null) return;
    switch (type) {
      case 'internal':
        pet.completeInternal();
        break;
      case 'external':
        pet.completeExternal();
        break;
      case 'litter':
        pet.completeLitter();
        break;
      case 'vaccine':
        pet.completeVaccine();
        break;
    }
    _changed();
  }

  // ---------- 足迹 ----------
  void toggleCity(String name) {
    final city = cities.where((item) => item.name == name).firstOrNull;
    if (city == null) return;
    city.visited = !city.visited;
    _changed();
  }

  void addMemory(Memory memory) {
    memories.insert(0, memory);
    _changed();
  }

  void deleteMemory(String id) {
    memories.removeWhere((memory) => memory.id == id);
    _changed();
  }

  // ---------- 人生节点 ----------
  void addEvent(NodeEvent event) {
    events.add(event);
    _changed();
  }

  void deleteEvent(String id) {
    events.removeWhere((event) => event.id == id);
    _changed();
  }

  List<NodeEvent> eventsOn(DateTime date) =>
      events.where((event) => sameDay(event.date, date)).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  // ---------- 成就墙 ----------
  void addAchievement(Achievement achievement) {
    achievements.add(achievement);
    _changed();
  }

  void updateAchievement(Achievement achievement) {
    final index = achievements.indexWhere((item) => item.id == achievement.id);
    if (index >= 0) achievements[index] = achievement;
    _changed();
  }

  void deleteAchievement(String id) {
    achievements.removeWhere((item) => item.id == id);
    _changed();
  }

  // ---------- 纪念日 ----------
  void addAnniversary(Anniversary anniversary) {
    anniversaries.add(anniversary);
    _changed();
  }

  void updateAnniversary(Anniversary anniversary) {
    final index = anniversaries.indexWhere((item) => item.id == anniversary.id);
    if (index >= 0) anniversaries[index] = anniversary;
    _changed();
  }

  void deleteAnniversary(String id) {
    anniversaries.removeWhere((item) => item.id == id);
    _changed();
  }

  // ---------- 随手记 ----------
  void setNoteTemplate(int template) {
    noteBook.template = template;
    _changed();
  }

  void setNotePage(int index, String text, {bool notify = false}) {
    if (index < 0 || index >= noteBook.pages.length) return;
    noteBook.pages[index] = text;
    if (notify) {
      _changed();
    } else {
      _saveTimer?.cancel();
      _saveTimer = Timer(const Duration(milliseconds: 420), _write);
    }
  }

  void clearNotePage(int index) {
    if (index < 0 || index >= noteBook.pages.length) return;
    noteBook.pages[index] = '';
    _changed();
  }

  // ---------- 运动 ----------
  void addWorkout(WorkoutLog log) {
    workouts.add(log);
    _changed();
  }

  void deleteWorkout(String id) {
    workouts.removeWhere((log) => log.id == id);
    _changed();
  }

  // ---------- 记账 ----------
  void addLedgerEntry(LedgerEntry entry) {
    ledger.add(entry);
    _changed();
  }

  void deleteLedgerEntry(String id) {
    ledger.removeWhere((entry) => entry.id == id);
    _changed();
  }

  // ---------- 衣物 ----------
  void addClothing(ClothingItem item) {
    clothing.insert(0, item);
    _changed();
  }

  void updateClothing(ClothingItem item) {
    final index = clothing.indexWhere((entry) => entry.id == item.id);
    if (index >= 0) clothing[index] = item;
    _changed();
  }

  void deleteClothing(String id) {
    clothing.removeWhere((item) => item.id == id);
    _changed();
  }

  void setMeasure(String key, String value) {
    measures[key] = value.trim();
    _changed();
  }

  // ---------- 影视 ----------
  void addMovie(MovieItem movie) {
    movies.insert(0, movie);
    _changed();
  }

  void updateMovie(MovieItem movie) {
    final index = movies.indexWhere((item) => item.id == movie.id);
    if (index >= 0) movies[index] = movie;
    _changed();
  }

  void setMovieStatus(String id, String status) {
    final movie = movies.where((item) => item.id == id).firstOrNull;
    if (movie == null) return;
    movie.status = status;
    _changed();
  }

  void setMovieRating(String id, double rating) {
    final movie = movies.where((item) => item.id == id).firstOrNull;
    if (movie == null) return;
    movie.rating = rating;
    _changed();
  }

  void toggleMovieFavorite(String id) {
    final movie = movies.where((item) => item.id == id).firstOrNull;
    if (movie == null) return;
    movie.favorite = !movie.favorite;
    _changed();
  }

  void deleteMovie(String id) {
    movies.removeWhere((item) => item.id == id);
    _changed();
  }

  // ---------- 我的 ----------
  void setUserName(String name) {
    if (name.trim().isEmpty) return;
    userName = name.trim();
    _changed();
  }

  void setAvatar(String kind, int index) {
    avatarKind = kind;
    avatarIndex = index;
    _changed();
  }

  // ---------- 一键重置 ----------
  void resetMenu({bool sample = false}) {
    dishes.clear();
    if (sample) dishes.addAll(seedDishes());
    _changed();
  }

  void resetPacking({bool sample = false}) {
    packing.clear();
    if (sample) packing.addAll(seedPacking());
    _changed();
  }

  void resetWorkouts({bool sample = false}) {
    workouts.clear();
    if (sample) workouts.addAll(seedWorkouts());
    _changed();
  }

  void resetLedger({bool sample = false}) {
    ledger.clear();
    if (sample) ledger.addAll(seedLedger());
    _changed();
  }

  void resetCloset({bool sample = false}) {
    clothing.clear();
    measures.clear();
    if (sample) {
      clothing.addAll(seedClothing());
      measures.addAll(seedMeasures());
    }
    _changed();
  }

  void resetPets({bool sample = false}) {
    pets.clear();
    if (sample) pets.add(seedPet());
    _changed();
  }

  void resetMovies({bool sample = false}) {
    movies.clear();
    if (sample) movies.addAll(seedMovies());
    _changed();
  }

  void resetFootprints({bool sample = false}) {
    cities.clear();
    for (final city in seedCities()) {
      cities.add(
        FootprintCity(
          name: city.name,
          lat: city.lat,
          lng: city.lng,
          visited: sample ? city.visited : false,
        ),
      );
    }
    memories.clear();
    if (sample) memories.addAll(seedMemories());
    _changed();
  }

  void resetLifeNodes({bool sample = false}) {
    events.clear();
    achievements.clear();
    anniversaries.clear();
    if (sample) {
      events.addAll(seedEvents());
      achievements.addAll(seedAchievements());
      anniversaries.addAll(seedAnniversaries());
    }
    _changed();
  }

  void setNotifications(bool value) {
    notificationsEnabled = value;
    _changed();
  }

  void setDailyReminder(bool value) {
    dailyReminder = value;
    _changed();
  }

  String exportJson() => const JsonEncoder.withIndent('  ').convert(_toJson());
}

extension FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
