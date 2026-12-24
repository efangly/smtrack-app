import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:temp_noti/src/models/devices.dart';
import 'package:temp_noti/src/models/legacy_device.dart';
import 'package:temp_noti/src/models/log.dart';
import 'package:temp_noti/src/services/services.dart';

part 'devices_event.dart';
part 'devices_state.dart';

/// BLoC for managing device-related state and operations
class DevicesBloc extends Bloc<DevicesEvent, DevicesState> {
  final Api _api;

  DevicesBloc({Api? api})
      : _api = api ?? Api(),
        super(const DevicesState()) {
    on<GetDevices>(_onGetDevices);
    on<GetLegacyDevices>(_onGetLegacyDevices);
    on<GetDeviceById>(_onGetDeviceById);
    on<SetHospitalData>(_onSetHospitalData);
    on<ClearDevices>(_onClearDevices);
    on<ClearDevice>(_onClearDevice);
    on<DeviceError>(_onDeviceError);
  }

  void _onDeviceError(DeviceError event, Emitter<DevicesState> emit) {
    emit(state.copyWith(isError: event.error));
  }

  void _onSetHospitalData(SetHospitalData event, Emitter<DevicesState> emit) {
    emit(state.copyWith(
      hospitalId: event.hospitalId,
      wardId: event.wardId,
      wardType: event.wardType,
    ));
  }

  Future<void> _onGetDevices(GetDevices event, Emitter<DevicesState> emit) async {
    try {
      final response = await _api.getDevice(event.ward);
      emit(state.copyWith(devices: response, isError: false));
    } on Exception catch (e) {
      emit(state.copyWith(isError: true));
      if (kDebugMode) print('GetDevices error: $e');
    }
  }

  Future<void> _onGetDeviceById(GetDeviceById event, Emitter<DevicesState> emit) async {
    try {
      final response = await _api.getDeviceById(event.id);
      emit(state.copyWith(device: response, isError: false));
    } on Exception catch (e) {
      emit(state.copyWith(isError: true));
      if (kDebugMode) print('GetDeviceById error: $e');
    }
  }

  Future<void> _onGetLegacyDevices(GetLegacyDevices event, Emitter<DevicesState> emit) async {
    try {
      final response = await _api.getLegacyDevice(event.ward);
      emit(state.copyWith(legacyDevice: response, isError: false));
    } on Exception catch (e) {
      emit(state.copyWith(isError: true));
      if (kDebugMode) print('GetLegacyDevices error: $e');
    }
  }

  void _onClearDevices(ClearDevices event, Emitter<DevicesState> emit) {
    // Full reset, so the next user never inherits the previous user's ward
    emit(const DevicesState());
  }

  void _onClearDevice(ClearDevice event, Emitter<DevicesState> emit) {
    emit(state.copyWith(device: DeviceId.empty()));
  }
}
