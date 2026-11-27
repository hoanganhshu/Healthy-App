import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageCubit extends Cubit<String> {
  LanguageCubit() : super('en') {
    ready = _load();
  }
  static const _key = 'language_code_v1';
  late final Future<void> ready;

  Future<void> _load() async {
    final value = (await SharedPreferences.getInstance()).getString(_key);
    if (value != null && RegExp(r'^[a-z]{2,3}$').hasMatch(value) && !isClosed) {
      emit(value);
    }
  }

  Future<void> select(String code) async {
    if (!RegExp(r'^[a-z]{2,3}$').hasMatch(code)) return;
    await ready;
    await (await SharedPreferences.getInstance()).setString(_key, code);
    if (!isClosed) emit(code);
  }

  Future<void> resetInMemory() async {
    await ready;
    if (!isClosed) emit('en');
  }
}
