import 'package:flutter/material.dart';
import 'filter_bar_widget.dart';
//import '../models/sample_data.dart';

class MainContentWidget extends StatelessWidget {
  const MainContentWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 991;
    //final sampleData = SampleDataRepository.getSampleData();

    return Expanded(
      child: Container(
        padding: EdgeInsets.only(
          right: isDesktop ? 0 : 20,
          top: isDesktop ? 0 : 40,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const FilterBarWidget(),
            Expanded(
              child: SingleChildScrollView(
                //child: DataTableWidget(data: sampleData),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF446342),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.fromLTRB(26, 28, 26, 28),
      margin: EdgeInsets.all(15),
      child: const Text(
        'Sample Data Viewer',
        style: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w600,
          color: Colors.white
        ),
      ),
    );
  }
}
