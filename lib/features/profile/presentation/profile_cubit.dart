import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/profile_repository.dart';
import '../domain/profile.dart';
import '../domain/weight_entry.dart';

class ProfileCubit extends Cubit<UserProfile> {
  ProfileCubit(this._repository) : super(const UserProfile()) {
    ready = _load();
  }
  final ProfileRepository _repository;
  late final Future<void> ready;
  Future<void> _load() async {
    final profile = await _repository.load();
    if (!isClosed) emit(profile);
  }

  Future<void> resetInMemory() async {
    await ready;
    if (!isClosed) emit(const UserProfile());
  }

  Future<void> save(UserProfile profile) async {
    await ready;
    await _repository.save(profile);
    if (!isClosed) emit(profile);
  }

  Future<void> logWeight(DateTime date, double kg) async {
    if (!kg.isFinite || kg < 25 || kg > 350 || date.isAfter(DateTime.now())) {
      throw ArgumentError('Invalid weight');
    }
    await ready;
    final entries =
        state.weightEntries
            .where(
              (entry) =>
                  entry.time.year != date.year ||
                  entry.time.month != date.month ||
                  entry.time.day != date.day,
            )
            .toList()
          ..add(WeightEntry(date, kg))
          ..sort((a, b) => a.time.compareTo(b.time));
    await save(
      state.copyWith(weightEntries: entries, weightKg: entries.last.kg),
    );
  }
}
