import 'dart:math' as math;
import 'package:example/models/labSample.dart';
import 'package:example/screens/labForm.dart';
import 'package:example/screens/labShow.dart';
import 'package:example/screens/report_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:example/providers/showSample_providers.dart';

class MainShowPage extends StatefulWidget {
  final String sampName;

  const MainShowPage({super.key, required this.sampName});

  @override
  State<MainShowPage> createState() => _MainShowPageState();
}

class _MainShowPageState extends State<MainShowPage>
    with SingleTickerProviderStateMixin {
  bool _initialized = false;

  late AnimationController _controller;
  late Animation<double> _fadeAnim;

  LabSample? labData;

  final PageController _pageController = PageController(viewportFraction: 0.9);
  int _currentImageIndex = 0;

  final Color primaryGreen = const Color(0xFF018051);
  final Color softGreen = const Color(0xFFF2F7F4);
  final Color tabBarGreen = const Color(0xFF0F6A55);
  final Color sectionGreen = const Color(0xFFE9F2ED);
  final Color borderGreen = const Color(0xFFD8E6DE);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final provider = Provider.of<ShowsampleProviders>(context, listen: false);
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await provider.loadSampleDetail(widget.sampName);
        if (mounted && provider.selectedSample?.lab != null) {
          setState(() => labData = provider.selectedSample!.lab);
        }
        _controller.forward();
      });
      _initialized = true;
    }
  }

  // ================= INFO CARD =================

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      elevation: 0.5,
      color: Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: borderGreen),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: primaryGreen),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value.isNotEmpty ? value : "-",
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= SECTION =================

  Widget _section(String title, List<Widget> children) {
    return Card(
      elevation: 2,
      color: sectionGreen,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: primaryGreen,
              ),
            ),
            const SizedBox(height: 8),
            Column(
              children: children
                  .map(
                    (w) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: w,
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _twoSide(Widget left, Widget right) {
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < 900) {
        return Column(
          children: [
            left,
            const SizedBox(height: 12),
            right,
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: left),
          const SizedBox(width: 14),
          Expanded(child: right),
        ],
      );
    });
  }

  // ================= IMAGE GALLERY =================

  Widget _buildImages(List<String> images) {
    final bool showArrow = images.length > 1;

    return LayoutBuilder(
      builder: (context, c) {
        // à¹ƒà¸«à¹‰à¸£à¸¹à¸›à¸”à¸¹à¸ªà¸¡à¸ªà¹ˆà¸§à¸™à¸‚à¸¶à¹‰à¸™ (à¹„à¸¡à¹ˆà¸¢à¸²à¸§à¹à¸šà¸™à¹€à¸à¸´à¸™)
        final double targetHeight =
            math.max(220, math.min(c.maxWidth / 1.33, 360)); // ~4:3
        return SizedBox(
          height: targetHeight, // à¸ªà¸¹à¸‡à¸žà¸­à¸”à¸µ à¹„à¸¡à¹ˆà¹ƒà¸«à¸à¹ˆà¹€à¸à¸´à¸™
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: images.length,
                onPageChanged: (i) => setState(() => _currentImageIndex = i),
                itemBuilder: (_, i) {
                  final img = images[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: img.startsWith("http")
                          ? Image.network(img, fit: BoxFit.cover)
                          : Image.asset("assets/$img", fit: BoxFit.cover),
                    ),
                  );
                },
              ),
              if (showArrow && _currentImageIndex > 0)
                Positioned(
                  left: 6,
                  top: 0,
                  bottom: 0,
                  child: _nav(
                    Icons.chevron_left,
                    () => _pageController.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    ),
                  ),
                ),
              if (showArrow && _currentImageIndex < images.length - 1)
                Positioned(
                  right: 6,
                  top: 0,
                  bottom: 0,
                  child: _nav(
                    Icons.chevron_right,
                    () => _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _nav(IconData icon, VoidCallback onTap) {
    return CircleAvatar(
      radius: 18,
      backgroundColor: primaryGreen.withOpacity(0.8),
      child: IconButton(
        icon: Icon(icon, size: 20, color: Colors.white),
        onPressed: onTap,
      ),
    );
  }

  // ================= SAMPLE TAB =================

  Widget _sampleTab(ShowsampleProviders p) {
    final s = p.selectedSample!;

    return FadeTransition(
      opacity: _fadeAnim,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            _twoSide(
              _section("Sample Info", [
                _infoCard(
                    icon: Icons.title,
                    title: "Title",
                    value: s.sampTitle ?? ""),
                _infoCard(
                    icon: Icons.date_range,
                    title: "Collection Date",
                    value: s.collectionDate?.toString() ?? ""),
                _infoCard(
                    icon: Icons.description,
                    title: "Description",
                    value: s.description ?? ""),
                _infoCard(
                    icon: Icons.bug_report,
                    title: "Organism",
                    value: s.organism ?? ""),
                _infoCard(
                    icon: Icons.science,
                    title: "Collection Method",
                    value: s.collectMeth ?? ""),
                _infoCard(
                    icon: Icons.device_hub,
                    title: "Sample Device",
                    value: s.sampCollectDevice ?? ""),
                _infoCard(
                    icon: Icons.category,
                    title: "Sample Size",
                    value: s.sampSize?.toString() ?? ""),
                _infoCard(
                    icon: Icons.folder_special,
                    title: "Bioproject ID",
                    value: s.bioprojectId ?? ""),
              ]),
              _section("Environment Info", [
                _infoCard(
                  icon: Icons.map,
                  title: "Lat / Long",
                  value: "${s.geoLatlon?[0] ?? "-"}, ${s.geoLatlon?[1] ?? "-"}",
                ),
                _infoCard(
                    icon: Icons.terrain,
                    title: "Altitude",
                    value: s.alt?.toString() ?? ""),
                _infoCard(
                  icon: Icons.place,
                  title: "Address",
                  value:
                      "${s.addressSubdistrict ?? "-"} ${s.addressDistrict ?? ""} ${s.addressProvince ?? ""}",
                ),
                _infoCard(
                    icon: Icons.thermostat,
                    title: "Temperature",
                    value: s.temp?.toString() ?? ""),
                _infoCard(
                    icon: Icons.opacity,
                    title: "Humidity",
                    value: s.humidity?.toString() ?? ""),
                _infoCard(
                    icon: Icons.grain,
                    title: "Precipitation",
                    value: s.precpt?.toString() ?? ""),
              ]),
            ),
            const SizedBox(height: 12),
            _twoSide(
              _section("Area History", [
                _infoCard(
                    icon: Icons.agriculture,
                    title: "Agrochemical",
                    value: s.agrochemAddition ?? ""),
                _infoCard(
                    icon: Icons.recycling,
                    title: "Crop Rotation",
                    value: s.cropRotation ?? ""),
                _infoCard(
                    icon: Icons.landscape,
                    title: "Current Land Use",
                    value: s.curLandUse ?? ""),
                _infoCard(
                    icon: Icons.park,
                    title: "Vegetation",
                    value: s.curVegetation ?? ""),
                _infoCard(
                    icon: Icons.water_damage,
                    title: "Flooding",
                    value: s.flooding ?? ""),
                _infoCard(
                    icon: Icons.local_fire_department,
                    title: "Fire",
                    value: s.fire ?? ""),
                _infoCard(
                    icon: Icons.history,
                    title: "Previous Land Use",
                    value: s.previousLandUse ?? ""),
                _infoCard(
                    icon: Icons.construction,
                    title: "Previous Method",
                    value: s.previousLandUseMeth ?? ""),
              ]),
              _section("Collected By", [
                _infoCard(
                    icon: Icons.person,
                    title: "Name",
                    value: s.collectedByName ?? ""),
              ]),
            ),
            if (s.pictures != null && s.pictures!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: _section(
                  "Images",
                  [
                    _buildImages(s.pictures!),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ================= LAB TAB =================

  // ================= LAB TAB =================

  Widget _labTab() {
    // ???? 1: ?????????????? -> ???????????????????????????
    if (labData == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.science, color: primaryGreen, size: 42),
                  const SizedBox(height: 12),
                  Text(
                    "à¸¢à¸±à¸‡à¹„à¸¡à¹ˆà¸¡à¸µà¸‚à¹‰à¸­à¸¡à¸¹à¸¥ Lab",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "à¸à¸”à¸›à¸¸à¹ˆà¸¡à¸”à¹‰à¸²à¸™à¸¥à¹ˆà¸²à¸‡à¹€à¸žà¸·à¹ˆà¸­à¹„à¸›à¸à¸£à¸­à¸à¸‚à¹‰à¸­à¸¡à¸¹à¸¥",
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final createdLab = await Navigator.push<LabSample>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LabFormWidget(
                              sampleName: widget.sampName,
                            ),
                          ),
                        );
                        if (createdLab != null) {
                          setState(() => labData = createdLab);
                        }
                      },
                      icon: const Icon(Icons.add),
                      label: const Text("à¹€à¸žà¸´à¹ˆà¸¡à¸‚à¹‰à¸­à¸¡à¸¹à¸¥ Lab"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: LabInfoDisplay(
          lab: labData!,
          onEdit: () async {
            final updatedLab = await Navigator.push<LabSample>(
              context,
              MaterialPageRoute(
                builder: (_) => LabFormWidget(
                  sampleName: widget.sampName,
                  initialLab: labData,
                ),
              ),
            );
            if (updatedLab != null) {
              setState(() => labData = updatedLab);
            }
          },
        ),
      ),
    );
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: softGreen,
        appBar: AppBar(
          backgroundColor: primaryGreen,
          title: Text("à¸£à¸²à¸¢à¸¥à¸°à¹€à¸­à¸µà¸¢à¸” ${widget.sampName}"),
          actions: [
            // ================== à¸›à¸¸à¹ˆà¸¡ PRINT ==================
            // à¹ƒà¸Šà¹‰ Consumer à¹€à¸žà¸·à¹ˆà¸­à¸”à¸¶à¸‡à¸‚à¹‰à¸­à¸¡à¸¹à¸¥à¸›à¸±à¸ˆà¸ˆà¸¸à¸šà¸±à¸™à¸ˆà¸²à¸ Provider
            Consumer<ShowsampleProviders>(
              builder: (context, provider, child) {
                return IconButton(
                  icon: const Icon(Icons.print, color: Colors.white),
                  tooltip: "Print Report",
                  onPressed: () {
                    if (provider.selectedSample != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ReportScreen(
                            sampleData: provider.selectedSample!,
                            // à¸ªà¹ˆà¸‡à¸‚à¹‰à¸­à¸¡à¸¹à¸¥ Lab à¸—à¸µà¹ˆà¹€à¸à¹‡à¸šà¹„à¸§à¹‰à¹ƒà¸™ State à¸‚à¸­à¸‡à¸«à¸™à¹‰à¸²à¸™à¸µà¹‰à¹„à¸›à¸”à¹‰à¸§à¸¢
                            labData: labData, 
                          ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Data not ready")),
                      );
                    }
                  },
                );
              },
            ),
            const SizedBox(width: 8),
            // ===============================================
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(kToolbarHeight),
            child: Container(
              color: tabBarGreen,
              child: const TabBar(
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                tabs: [
                  Tab(
                    icon: Icon(Icons.folder),
                    text: "Sample",
                  ),
                  Tab(
                    icon: Icon(Icons.science),
                    text: "Laboratory",
                  ),
                ],
              ),
            ),
          ),
        ),
        body: Consumer<ShowsampleProviders>(
          builder: (_, p, __) {
            if (p.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (p.selectedSample == null) {
              return const Center(child: Text("à¹„à¸¡à¹ˆà¸žà¸šà¸‚à¹‰à¸­à¸¡à¸¹à¸¥"));
            }
            return TabBarView(
              children: [
                _sampleTab(p),
                _labTab(),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _pageController.dispose();
    super.dispose();
  }
}
