import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/daily_progress_service.dart';
import '../../data/api/azkar_local_data.dart';
import '../../data/model/azkar_model.dart';

class AzkarDetailsState {
  final bool isLoading;
  final List<AzkarModel> azkar;
  final int currentIndex;
  final int remaining;
  final int completedToday;
  final Set<int> completedIds;
  final String? error;

  const AzkarDetailsState({
    this.isLoading = false,
    this.azkar = const [],
    this.currentIndex = 0,
    this.remaining = 0,
    this.completedToday = 0,
    this.completedIds = const {},
    this.error,
  });

  bool get isCompleted =>
      azkar.isNotEmpty && currentIndex >= azkar.length;

  AzkarModel? get currentAzkar {
    if (isCompleted || azkar.isEmpty) return null;
    return azkar[currentIndex];
  }

  int get completedCount {
    return azkar
        .where((zekr) => completedIds.contains(zekr.id))
        .length;
  }

  double get progress {
    if (azkar.isEmpty) return 0.0;

    return (completedCount / azkar.length)
        .clamp(0.0, 1.0)
        .toDouble();
  }
}

class AzkarDetailsCubit extends Cubit<AzkarDetailsState> {
  final AzkarLocalData _localData;
  final DailyProgressService _progressService = DailyProgressService();

  String? _categoryId;
  bool _isUpdating = false;
  int _loadRequestId = 0;

  AzkarDetailsCubit(this._localData)
      : super(const AzkarDetailsState());

  Future<void> loadAzkar(String categoryId) async {
    _categoryId = categoryId;

    final requestId = ++_loadRequestId;

    emit(const AzkarDetailsState(isLoading: true));

    try {
      final azkar = await _localData.getAzkar(categoryId);

      final results = await Future.wait([
        _progressService.getCompletedCount(),
        _progressService.getCompletedIds(categoryId),
      ]);

      final completedToday = results[0] as int;
      final completedIds = results[1] as Set<int>;

      if (isClosed ||
          requestId != _loadRequestId ||
          _categoryId != categoryId) {
        return;
      }

      final firstIncompleteIndex = azkar.indexWhere(
        (zekr) => !completedIds.contains(zekr.id),
      );

      final currentIndex = firstIncompleteIndex == -1
          ? azkar.length
          : firstIncompleteIndex;

      emit(
        AzkarDetailsState(
          azkar: azkar,
          currentIndex: currentIndex,
          remaining: currentIndex < azkar.length
              ? azkar[currentIndex].repeat
              : 0,
          completedToday: completedToday,
          completedIds: completedIds,
        ),
      );
    } catch (_) {
      if (isClosed || requestId != _loadRequestId) return;

      emit(
        const AzkarDetailsState(
          error: 'تعذر تحميل الأذكار. يرجى المحاولة مرة أخرى.',
        ),
      );
    }
  }

  // اختيار أي ذكر مباشرة دون تسجيل الأذكار التي تم تخطيها.
  void selectAzkar(int index) {
    if (isClosed ||
        _isUpdating ||
        state.isLoading ||
        index < 0 ||
        index >= state.azkar.length) {
      return;
    }

    emit(
      AzkarDetailsState(
        azkar: state.azkar,
        currentIndex: index,
        remaining: state.azkar[index].repeat,
        completedToday: state.completedToday,
        completedIds: state.completedIds,
      ),
    );
  }

  // إعادة قراءة القسم من البداية.
  Future<void> restartAzkar() async {
    final categoryId = _categoryId;

    if (isClosed || _isUpdating || categoryId == null) {
      return;
    }

    _isUpdating = true;

    // إلغاء أي عملية تحميل قديمة.
    ++_loadRequestId;

    emit(const AzkarDetailsState(isLoading: true));

    try {
      // مسح إنجازات القسم الحالي فقط.
      await _progressService.resetCategoryProgress(categoryId);

      if (isClosed || _categoryId != categoryId) return;

      // إعادة تحميل الأذكار بعد مسح الإنجازات.
      await loadAzkar(categoryId);
    } catch (_) {
      if (!isClosed && _categoryId == categoryId) {
        emit(
          const AzkarDetailsState(
            error: 'تعذر إعادة قراءة الأذكار. يرجى المحاولة مرة أخرى.',
          ),
        );
      }
    } finally {
      _isUpdating = false;
    }
  }

  Future<void> decrement() async {
    if (isClosed ||
        _isUpdating ||
        state.isLoading ||
        state.isCompleted ||
        state.remaining <= 0) {
      return;
    }

    // تقليل العداد فقط.
    if (state.remaining > 1) {
      emit(
        AzkarDetailsState(
          azkar: state.azkar,
          currentIndex: state.currentIndex,
          remaining: state.remaining - 1,
          completedToday: state.completedToday,
          completedIds: state.completedIds,
        ),
      );

      return;
    }

    final currentAzkar = state.currentAzkar;
    final categoryId = _categoryId;

    if (currentAzkar == null || categoryId == null) return;

    final currentIndex = state.currentIndex;

    _isUpdating = true;

    try {
      await _progressService.markCompleted(
        categoryId: categoryId,
        zekrId: currentAzkar.id,
      );

      if (isClosed || _categoryId != categoryId) return;

      final results = await Future.wait([
        _progressService.getCompletedCount(),
        _progressService.getCompletedIds(categoryId),
      ]);

      final completedToday = results[0] as int;
      final completedIds = results[1] as Set<int>;

      if (isClosed || _categoryId != categoryId) return;

      int nextIndex = -1;

      // البحث عن الذكر التالي غير المكتمل.
      for (int i = currentIndex + 1; i < state.azkar.length; i++) {
        if (!completedIds.contains(state.azkar[i].id)) {
          nextIndex = i;
          break;
        }
      }

      // البحث من البداية إذا لم نجد ذكرًا بعد الحالي.
      if (nextIndex == -1) {
        for (int i = 0; i < state.azkar.length; i++) {
          if (!completedIds.contains(state.azkar[i].id)) {
            nextIndex = i;
            break;
          }
        }
      }

      // جميع الأذكار اكتملت.
      if (nextIndex == -1) {
        nextIndex = state.azkar.length;
      }

      emit(
        AzkarDetailsState(
          azkar: state.azkar,
          currentIndex: nextIndex,
          remaining: nextIndex < state.azkar.length
              ? state.azkar[nextIndex].repeat
              : 0,
          completedToday: completedToday,
          completedIds: completedIds,
        ),
      );
    } catch (_) {
      if (!isClosed && _categoryId == categoryId) {
        emit(
          AzkarDetailsState(
            azkar: state.azkar,
            currentIndex: currentIndex,
            remaining: 1,
            completedToday: state.completedToday,
            completedIds: state.completedIds,
          ),
        );
      }

      rethrow;
    } finally {
      _isUpdating = false;
    }
  }

  // تخطي الذكر دون تسجيله كمكتمل.
  void nextAzkar() {
    if (isClosed ||
        _isUpdating ||
        state.isLoading ||
        state.isCompleted ||
        state.currentIndex + 1 >= state.azkar.length) {
      return;
    }

    selectAzkar(state.currentIndex + 1);
  }

  // إعادة عداد الذكر الحالي إلى قيمته الأصلية.
  void resetCounter() {
    if (isClosed || state.isLoading || state.currentAzkar == null) {
      return;
    }

    emit(
      AzkarDetailsState(
        azkar: state.azkar,
        currentIndex: state.currentIndex,
        remaining: state.currentAzkar!.repeat,
        completedToday: state.completedToday,
        completedIds: state.completedIds,
      ),
    );
  }
}