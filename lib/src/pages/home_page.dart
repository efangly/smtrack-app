import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:temp_noti/src/bloc/device/devices_bloc.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:temp_noti/src/bloc/user/users_bloc.dart';
import 'package:temp_noti/src/constants/color.dart';
import 'package:temp_noti/src/constants/style.dart';
import 'package:temp_noti/src/widgets/home/filter.dart';
import 'package:temp_noti/src/widgets/home/machine_legacy.dart';
import 'package:temp_noti/src/widgets/home/menu.dart';
import 'package:temp_noti/src/widgets/utils/appbar.dart';
import 'package:temp_noti/src/widgets/home/machine_list.dart';
import 'package:temp_noti/src/widgets/home/title.dart';
import 'package:temp_noti/src/configs/route.dart' as custom_route;
import 'package:temp_noti/src/widgets/utils/preference.dart';
import 'package:temp_noti/src/widgets/utils/responsive.dart';
import 'package:temp_noti/src/widgets/utils/snackbar.dart';

/// Home page displaying device list and navigation options
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _configStorage = ConfigStorage();
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  /// Initialize data by clearing previous devices and fetching user
  void _initializeData() {
    context.read<DevicesBloc>().add(ClearDevices());
    context.read<UsersBloc>().add(SetUser());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UsersBloc, UsersState>(
      listener: _handleUserStateChanges,
      builder: (context, snapshot) {
        if (snapshot.error) {
          return _buildLoadingScreen();
        }

        if (snapshot.username.isEmpty) {
          return _buildLoadingScreen();
        }

        return _buildMainContent(snapshot);
      },
    );
  }

  /// Handle user state changes and side effects
  void _handleUserStateChanges(BuildContext context, UsersState state) {
    if (state.error) {
      _handleUserError();
      return;
    }

    if (state.username.isNotEmpty && !_isInitialized) {
      _isInitialized = true;
      _loadDevicesForRole(state);
    }
  }

  /// Handle user error - show message and redirect to login
  void _handleUserError() {
    ShowSnackbar.snackbar(
      ContentType.failure,
      "เกิดข้อผิดพลาดในการเชื่อมต่อ",
      "กรุณาล๊อคอินใหม่อีกครั้ง",
    );
    _configStorage.clearTokens();
    custom_route.Route.navigatorKey.currentState?.pushNamedAndRemoveUntil('/login', (route) => false);
  }

  /// Load devices based on user role
  void _loadDevicesForRole(UsersState user) {
    final devicesBloc = context.read<DevicesBloc>();

    if (_isLegacyUser(user.role)) {
      devicesBloc.add(GetLegacyDevices(user.ward));
    } else if (_isRestrictedUser(user.role)) {
      devicesBloc.add(GetDevices(user.ward));
    }

    devicesBloc.add(SetHospitalData(user.hospitalId, user.ward, user.type));
  }

  /// Check if user is a legacy user
  bool _isLegacyUser(String role) => role == 'LEGACY_USER';

  /// Check if user has restricted access (USER, GUEST, LEGACY_USER)
  bool _isRestrictedUser(String role) {
    return ['USER', 'GUEST', 'LEGACY_USER'].contains(role);
  }

  /// Calculate app bar height based on user role
  Size _getAppBarSize(String role) {
    if (_isRestrictedUser(role)) {
      return const Size.fromHeight(70);
    }
    return Size.fromHeight(Responsive.isTablet ? 125 : 160);
  }

  /// Check if filter should be shown based on role
  bool _shouldShowFilter(String role) {
    return !['USER', 'LEGACY_USER', 'GUEST'].contains(role);
  }

  /// Determine if legacy view should be shown
  bool _shouldShowLegacyView(String wardType, String userType) {
    if (wardType.isEmpty) {
      return userType == 'LEGACY';
    }
    return wardType == 'LEGACY';
  }

  /// Build loading screen with spinner
  Widget _buildLoadingScreen() {
    return Scaffold(
      body: Container(
        decoration: ConstColor.bgColor,
        child: const Center(child: TextInputStyle.loading),
      ),
    );
  }

  /// Build main content with app bar and device list
  Widget _buildMainContent(UsersState user) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: _getAppBarSize(user.role),
        child: CustomAppbar(
          titleInfo: _buildAppBarContent(user),
        ),
      ),
      body: BlocBuilder<DevicesBloc, DevicesState>(
        builder: (context, state) {
          return Container(
            decoration: ConstColor.bgColor,
            child: _shouldShowLegacyView(state.wardType, user.type) ? const MachineLegacy() : const MachineList(),
          );
        },
      ),
    );
  }

  /// Build app bar content with title, menu, and optional filter
  Widget _buildAppBarContent(UsersState user) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TitleName(isTablet: Responsive.isTablet),
            MenuList(isTablet: Responsive.isTablet),
          ],
        ),
        const SizedBox(height: 8),
        if (_shouldShowFilter(user.role)) FilterBox(isTablet: Responsive.isTablet) else const SizedBox.shrink(),
      ],
    );
  }
}
