import 'dart:convert';
import 'dart:developer' as developer;

import 'package:idle_laboratory/core/constants/storage_keys.dart';
import 'package:idle_laboratory/core/exceptions/game_exceptions.dart';
import 'package:idle_laboratory/features/home/data/data_sources/local_storage_data_source.dart';
import 'package:idle_laboratory/features/home/data/repositories/cell_repository.dart';
import 'package:idle_laboratory/features/home/domain/models/cell_model/cell_model.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: CellRepository)
class CellRepositoryImpl implements CellRepository {
  const CellRepositoryImpl(this._dataSource);
  final LocalStorageDataSource _dataSource;

  @override
  Future<List<CellModel>?> getSavedCells() => guardAsync(() async {
        final json = _dataSource.getString(StorageKeys.cellsData);
        if (json == null) return null;
        final list = jsonDecode(json) as List;
        final cells = <CellModel>[];
        for (final item in list) {
          try {
            cells.add(CellModel.fromJson(item as Map<String, dynamic>));
          } catch (error, stackTrace) {
            developer.log(
              'Skipping corrupt cell entry',
              name: 'idle_laboratory',
              error: error,
              stackTrace: stackTrace,
            );
          }
        }
        return cells.isEmpty ? null : cells;
      });

  @override
  Future<void> saveCells(List<CellModel> cells) => guardAsync(() async {
        final json = jsonEncode(cells.map((cell) => cell.toJson()).toList());
        await _dataSource.setString(StorageKeys.cellsData, json);
      });

  @override
  Future<void> clearAll() => guardAsync(() => _dataSource.remove(StorageKeys.cellsData));
}
