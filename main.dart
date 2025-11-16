import 'package:flutter/material.dart';
import 'package:kartset_app/model/labSample.dart';
import 'package:kartset_app/providers/showSample_providers.dart';
import 'package:kartset_app/screens/labForm.dart';
import 'package:kartset_app/widget/my_drawer.dart'; 
import 'package:provider/provider.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ShowsampleProviders()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: const SampleInfoPage(),
      ),
    );
  }
}

class SampleInfoPage extends StatefulWidget {
  const SampleInfoPage({super.key});

  @override
  State<SampleInfoPage> createState() => _SampleInfoPageState();
}

class _SampleInfoPageState extends State<SampleInfoPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F3F5),
      appBar: AppBar(
        title: const Text('Sample Data'),
        backgroundColor: Colors.brown,
        centerTitle: true,
      ),
      drawer: const MyDrawer(),
      body: Consumer<ShowsampleProviders>(
        builder: (context, provider, child) {
          final samples = provider.getSampleList;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // ======================
                // SAMPLE LIST
                // ======================
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: samples.length,
                  itemBuilder: (context, index) {
                    final sample = samples[index];
                    return Card(
                      elevation: 5,
                      shadowColor: Colors.black26,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      margin: const EdgeInsets.only(bottom: 20),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.science,
                                    color: Colors.brown, size: 28),
                                const SizedBox(width: 10),
                                Text(
                                  sample.sampleName,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.brown,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 30),
                            buildField("Title", sample.title),
                            buildField("Organism", sample.organism),
                            buildField("BioProject ID", sample.bioProjectId),
                            buildField("Depth", sample.depth),
                            buildField("Collection Date", sample.collectionDate),
                            buildField("Latitude & Longitude",
                                sample.latitudeAndLongitude),
                            buildField("Description", sample.description),
                            buildField("Environmental", sample.environmental),
                            buildField("Isolation Source", sample.isolation),
                            buildField("Collection Method", sample.collection),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerRight,
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),

                LabFormWidget(onSave: (LabSample lab) {  },), 

                const SizedBox(height: 60),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget buildField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F8F8),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.black12),
            ),
            child: Text(value.isEmpty ? "-" : value,
                style: const TextStyle(fontSize: 15)),
          ),
        ],
      ),
    );
  }
}
