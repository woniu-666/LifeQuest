import '../utils.dart';

class Dish {
  Dish({
    required this.id,
    required this.name,
    required this.category,
    required this.art,
    this.store = '',
    this.taste = '',
    this.note = '',
    this.saved = false,
    this.plannedToday = false,
    this.plannedWeek = false,
  });

  String id;
  String name;
  String category;
  String art;
  String store;
  String taste;
  String note;
  bool saved;
  bool plannedToday;
  bool plannedWeek;

  factory Dish.fromJson(Map<String, dynamic> json) => Dish(
    id: json['id'] as String? ?? newId('dish'),
    name: json['name'] as String? ?? '未命名菜品',
    category: json['category'] as String? ?? '素菜',
    art: json['art'] as String? ?? 'veg',
    store: json['store'] as String? ?? '',
    taste: json['taste'] as String? ?? '',
    note: json['note'] as String? ?? '',
    saved: json['saved'] as bool? ?? false,
    plannedToday: json['plannedToday'] as bool? ?? false,
    plannedWeek: json['plannedWeek'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'art': art,
    'store': store,
    'taste': taste,
    'note': note,
    'saved': saved,
    'plannedToday': plannedToday,
    'plannedWeek': plannedWeek,
  };
}

class PackingItem {
  PackingItem({required this.id, required this.name, this.done = false});

  String id;
  String name;
  bool done;

  factory PackingItem.fromJson(Map<String, dynamic> json) => PackingItem(
    id: json['id'] as String? ?? newId('item'),
    name: json['name'] as String? ?? '新物品',
    done: json['done'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'done': done};
}

class PackingGroup {
  PackingGroup({required this.id, required this.name, List<PackingItem>? items})
    : items = items ?? [];

  String id;
  String name;
  List<PackingItem> items;

  int get doneCount => items.where((item) => item.done).length;
  int get totalCount => items.length;

  factory PackingGroup.fromJson(Map<String, dynamic> json) => PackingGroup(
    id: json['id'] as String? ?? newId('group'),
    name: json['name'] as String? ?? '新分组',
    items: (json['items'] as List<dynamic>? ?? [])
        .map((item) => PackingItem.fromJson(item as Map<String, dynamic>))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'items': items.map((item) => item.toJson()).toList(),
  };
}

class Pet {
  Pet({
    required this.id,
    required this.name,
    required this.birthday,
    required this.avatarKind,
    required this.avatarIndex,
    required this.createdAt,
    this.weight = 0,
    DateTime? weightDate,
    this.internalDays = 0,
    this.externalDays = 0,
    this.litterDays = 0,
    this.nextInternal,
    this.nextExternal,
    this.nextLitter,
    this.nextVaccine,
    this.vaccineName = '',
    this.note = '',
  }) : weightDate = weightDate ?? createdAt;

  String id;
  String name;
  DateTime birthday;
  String avatarKind; // cat / dog
  int avatarIndex;
  DateTime createdAt;
  double weight;
  DateTime weightDate;
  int internalDays;
  int externalDays;
  int litterDays;
  DateTime? nextInternal;
  DateTime? nextExternal;
  DateTime? nextLitter;
  DateTime? nextVaccine;
  String vaccineName;
  String note;

  String get age => ageLabel(birthday);

  factory Pet.fromJson(Map<String, dynamic> json) => Pet(
    id: json['id'] as String? ?? newId('pet'),
    name: json['name'] as String? ?? '未命名',
    birthday:
        DateTime.tryParse(json['birthday'] as String? ?? '') ?? DateTime.now(),
    avatarKind: json['avatarKind'] as String? ?? 'cat',
    avatarIndex: json['avatarIndex'] as int? ?? 0,
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    weight: (json['weight'] as num?)?.toDouble() ?? 0,
    weightDate: DateTime.tryParse(json['weightDate'] as String? ?? ''),
    internalDays: json['internalDays'] as int? ?? 0,
    externalDays: json['externalDays'] as int? ?? 0,
    litterDays: json['litterDays'] as int? ?? 0,
    nextInternal: DateTime.tryParse(json['nextInternal'] as String? ?? ''),
    nextExternal: DateTime.tryParse(json['nextExternal'] as String? ?? ''),
    nextLitter: DateTime.tryParse(json['nextLitter'] as String? ?? ''),
    nextVaccine: DateTime.tryParse(json['nextVaccine'] as String? ?? ''),
    vaccineName: json['vaccineName'] as String? ?? '',
    note: json['note'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'birthday': birthday.toIso8601String(),
    'avatarKind': avatarKind,
    'avatarIndex': avatarIndex,
    'createdAt': createdAt.toIso8601String(),
    'weight': weight,
    'weightDate': weightDate.toIso8601String(),
    'internalDays': internalDays,
    'externalDays': externalDays,
    'litterDays': litterDays,
    'nextInternal': nextInternal?.toIso8601String(),
    'nextExternal': nextExternal?.toIso8601String(),
    'nextLitter': nextLitter?.toIso8601String(),
    'nextVaccine': nextVaccine?.toIso8601String(),
    'vaccineName': vaccineName,
    'note': note,
  };

  void completeInternal() {
    if (internalDays > 0) {
      nextInternal = (nextInternal ?? DateTime.now()).add(
        Duration(days: internalDays),
      );
    }
  }

  void completeExternal() {
    if (externalDays > 0) {
      nextExternal = (nextExternal ?? DateTime.now()).add(
        Duration(days: externalDays),
      );
    }
  }

  void completeLitter() {
    if (litterDays > 0) {
      nextLitter = (nextLitter ?? DateTime.now()).add(
        Duration(days: litterDays),
      );
    }
  }

  void completeVaccine() {
    nextVaccine = (nextVaccine ?? DateTime.now()).add(
      const Duration(days: 365),
    );
  }
}

class NodeEvent {
  NodeEvent({
    required this.id,
    required this.date,
    required this.title,
    this.colorIndex = 0,
  });

  String id;
  DateTime date;
  String title;
  int colorIndex;

  factory NodeEvent.fromJson(Map<String, dynamic> json) => NodeEvent(
    id: json['id'] as String? ?? newId('node'),
    date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
    title: json['title'] as String? ?? '一件小事',
    colorIndex: json['colorIndex'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'title': title,
    'colorIndex': colorIndex,
  };
}

/// 成就墙上的奖牌，level 越大代表这件事越有分量。
class Achievement {
  Achievement({
    required this.id,
    required this.title,
    required this.date,
    this.note = '',
    this.level = 1,
  });

  String id;
  String title;
  DateTime date;
  String note;
  int level; // 0 小成就 · 1 值得纪念 · 2 重要时刻

  factory Achievement.fromJson(Map<String, dynamic> json) => Achievement(
    id: json['id'] as String? ?? newId('achv'),
    title: json['title'] as String? ?? '一件做到了的事',
    date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
    note: json['note'] as String? ?? '',
    level: (json['level'] as int? ?? 1).clamp(0, 2),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'date': date.toIso8601String(),
    'note': note,
    'level': level,
  };
}

/// 纪念日：可以是每年重复，也可以只纪念某一天。
class Anniversary {
  Anniversary({
    required this.id,
    required this.title,
    required this.date,
    this.note = '',
    this.yearly = true,
    this.colorIndex = 0,
  });

  String id;
  String title;
  DateTime date;
  String note;
  bool yearly;
  int colorIndex;

  factory Anniversary.fromJson(Map<String, dynamic> json) => Anniversary(
    id: json['id'] as String? ?? newId('anniv'),
    title: json['title'] as String? ?? '一个纪念日',
    date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
    note: json['note'] as String? ?? '',
    yearly: json['yearly'] as bool? ?? true,
    colorIndex: json['colorIndex'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'date': date.toIso8601String(),
    'note': note,
    'yearly': yearly,
    'colorIndex': colorIndex,
  };
}

/// 内置城市坐标，按城市名兜底，兼容旧版本只存了 x/y 的本地数据。
const Map<String, List<double>> knownCityCoords = {
  '北京': [39.9042, 116.4074],
  '上海': [31.2304, 121.4737],
  '广州': [23.1291, 113.2644],
  '深圳': [22.5431, 114.0579],
  '成都': [30.5728, 104.0668],
  '杭州': [30.2741, 120.1551],
  '西安': [34.3416, 108.9398],
  '青岛': [36.0671, 120.3826],
  '厦门': [24.4798, 118.0894],
  '大理': [25.6065, 100.2676],
  '重庆': [29.5630, 106.5516],
  '南京': [32.0603, 118.7969],
  '武汉': [30.5928, 114.3055],
  '长沙': [28.2282, 112.9388],
  '苏州': [31.2989, 120.5853],
  '昆明': [24.8801, 102.8329],
  '哈尔滨': [45.8038, 126.5350],
  '拉萨': [29.6520, 91.1721],
  '三亚': [18.2528, 109.5119],
  '香港': [22.3193, 114.1694],
};

class FootprintCity {
  FootprintCity({
    required this.name,
    required this.lat,
    required this.lng,
    this.visited = false,
  });

  String name;
  double lat;
  double lng;
  bool visited;

  factory FootprintCity.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as String? ?? '某地';
    final fallback = knownCityCoords[name] ?? const [34.5, 104.0];
    return FootprintCity(
      name: name,
      lat: (json['lat'] as num?)?.toDouble() ?? fallback[0],
      lng: (json['lng'] as num?)?.toDouble() ?? fallback[1],
      visited: json['visited'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'lat': lat,
    'lng': lng,
    'visited': visited,
  };
}

class Memory {
  Memory({
    required this.id,
    required this.city,
    required this.title,
    required this.text,
    required this.date,
    this.art = 'sea',
  });

  String id;
  String city;
  String title;
  String text;
  DateTime date;
  String art;

  factory Memory.fromJson(Map<String, dynamic> json) => Memory(
    id: json['id'] as String? ?? newId('memory'),
    city: json['city'] as String? ?? '',
    title: json['title'] as String? ?? '一段回忆',
    text: json['text'] as String? ?? '',
    date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
    art: json['art'] as String? ?? 'sea',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'city': city,
    'title': title,
    'text': text,
    'date': date.toIso8601String(),
    'art': art,
  };
}

class NoteBook {
  NoteBook({this.template = 0, List<String>? pages})
    : pages = (pages == null || pages.isEmpty)
          ? List<String>.filled(4, '')
          : List<String>.generate(
              4,
              (index) => index < pages.length ? pages[index] : '',
            );

  int template;
  List<String> pages;

  factory NoteBook.fromJson(Map<String, dynamic> json) => NoteBook(
    template: json['template'] as int? ?? 0,
    pages: (json['pages'] as List<dynamic>? ?? [])
        .map((page) => page as String)
        .toList(),
  );

  Map<String, dynamic> toJson() => {'template': template, 'pages': pages};
}

class Idea {
  const Idea(this.title, this.meta, this.category);

  final String title;
  final String meta;
  final String category;
}

class WorkoutLog {
  WorkoutLog({
    required this.id,
    required this.date,
    required this.type,
    required this.minutes,
    this.feel = '刚好',
    this.note = '',
  });

  String id;
  DateTime date;
  String type;
  int minutes;
  String feel;
  String note;

  factory WorkoutLog.fromJson(Map<String, dynamic> json) => WorkoutLog(
    id: json['id'] as String? ?? newId('workout'),
    date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
    type: json['type'] as String? ?? '散步',
    minutes: json['minutes'] as int? ?? 0,
    feel: json['feel'] as String? ?? '刚好',
    note: json['note'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'type': type,
    'minutes': minutes,
    'feel': feel,
    'note': note,
  };
}

class LedgerEntry {
  LedgerEntry({
    required this.id,
    required this.date,
    required this.amount,
    required this.category,
    this.income = false,
    this.note = '',
  });

  String id;
  DateTime date;
  double amount;
  String category;
  bool income;
  String note;

  factory LedgerEntry.fromJson(Map<String, dynamic> json) => LedgerEntry(
    id: json['id'] as String? ?? newId('ledger'),
    date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
    amount: (json['amount'] as num?)?.toDouble() ?? 0,
    category: json['category'] as String? ?? '其他',
    income: json['income'] as bool? ?? false,
    note: json['note'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'amount': amount,
    'category': category,
    'income': income,
    'note': note,
  };
}

class ClothingItem {
  ClothingItem({
    required this.id,
    required this.name,
    required this.category,
    required this.size,
    this.brand = '',
    this.note = '',
    this.colorIndex = 0,
  });

  String id;
  String name;
  String category;
  String size;
  String brand;
  String note;
  int colorIndex;

  factory ClothingItem.fromJson(Map<String, dynamic> json) => ClothingItem(
    id: json['id'] as String? ?? newId('cloth'),
    name: json['name'] as String? ?? '一件衣服',
    category: json['category'] as String? ?? '上装',
    size: json['size'] as String? ?? '',
    brand: json['brand'] as String? ?? '',
    note: json['note'] as String? ?? '',
    colorIndex: json['colorIndex'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'size': size,
    'brand': brand,
    'note': note,
    'colorIndex': colorIndex,
  };
}

class MovieItem {
  MovieItem({
    required this.id,
    required this.title,
    required this.year,
    this.kind = '电影',
    this.status = 'want',
    this.rating = 0,
    this.note = '',
    this.favorite = false,
  });

  String id;
  String title;
  int year;
  String kind; // 电影 / 剧集 / 动画 / 纪录片
  String status; // want / watching / watched
  double rating; // 0 - 5
  String note;
  bool favorite;

  factory MovieItem.fromJson(Map<String, dynamic> json) => MovieItem(
    id: json['id'] as String? ?? newId('movie'),
    title: json['title'] as String? ?? '未命名',
    year: json['year'] as int? ?? 2024,
    kind: json['kind'] as String? ?? '电影',
    status: json['status'] as String? ?? 'want',
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    note: json['note'] as String? ?? '',
    favorite: json['favorite'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'year': year,
    'kind': kind,
    'status': status,
    'rating': rating,
    'note': note,
    'favorite': favorite,
  };
}
