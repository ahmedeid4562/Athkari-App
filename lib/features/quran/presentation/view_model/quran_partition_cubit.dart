import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/api/quran_partition_local_data.dart';
import '../../data/model/quran_partition_model.dart';

class QuranPartitionState {
  final bool isLoading;
  final List<QuranPartitionModel> juzs;
  final List<QuranPartitionModel> hizbs;
  final List<QuranPartitionModel> pages;
  final String? error;

  const QuranPartitionState({
    this.isLoading = false,
    this.juzs = const [],
    this.hizbs = const [],
    this.pages = const [],
    this.error,
  });
}

class QuranPartitionCubit extends Cubit<QuranPartitionState> {
  final QuranPartitionLocalData _localData;

  bool _isLoading = false;

  QuranPartitionCubit(this._localData)
      : super(const QuranPartitionState());

  Future<void> loadPartitions() async {
    if (_isLoading || isClosed) return;

    _isLoading = true;

    emit(
      const QuranPartitionState(
        isLoading: true,
      ),
    );

    try {
      final results = await Future.wait([
        _localData.loadJuzs(),
        _localData.loadQuarters(),
        _localData.loadPages(),
      ]);

      if (isClosed) return;

      final juzs = results[0]
        ..sort((a, b) => a.index.compareTo(b.index));

      final quarters = results[1]
        ..sort((a, b) => a.index.compareTo(b.index));

      final pages = results[2]
        ..sort((a, b) => a.index.compareTo(b.index));

      final hizbs = quarters
          .where((quarter) => (quarter.index - 1) % 4 == 0)
          .toList();

      emit(
        QuranPartitionState(
          juzs: juzs,
          hizbs: hizbs,
          pages: pages,
        ),
      );
    } catch (error) {
      if (isClosed) return;

      emit(
        QuranPartitionState(
          error: error.toString(),
        ),
      );
    } finally {
      _isLoading = false;
    }
  }
}