import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:temp_noti/src/configs/url.dart';
import 'package:temp_noti/src/models/hospitals.dart';
import 'package:temp_noti/src/services/api.dart';
import 'package:temp_noti/src/configs/route.dart' as custom_route;

part 'users_event.dart';
part 'users_state.dart';

/// BLoC for managing user-related state and operations
class UsersBloc extends Bloc<UsersEvent, UsersState> {
  final Api _api;

  UsersBloc({Api? api})
      : _api = api ?? Api(),
        super(const UsersState()) {
    on<SetUser>(_onSetUser);
    on<RemoveUser>(_onRemoveUser);
    on<SetError>(_onSetError);
    on<SetHospital>(_onSetHospital);
  }

  Future<void> _onSetUser(SetUser event, Emitter<UsersState> emit) async {
    try {
      final user = await _api.getUser();
      if (user == null) {
        throw Exception('User data is null');
      }

      emit(state.copyWith(
        display: user.display,
        pic: user.pic,
        role: user.role,
        id: user.id,
        username: user.username,
        ward: user.wardId,
        hospitalId: user.ward?.hosId ?? '',
        type: user.ward?.type ?? '',
        error: false,
      ));
    } on Exception catch (e) {
      if (kDebugMode) print('SetUser error: $e');
      emit(state.copyWith(error: true));
      custom_route.Route.navigatorKey.currentState?.pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }

  void _onRemoveUser(RemoveUser event, Emitter<UsersState> emit) {
    emit(state.copyWith(
      display: '',
      pic: AppUrl.defaultPic,
      role: 'GUEST',
      id: '',
      username: '',
      ward: '',
      hospitalId: '',
      type: '',
      error: false,
      hospital: [],
    ));
  }

  void _onSetError(SetError event, Emitter<UsersState> emit) {
    emit(state.copyWith(error: event.error));
  }

  Future<void> _onSetHospital(SetHospital event, Emitter<UsersState> emit) async {
    try {
      final hospital = await _api.getHospital();
      emit(state.copyWith(hospital: hospital));
    } on Exception catch (e) {
      if (kDebugMode) print('SetHospital error: $e');
    }
  }
}
