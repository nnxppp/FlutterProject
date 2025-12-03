import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:example/providers/showSample_providers.dart';

class MainShowPage extends StatefulWidget {
  final String sampName;
  const MainShowPage({super.key, required this.sampName});

  @override
  _MainShowPageState createState() => _MainShowPageState();
}

class _MainShowPageState extends State<MainShowPage> with SingleTickerProviderStateMixin {
  bool _initialized = false;
  late AnimationController _controller;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final provider = Provider.of<SampleProvider>(context, listen: false);
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (mounted) await provider.loadSampleDetail(widget.sampName);
        _controller.forward();
      });
      _initialized = true;
    }
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.brown[700]),
          const SizedBox(width: 8),
          Text(
            "$label: ",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown[800]),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : "-",
              style: TextStyle(color: Colors.brown[700]),
            ),
          ),
        ],
      ),
    );
  }

  /// 🔥 Section เปลี่ยนสีได้
  Widget _section(
      String title,
      List<Widget> children,
      Color startColor,
      Color endColor,
      ) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [startColor, endColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.folder, color: Colors.brown[700]),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown[900],
                  ),
                ),
              ],
            ),
            const Divider(color: Colors.brown, thickness: 1),
            ...children,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 🎨 โทนสีแต่ละ section (ไล่ระดับน้ำตาล)
    final section1Start = Colors.brown.shade50;
    final section1End   = Colors.brown.shade100;

    final section2Start = Colors.brown.shade100;
    final section2End   = Colors.brown.shade200;

    final section3Start = Colors.brown.shade200;
    final section3End   = Colors.brown.shade300;

    final section4Start = Colors.brown.shade300;
    final section4End   = Colors.brown.shade400;

    return Scaffold(
      backgroundColor: Colors.brown[50],
      appBar: AppBar(
        title: Text("รายละเอียด ${widget.sampName}"),
        backgroundColor: Colors.brown[600],
      ),
      body: Consumer<SampleProvider>(
        builder: (context, p, _) {
          if (p.loading) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.brown),
            );
          }

          if (!p.loading && p.selectedSample == null) {
            return const Center(
              child: Text(
                "❌ ไม่พบข้อมูลตัวอย่างนี้",
                style: TextStyle(color: Colors.red, fontSize: 18),
              ),
            );
          }

          final s = p.selectedSample!;

          return FadeTransition(
            opacity: _fadeAnim,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ⭐ SECTION 1 — SAMPLE INFO
                  _section("Sample Info", [
                    _infoRow(Icons.title, "Title", s.sampTitle ?? ""),
                    _infoRow(Icons.date_range, "Collection Date", s.collectionDate?.toString() ?? ""),
                    _infoRow(Icons.description, "Description", s.description ?? ""),
                    _infoRow(Icons.bug_report, "Organism", s.organism ?? ""),
                    _infoRow(Icons.water, "Environment Medium", s.envMedium ?? ""),
                    _infoRow(Icons.science, "Collection Method", s.collectMeth ?? ""),
                    _infoRow(Icons.height, "Depth", s.depth?.toString() ?? ""),
                    _infoRow(Icons.location_on, "Isolate Source", s.isolSource ?? ""),
                    _infoRow(Icons.device_hub, "Sample Device", s.sampCollectDevice ?? ""),
                    _infoRow(Icons.category, "Sample Size", s.sampSize?.toString() ?? ""),
                    _infoRow(Icons.folder_special, "Bioproject ID", s.bioprojectId ?? ""),
                  ], section1Start, section1End),

                  // ⭐ SECTION 2 — ENVIRONMENT INFO
                  _section("Environment Info", [
                    _infoRow(Icons.map, "Latitude/Longitude",
                        "${s.geoLatlon?[0] ?? '-'}, ${s.geoLatlon?[1] ?? '-'}"),
                    _infoRow(Icons.terrain, "Altitude", s.alt?.toString() ?? ""),
                    _infoRow(Icons.place, "Address",
                        "${s.addressSubdistrict ?? '-'} ${s.addressDistrict ?? ''} ${s.addressProvince ?? ''}"),
                    _infoRow(Icons.thermostat, "Temp", s.temp?.toString() ?? ""),
                    _infoRow(Icons.opacity, "Humidity", s.humidity?.toString() ?? ""),
                    _infoRow(Icons.grain, "Precipitation", s.precpt?.toString() ?? ""),
                    _infoRow(Icons.explore, "Slope Aspect", s.slopeAspect ?? ""),
                    _infoRow(Icons.show_chart, "Slope Gradient", s.slopeGradient?.toString() ?? ""),
                    _infoRow(Icons.layers, "Soil Horizon", s.soilHorizon ?? ""),
                  ], section2Start, section2End),

                  // ⭐ SECTION 3 — AREA HISTORY
                  _section("Area History", [
                    _infoRow(Icons.agriculture, "Agrochemical Addition", s.agrochemAddition ?? ""),
                    _infoRow(Icons.recycling, "Crop Rotation", s.cropRotation ?? ""),
                    _infoRow(Icons.landscape, "Current Land Use", s.curLandUse ?? ""),
                    _infoRow(Icons.park, "Current Vegetation", s.curVegetation ?? ""),
                    _infoRow(Icons.water_drop, "Drainage Class", s.drainageClass ?? ""),
                    _infoRow(Icons.warning, "Extreme Event", s.extremeEvent ?? ""),
                    _infoRow(Icons.local_fire_department, "Fire", s.fire ?? ""),
                    _infoRow(Icons.water_damage, "Flooding", s.flooding ?? ""),
                    _infoRow(Icons.history, "Previous Land Use", s.previousLandUse ?? ""),
                    _infoRow(Icons.construction, "Previous Land Use Method", s.previousLandUseMeth ?? ""),
                  ], section3Start, section3End),

                  // ⭐ SECTION 4 — COLLECTED BY
                  _section("Collected By", [
                    _infoRow(Icons.person, "Name", s.collectedByName ?? ""),
                  ], section4Start, section4End),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
