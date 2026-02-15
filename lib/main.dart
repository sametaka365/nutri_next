import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
void main() {
  runApp(const NutriNextApp());
}

class NutriNextApp extends StatelessWidget {
  const NutriNextApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nutri Next',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
      ),
      home: const HomePage(),
    );
  }
}

enum MealType { breakfast, lunch, dinner, snack }

extension MealTypeLabel on MealType {
  String get label {
    switch (this) {
      case MealType.breakfast:
        return '朝食';
      case MealType.lunch:
        return '昼食';
      case MealType.dinner:
        return '夕食';
      case MealType.snack:
        return '間食';
    }
  }
}

MealType mealTypeFromName(String? name) {
  for (final t in MealType.values) {
    if (t.name == name) return t;
  }
  return MealType.breakfast;
}

class MealEntry {
  final String id;
  final String foodName;
  final MealType mealType;
  final double grams;
  final double kcal;
  final double protein;
  final double fat;
  final double carb;
  final DateTime createdAt;

  const MealEntry({
    required this.id,
    required this.foodName,
    required this.mealType,
    required this.grams,
    required this.kcal,
    required this.protein,
    required this.fat,
    required this.carb,
    required this.createdAt,
  });

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  factory MealEntry.fromJson(Map<String, dynamic> json) {
    return MealEntry(
      id: (json['id'] as String?) ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      foodName: (json['foodName'] as String?) ?? '',
      mealType: mealTypeFromName(json['mealType'] as String?),
      grams: _toDouble(json['grams']),
      kcal: _toDouble(json['kcal']),
      protein: _toDouble(json['protein']),
      fat: _toDouble(json['fat']),
      carb: _toDouble(json['carb']),
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'foodName': foodName,
      'mealType': mealType.name,
      'grams': grams,
      'kcal': kcal,
      'protein': protein,
      'fat': fat,
      'carb': carb,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class FoodMaster {
  final String name;
  final double kcalPer100g;
  final double proteinPer100g;
  final double fatPer100g;
  final double carbPer100g;
  final String? barcode; // サンプル用

  const FoodMaster({
    required this.name,
    required this.kcalPer100g,
    required this.proteinPer100g,
    required this.fatPer100g,
    required this.carbPer100g,
    this.barcode,
  });
}

const List<FoodMaster> foodCatalog = [
  FoodMaster(
    name: '白ごはん',
    kcalPer100g: 156,
    proteinPer100g: 2.5,
    fatPer100g: 0.3,
    carbPer100g: 37.1,
    barcode: '4900000000001',
  ),
  FoodMaster(
    name: '玄米ごはん',
    kcalPer100g: 152,
    proteinPer100g: 2.8,
    fatPer100g: 1.0,
    carbPer100g: 35.6,
    barcode: '4900000000002',
  ),
  FoodMaster(
    name: '食パン',
    kcalPer100g: 248,
    proteinPer100g: 8.9,
    fatPer100g: 4.1,
    carbPer100g: 46.7,
    barcode: '4900000000003',
  ),
  FoodMaster(
    name: 'うどん（ゆで）',
    kcalPer100g: 95,
    proteinPer100g: 2.6,
    fatPer100g: 0.4,
    carbPer100g: 21.6,
  ),
  FoodMaster(
    name: 'そば（ゆで）',
    kcalPer100g: 130,
    proteinPer100g: 4.8,
    fatPer100g: 1.0,
    carbPer100g: 26.0,
  ),
  FoodMaster(
    name: '鶏むね肉（皮なし）',
    kcalPer100g: 113,
    proteinPer100g: 24.4,
    fatPer100g: 1.9,
    carbPer100g: 0,
    barcode: '4900000000004',
  ),
  FoodMaster(
    name: '鶏もも肉（皮つき）',
    kcalPer100g: 190,
    proteinPer100g: 16.6,
    fatPer100g: 14.2,
    carbPer100g: 0,
  ),
  FoodMaster(
    name: '卵（全卵）',
    kcalPer100g: 142,
    proteinPer100g: 12.2,
    fatPer100g: 10.2,
    carbPer100g: 0.4,
  ),
  FoodMaster(
    name: 'ツナ水煮',
    kcalPer100g: 70,
    proteinPer100g: 16.0,
    fatPer100g: 0.7,
    carbPer100g: 0.1,
    barcode: '4900000000005',
  ),
  FoodMaster(
    name: '鮭',
    kcalPer100g: 124,
    proteinPer100g: 22.3,
    fatPer100g: 4.1,
    carbPer100g: 0.1,
  ),
  FoodMaster(
    name: 'さば',
    kcalPer100g: 211,
    proteinPer100g: 20.6,
    fatPer100g: 16.8,
    carbPer100g: 0.2,
  ),
  FoodMaster(
    name: '木綿豆腐',
    kcalPer100g: 73,
    proteinPer100g: 7.0,
    fatPer100g: 4.9,
    carbPer100g: 1.5,
    barcode: '4900000000006',
  ),
  FoodMaster(
    name: '納豆',
    kcalPer100g: 190,
    proteinPer100g: 16.5,
    fatPer100g: 10.0,
    carbPer100g: 12.1,
  ),
  FoodMaster(
    name: '牛乳',
    kcalPer100g: 61,
    proteinPer100g: 3.3,
    fatPer100g: 3.8,
    carbPer100g: 4.8,
    barcode: '4900000000007',
  ),
  FoodMaster(
    name: 'ヨーグルト（無糖）',
    kcalPer100g: 56,
    proteinPer100g: 3.6,
    fatPer100g: 3.0,
    carbPer100g: 4.9,
  ),
  FoodMaster(
    name: 'バナナ',
    kcalPer100g: 86,
    proteinPer100g: 1.1,
    fatPer100g: 0.2,
    carbPer100g: 22.5,
  ),
  FoodMaster(
    name: 'りんご',
    kcalPer100g: 56,
    proteinPer100g: 0.2,
    fatPer100g: 0.1,
    carbPer100g: 15.2,
  ),
  FoodMaster(
    name: 'ブロッコリー',
    kcalPer100g: 37,
    proteinPer100g: 4.3,
    fatPer100g: 0.5,
    carbPer100g: 5.2,
  ),
  FoodMaster(
    name: 'キャベツ',
    kcalPer100g: 23,
    proteinPer100g: 1.3,
    fatPer100g: 0.2,
    carbPer100g: 5.2,
  ),
  FoodMaster(
    name: 'オリーブオイル',
    kcalPer100g: 894,
    proteinPer100g: 0,
    fatPer100g: 100,
    carbPer100g: 0,
  ),
];

final Map<String, FoodMaster> barcodeIndex = {
  for (final f in foodCatalog)
    if (f.barcode != null) f.barcode!: f,
};
class OffProductLookup {
  final FoodMaster food;
  final double? servingSizeG;
  final String? nutriGrade;
  final bool hasNutrition;

  const OffProductLookup({
    required this.food,
    required this.servingSizeG,
    required this.nutriGrade,
    required this.hasNutrition,
  });
}

class OpenFoodFactsApi {
  static final Map<String, OffProductLookup?> _cache = {};

  static Future<OffProductLookup?> fetchByBarcode(String barcode) async {
    if (_cache.containsKey(barcode)) return _cache[barcode];

    try {
      final uri = Uri.https(
        'world.openfoodfacts.org',
        '/api/v2/product/$barcode.json',
        {
          'fields':
              'product_name,product_name_ja,brands,serving_size,nutriments,nutrition_grades',
        },
      );

      final res = await http.get(
        uri,
        headers: const {
          'Accept': 'application/json',
          // 実運用では連絡先メールを自分のものに変更してね
          'User-Agent': 'NutriNext/0.1 (contact@example.com)',
        },
      ).timeout(const Duration(seconds: 10));

      if (res.statusCode != 200) {
        _cache[barcode] = null;
        return null;
      }

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! Map) {
        _cache[barcode] = null;
        return null;
      }

      final status = decoded['status'];
      if (status is! num || status.toInt() != 1) {
        _cache[barcode] = null;
        return null;
      }

      final product = decoded['product'];
      if (product is! Map) {
        _cache[barcode] = null;
        return null;
      }

      final nutriments = product['nutriments'];
      final Map nutrimentsMap = nutriments is Map ? nutriments : {};

      final kcal = _firstNum(nutrimentsMap, [
            'energy-kcal_100g',
            'energy_kcal_100g',
            'energy-kcal',
            'energy_kcal',
          ]) ??
          0.0;
      final protein = _firstNum(nutrimentsMap, [
            'proteins_100g',
            'proteins',
          ]) ??
          0.0;
      final fat = _firstNum(nutrimentsMap, [
            'fat_100g',
            'fat',
          ]) ??
          0.0;
      final carb = _firstNum(nutrimentsMap, [
            'carbohydrates_100g',
            'carbohydrates',
          ]) ??
          0.0;

      final jaName = (product['product_name_ja'] ?? '').toString().trim();
      final rawName = jaName.isNotEmpty
          ? jaName
          : (product['product_name'] ?? '').toString().trim();
      final name = rawName.isEmpty ? '商品($barcode)' : rawName;

      final servingSizeG = _parseServingSizeG(product['serving_size']);
      final ng = (product['nutrition_grades'] ?? '').toString().trim();

      final hasNutrition = kcal > 0 || protein > 0 || fat > 0 || carb > 0;

      final result = OffProductLookup(
        food: FoodMaster(
          name: name,
          kcalPer100g: kcal,
          proteinPer100g: protein,
          fatPer100g: fat,
          carbPer100g: carb,
          barcode: barcode,
        ),
        servingSizeG: servingSizeG,
        nutriGrade: ng.isEmpty ? null : ng,
        hasNutrition: hasNutrition,
      );

      _cache[barcode] = result;
      return result;
    } catch (_) {
      _cache[barcode] = null;
      return null;
    }
  }

  static double? _firstNum(Map map, List<String> keys) {
    for (final k in keys) {
      if (!map.containsKey(k)) continue;
      final n = _asDouble(map[k]);
      if (n != null) return n;
    }
    return null;
  }

  static double? _asDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) {
      final normalized = v.replaceAll(',', '.').trim();
      return double.tryParse(normalized);
    }
    return null;
  }

  static double? _parseServingSizeG(dynamic serving) {
    if (serving == null) return null;
    final s = serving.toString().replaceAll(',', '.');
    final m = RegExp(r'(\d+(?:\.\d+)?)\s*(g|ml)', caseSensitive: false)
        .firstMatch(s);
    if (m == null) return null;
    final v = double.tryParse(m.group(1)!);
    if (v == null || v <= 0) return null;
    return v;
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const String _entriesKey = 'meal_entries_v3';
  static const String _goalKey = 'goal_kcal_v1';

  bool _loading = true;
  final List<MealEntry> _entries = [];
  double _targetKcal = 2000.0;

  double get totalKcal => _entries.fold(0.0, (s, e) => s + e.kcal);
  double get totalProtein => _entries.fold(0.0, (s, e) => s + e.protein);
  double get totalFat => _entries.fold(0.0, (s, e) => s + e.fat);
  double get totalCarb => _entries.fold(0.0, (s, e) => s + e.carb);

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final prefs = await SharedPreferences.getInstance();

    _targetKcal = prefs.getDouble(_goalKey) ?? 2000.0;

    final raw = prefs.getString(_entriesKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final loaded = <MealEntry>[];
          for (final item in decoded) {
            if (item is Map<String, dynamic>) {
              loaded.add(MealEntry.fromJson(item));
            } else if (item is Map) {
              loaded.add(MealEntry.fromJson(Map<String, dynamic>.from(item)));
            }
          }
          loaded.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          _entries
            ..clear()
            ..addAll(loaded);
        }
      } catch (_) {
        // 壊れたJSONは無視
      }
    }

    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _saveEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(_entries.map((e) => e.toJson()).toList());
    await prefs.setString(_entriesKey, raw);
  }

  Future<void> _saveGoal(double goal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_goalKey, goal);
    if (!mounted) return;
    setState(() => _targetKcal = goal);
  }

  Future<void> _addEntry(MealEntry entry) async {
    setState(() => _entries.insert(0, entry));
    await _saveEntries();
  }

  Future<void> _removeEntry(String id) async {
    setState(() => _entries.removeWhere((e) => e.id == id));
    await _saveEntries();
  }

  Future<void> _clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_entriesKey);
    if (!mounted) return;
    setState(() => _entries.clear());
  }

  Future<void> _openGoalDialog() async {
    final formKey = GlobalKey<FormState>();
    final controller =
        TextEditingController(text: _targetKcal.toStringAsFixed(0));

    final result = await showDialog<double>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('目標カロリー設定'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: '1日の目標 kcal',
              hintText: '例: 2000',
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return '入力してね';
              final n = double.tryParse(v);
              if (n == null) return '数値で入力してね';
              if (n < 800) return '800以上にしてね';
              if (n > 5000) return '5000以下にしてね';
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(context, double.parse(controller.text));
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );

    if (result != null) {
      await _saveGoal(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final remaining = _targetKcal - totalKcal;
    final progress =
        _targetKcal <= 0 ? 0.0 : (totalKcal / _targetKcal).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nutri Next'),
        actions: [
          IconButton(
            tooltip: '目標カロリー',
            onPressed: _openGoalDialog,
            icon: const Icon(Icons.flag_outlined),
          ),
          IconButton(
            tooltip: '全削除',
            onPressed: _entries.isEmpty
                ? null
                : () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('すべて削除'),
                        content: const Text('ログを全部削除しますか？'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('キャンセル'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('削除'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) await _clearAll();
                  },
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await showDialog<MealEntry>(
            context: context,
            builder: (_) => const AddMealDialog(),
          );
          if (result != null) await _addEntry(result);
        },
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Text(
                                '今日の合計',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const Spacer(),
                              Text(
                                '${totalKcal.toStringAsFixed(0)} / ${_targetKcal.toStringAsFixed(0)} kcal',
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(value: progress),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text('P ${totalProtein.toStringAsFixed(1)}g'),
                              Text('F ${totalFat.toStringAsFixed(1)}g'),
                              Text('C ${totalCarb.toStringAsFixed(1)}g'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              remaining >= 0
                                  ? 'あと ${remaining.toStringAsFixed(0)} kcal'
                                  : '${(-remaining).toStringAsFixed(0)} kcal オーバー',
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '※ ログ長押しで削除 / 旗アイコンで目標変更',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _entries.isEmpty
                      ? const Center(
                          child: Text(
                            'まだログがありません。\n右下の＋から追加しよう',
                            textAlign: TextAlign.center,
                          ),
                        )
                      : ListView.separated(
                          padding:
                              const EdgeInsets.fromLTRB(12, 0, 12, 12),
                          itemCount: _entries.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final e = _entries[i];
                            return Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  child: Text(
                                    e.mealType.label.substring(0, 1),
                                  ),
                                ),
                                title: Text(e.foodName),
                                subtitle: Text(
                                  '${e.mealType.label} • ${e.grams.toStringAsFixed(0)}g • ${_fmt(e.createdAt)}\n'
                                  'P:${e.protein.toStringAsFixed(1)} F:${e.fat.toStringAsFixed(1)} C:${e.carb.toStringAsFixed(1)}',
                                ),
                                trailing:
                                    Text('${e.kcal.toStringAsFixed(0)} kcal'),
                                onLongPress: () async {
                                  final ok = await showDialog<bool>(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text('ログ削除'),
                                      content: const Text('このログを削除しますか？'),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text('キャンセル'),
                                        ),
                                        FilledButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          child: const Text('削除'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (ok == true) {
                                    await _removeEntry(e.id);
                                  }
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class AddMealDialog extends StatefulWidget {
  const AddMealDialog({super.key});

  @override
  State<AddMealDialog> createState() => _AddMealDialogState();
}

class _AddMealDialogState extends State<AddMealDialog> {
  final _formKey = GlobalKey<FormState>();

  MealType _mealType = MealType.breakfast;

  final _foodCtrl = TextEditingController();
  final _gramsCtrl = TextEditingController(text: '100');

  bool _manual = false;
  final _kcalCtrl = TextEditingController();
  final _pCtrl = TextEditingController(text: '0');
  final _fCtrl = TextEditingController(text: '0');
  final _cCtrl = TextEditingController(text: '0');

  FoodMaster? _selectedFood;

  double get _grams => double.tryParse(_gramsCtrl.text) ?? 0.0;

  double _calc(double per100) => per100 * _grams / 100.0;

  List<FoodMaster> get _suggestions {
    final q = _foodCtrl.text.trim();
    if (q.isEmpty) return foodCatalog.take(8).toList();
    return foodCatalog.where((f) => f.name.contains(q)).take(8).toList();
  }

  @override
  void dispose() {
    _foodCtrl.dispose();
    _gramsCtrl.dispose();
    _kcalCtrl.dispose();
    _pCtrl.dispose();
    _fCtrl.dispose();
    _cCtrl.dispose();
    super.dispose();
  }

  void _onFoodChanged(String value) {
    final hit = foodCatalog.where((f) => f.name == value).toList();
    setState(() {
      _selectedFood = hit.isNotEmpty ? hit.first : null;
    });
  }

  Future<void> _scanBarcode() async {
  final code = await Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (_) => const BarcodeScanPage(),
      fullscreenDialog: true,
    ),
  );

  if (!mounted || code == null || code.isEmpty) return;

  // 1) まず OpenFoodFacts を照会
  final off = await OpenFoodFactsApi.fetchByBarcode(code);
  if (!mounted) return;

  if (off != null) {
    setState(() {
      _foodCtrl.text = off.food.name;
      _manual = !off.hasNutrition;
      _selectedFood = off.hasNutrition ? off.food : null;

      // 量が未入力/100gのままなら、serving_size を優先して反映
      final canAutofillGram =
          _gramsCtrl.text.trim().isEmpty || _gramsCtrl.text.trim() == '100';
      if (canAutofillGram && off.servingSizeG != null) {
        final g = off.servingSizeG!;
        _gramsCtrl.text =
            (g % 1 == 0) ? g.toStringAsFixed(0) : g.toStringAsFixed(1);
      }
    });

    final grade =
        off.nutriGrade == null ? '' : ' / Nutri-Score ${off.nutriGrade!.toUpperCase()}';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          off.hasNutrition
              ? 'OpenFoodFactsから取得: ${off.food.name}$grade'
              : '商品名は取得できたけど栄養値が不足。手入力モードで補完してね',
        ),
      ),
    );
    return;
  }

  // 2) OFFで取れない場合は既存ローカルDBにフォールバック
  final matched = barcodeIndex[code];
  if (matched != null) {
    setState(() {
      _foodCtrl.text = matched.name;
      _selectedFood = matched;
      _manual = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('ローカルDB: ${matched.name}')),
    );
  } else {
    setState(() {
      _selectedFood = null;
      _manual = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('バーコード $code は未登録です。手入力で追加してね')),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    final autoKcal =
        _selectedFood == null ? 0.0 : _calc(_selectedFood!.kcalPer100g);
    final autoP =
        _selectedFood == null ? 0.0 : _calc(_selectedFood!.proteinPer100g);
    final autoF =
        _selectedFood == null ? 0.0 : _calc(_selectedFood!.fatPer100g);
    final autoC =
        _selectedFood == null ? 0.0 : _calc(_selectedFood!.carbPer100g);

    return AlertDialog(
      title: const Text('食事を追加'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                DropdownButtonFormField<MealType>(
                  value: _mealType,
                  decoration: const InputDecoration(labelText: '食事区分'),
                  items: MealType.values
                      .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(e.label),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _mealType = v);
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _foodCtrl,
                  decoration: const InputDecoration(
                    labelText: '食品名（候補 or バーコード推奨）',
                    hintText: '例: 鶏むね肉（皮なし）',
                  ),
                  onChanged: _onFoodChanged,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return '食品名を入力してね';
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _suggestions
                        .map(
                          (f) => ActionChip(
                            label: Text(f.name),
                            onPressed: () {
                              setState(() {
                                _foodCtrl.text = f.name;
                                _selectedFood = f;
                              });
                            },
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _gramsCtrl,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: '量(g)'),
                        onChanged: (_) => setState(() {}),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return '量を入力してね';
                          final n = double.tryParse(v);
                          if (n == null || n <= 0) return '0より大きい数値にしてね';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: _scanBarcode,
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text('バーコード'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('手入力モード'),
                  subtitle: const Text('ONでkcal/PFCを手入力'),
                  value: _manual,
                  onChanged: (v) => setState(() => _manual = v),
                ),
                const SizedBox(height: 8),
                if (_manual) ...[
                  _numField(_kcalCtrl, 'kcal'),
                  const SizedBox(height: 8),
                  _numField(_pCtrl, 'たんぱく質(g)'),
                  const SizedBox(height: 8),
                  _numField(_fCtrl, '脂質(g)'),
                  const SizedBox(height: 8),
                  _numField(_cCtrl, '炭水化物(g)'),
                ] else ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFDDE3EA)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: _selectedFood == null
                        ? const Text('候補を1つ選ぶと自動計算されます')
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '自動計算: ${_selectedFood!.name} / ${_grams.toStringAsFixed(0)}g',
                              ),
                              const SizedBox(height: 6),
                              Text('kcal: ${autoKcal.toStringAsFixed(1)}'),
                              Text('P: ${autoP.toStringAsFixed(1)}g'),
                              Text('F: ${autoF.toStringAsFixed(1)}g'),
                              Text('C: ${autoC.toStringAsFixed(1)}g'),
                            ],
                          ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('キャンセル'),
        ),
        FilledButton(
          onPressed: () => _submit(autoKcal, autoP, autoF, autoC),
          child: const Text('追加'),
        ),
      ],
    );
  }

  Widget _numField(TextEditingController ctrl, String label) {
    return TextFormField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return '入力してね';
        final n = double.tryParse(v);
        if (n == null || n < 0) return '0以上の数値にしてね';
        return null;
      },
    );
  }

  void _submit(double autoKcal, double autoP, double autoF, double autoC) {
    if (!_formKey.currentState!.validate()) return;

    if (!_manual && _selectedFood == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('自動計算するなら候補を1つ選んでね')),
      );
      return;
    }

    final kcal = _manual ? (double.tryParse(_kcalCtrl.text) ?? 0.0) : autoKcal;
    final p = _manual ? (double.tryParse(_pCtrl.text) ?? 0.0) : autoP;
    final f = _manual ? (double.tryParse(_fCtrl.text) ?? 0.0) : autoF;
    final c = _manual ? (double.tryParse(_cCtrl.text) ?? 0.0) : autoC;

    final entry = MealEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      foodName: _foodCtrl.text.trim(),
      mealType: _mealType,
      grams: double.parse(_gramsCtrl.text),
      kcal: kcal,
      protein: p,
      fat: f,
      carb: c,
      createdAt: DateTime.now(),
    );

    Navigator.pop(context, entry);
  }
}

class BarcodeScanPage extends StatefulWidget {
  const BarcodeScanPage({super.key});

  @override
  State<BarcodeScanPage> createState() => _BarcodeScanPageState();
}

class _BarcodeScanPageState extends State<BarcodeScanPage> {
  final MobileScannerController _controller = MobileScannerController();
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;

    final codes = capture.barcodes;
    if (codes.isEmpty) return;

    final raw = codes.first.rawValue;
    if (raw == null || raw.isEmpty) return;

    _handled = true;
    Navigator.pop(context, raw);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('バーコード読み取り'),
        actions: [
          IconButton(
            tooltip: 'ライト',
            onPressed: () => _controller.toggleTorch(),
            icon: const Icon(Icons.flash_on),
          ),
          IconButton(
            tooltip: 'カメラ切替',
            onPressed: () => _controller.switchCamera(),
            icon: const Icon(Icons.cameraswitch),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'バーコードを枠内に合わせてください',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _fmt(DateTime dt) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${dt.year}/${two(dt.month)}/${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
}
