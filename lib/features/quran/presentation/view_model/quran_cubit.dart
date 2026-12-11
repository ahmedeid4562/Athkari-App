import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/api/quran_local_data.dart';
import '../../data/model/quran_surah_model.dart';

class QuranState {
  final bool isLoading;
  final List<QuranSurahModel> surahs;
  final String? error;

  const QuranState({
    this.isLoading = false,
    this.surahs = const [],
    this.error,
  });
}

class QuranCubit extends Cubit<QuranState> {
  final QuranLocalData _quranLocalData;

  bool _isLoading = false;

  QuranCubit(this._quranLocalData) : super(const QuranState());

  Future<void> loadSurahs() async {
    if (isClosed || _isLoading) return;

    _isLoading = true;

    emit(
      const QuranState(
        isLoading: true,
      ),
    );

    try {
      final surahs = await _quranLocalData.loadSurahs();

      if (isClosed) return;

      emit(
        QuranState(
          surahs: surahs,
        ),
      );
    } catch (error) {
      if (isClosed) return;

      emit(
        QuranState(
          error: error.toString(),
        ),
      );
    } finally {
      _isLoading = false;
    }
  }
}