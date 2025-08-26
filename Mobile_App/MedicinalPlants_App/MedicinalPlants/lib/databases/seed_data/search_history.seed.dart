import 'package:sqflite/sqflite.dart';

import '../app_database.dart';
import '../services/search_history.service.dart';

class SearchHistorySeedData {
  static Future<void> _seed() async {
    final db = await AppDatabase.instance;

    final keywords = [
      "Bồng bồng",
      "Cà gai leo",
      "Càng cua",
      "Cây ổi",
      "Dâm bụt",
      "Hoa ngũ sắc",
      "Lá lốt",
      "Lá tía tô",
      "Me rừng",
      "Rau chai",
      "Rau diếp cá",
      "Rau má",
      "Sài đất",
      "Sống đời",
      "Thuốc dòi",
    ];

    for (final keyword in keywords) {
      await db.insert(
        SearchHistoryService.tableName,
        {'keyword': keyword, 'createdDate': DateTime.now().toIso8601String()},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  static Future<void> seedIfEmpty() async {
    final db = await AppDatabase.instance;
    final count = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM ${SearchHistoryService.tableName}',
      ),
    );

    if (count == 0) {
      await _seed();
    }
  }
}
