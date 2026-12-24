import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';
import 'package:temp_noti/src/constants/color.dart';
import 'package:temp_noti/src/constants/style.dart';
import 'package:temp_noti/src/services/services.dart';
import 'package:temp_noti/src/widgets/setting/probe_adj.dart';
import 'package:temp_noti/src/widgets/utils/appbar.dart';
import 'package:temp_noti/src/widgets/utils/responsive.dart';
import 'package:temp_noti/src/widgets/utils/snackbar.dart';

class ConfigPage extends StatefulWidget {
  const ConfigPage({super.key});

  @override
  State<ConfigPage> createState() => _ConfigPageState();
}

class _ConfigPageState extends State<ConfigPage> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final TextStyle tabTextStyle;
  final List<Widget> tab = [];
  final List<Widget> tabView = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Responsive.isTablet) {
        tabTextStyle = const TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
      } else {
        tabTextStyle = const TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final arguments = (ModalRoute.of(context)?.settings.arguments ?? <String, dynamic>{}) as Map;
    final api = Api();
    return Scaffold(
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(Responsive.isTablet ? 80 : 70),
          child: CustomAppbar(
            titleInfo: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.arrow_back, size: Responsive.isTablet ? 40 : 30, color: Colors.white60),
                ),
                Text(
                  "ตั้งค่าโพรบ",
                  style: TextStyle(fontSize: Responsive.isTablet ? 25 : 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  width: Responsive.isTablet ? 40 : 30,
                ),
              ],
            ),
          ),
        ),
        body: Container(
          decoration: ConstColor.bgColor,
          child: FutureBuilder(
            future: api.getDeviceById(arguments['serial']),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                // Snackbar and pop are not allowed while building
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  // isCurrent stops a rebuild from popping a second page
                  if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) return;
                  ShowSnackbar.snackbar(ContentType.failure, "ผิดพลาด", "ไม่สามารถโหลดข้อมูลได้");
                  Navigator.pop(context);
                });
                return const SizedBox.shrink();
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: TextInputStyle.loading);
              }
              if (snapshot.hasData) {
                _tabController = TabController(length: snapshot.data!.probe!.length, vsync: this);
                for (int i = 0; i < snapshot.data!.probe!.length; i++) {
                  tab.add(Tab(text: 'โพรบ ${snapshot.data!.probe![i].channel}'));
                  tabView.add(ProbeAdj(probe: snapshot.data!.probe![i], isTablet: Responsive.isTablet));
                }
                return Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      labelColor: Colors.white70,
                      unselectedLabelColor: Colors.white54,
                      dividerColor: Colors.white70,
                      indicatorColor: Colors.white60,
                      indicatorSize: TabBarIndicatorSize.label,
                      indicatorWeight: 3,
                      labelStyle: tabTextStyle,
                      tabs: tab,
                    ),
                    Expanded(child: TabBarView(controller: _tabController, children: tabView)),
                  ],
                );
              }
              return const Center(child: Text("ไม่พบข้อมูล"));
            },
          ),
        ));
  }
}
