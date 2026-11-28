import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:basketvibe/features/games/domain/entities/football_game.dart';
import 'package:basketvibe/features/games/domain/repositories/football_repository.dart';

class FootballState {
  const FootballState({
    required this.date,
    this.games = const [],
    this.loading = false,
    this.error = false,
    this.saving = false,
    this.clockRevision = 0,
  });
  final DateTime date;
  final List<FootballGame> games;
  final bool loading;
  final bool error;
  final bool saving;
  final int clockRevision;

  FootballGame? gameById(String id) =>
      games.where((game) => game.id == id).firstOrNull;
}

class FootballCubit extends Cubit<FootballState> {
  FootballCubit(this._repository)
    : super(FootballState(date: FootballSchedule.defaultDay())) {
    selectDate(state.date);
  }
  final FootballRepository _repository;
  StreamSubscription<List<FootballGame>>? _subscription;
  Timer? _timer;
  int _generation = 0;
  DateTime _lastClockCheck = DateTime.now();

  void _publish({bool? saving, bool clockChanged = false}) => emit(
    FootballState(
      date: state.date,
      games: state.games,
      loading: state.loading,
      error: state.error,
      saving: saving ?? state.saving,
      clockRevision: state.clockRevision + (clockChanged ? 1 : 0),
    ),
  );

  void selectDate(DateTime date) {
    final generation = ++_generation;
    _subscription?.cancel();
    final previews = FootballSchedule.forDay(date, fromCache: true);
    emit(
      FootballState(
        date: date,
        games: previews,
        loading: true,
        saving: state.saving,
      ),
    );
    refreshClock();
    _subscription = _repository
        .watchDay(date)
        .listen(
          (games) {
            if (!isClosed &&
                generation == _generation &&
                (state.loading ||
                    state.error ||
                    !listEquals(state.games, games))) {
              emit(
                FootballState(
                  date: date,
                  games: games,
                  saving: state.saving,
                  clockRevision: state.clockRevision,
                ),
              );
            }
          },
          onError: (Object error) {
            if (!isClosed && generation == _generation) {
              emit(
                FootballState(
                  date: date,
                  games: previews,
                  error: true,
                  saving: state.saving,
                  clockRevision: state.clockRevision,
                ),
              );
            }
          },
        );
  }

  void refreshClock() {
    if (isClosed) return;
    _timer?.cancel();
    final now = DateTime.now();
    final today = FootballSchedule.today(now);
    if (today != FootballSchedule.today(_lastClockCheck) ||
        state.games.any(
          (game) => game.isPast(now) != game.isPast(_lastClockCheck),
        )) {
      _publish(clockChanged: true);
    }
    _lastClockCheck = now;
    var deadline = today.add(
      const Duration(days: 1) - FootballSchedule.utcOffset,
    );
    for (final game in state.games) {
      if (game.startTime.isAfter(now) && game.startTime.isBefore(deadline)) {
        deadline = game.startTime;
      }
    }
    _timer = Timer(deadline.difference(now), refreshClock);
  }

  Future<BookingFailure?> save(FootballGame game, Booking booking) =>
      _act(() => _repository.save(game, booking));
  Future<BookingFailure?> cancel(FootballGame game, String uid) =>
      _act(() => _repository.cancel(game, uid));

  Future<BookingFailure?> _act(Future<void> Function() action) async {
    if (state.saving) return BookingFailure.unavailable;
    _publish(saving: true);
    try {
      await action();
      return null;
    } on BookingException catch (e) {
      return e.reason;
    } catch (_) {
      return BookingFailure.unavailable;
    } finally {
      if (!isClosed) _publish(saving: false);
    }
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await _subscription?.cancel();
    return super.close();
  }
}
