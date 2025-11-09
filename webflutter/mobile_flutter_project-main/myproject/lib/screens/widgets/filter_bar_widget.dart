import 'package:flutter/material.dart';

class FilterBarWidget extends StatelessWidget {
  const FilterBarWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 991;

    return Container(
      margin: const EdgeInsets.fromLTRB(30, 10, 15, 20),
      child: Wrap(
        spacing: 40,
        runSpacing: 16,
        children: [
          _buildSearchField(),
          _buildDropdown('Select a title'),
          _buildDropdown('Select an env_medium'),
          _buildDatePicker(),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      constraints: const BoxConstraints(minWidth: 200),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFDDDDDD)),
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Text(
            '',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Color(0xFF3C3C43)
            ),
          ),
          SizedBox(width: 6),
          Text(
            'sample_name',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w400,
              color: Color(0xFFBBBBBB)
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(String placeholder) {
    return Container(
      constraints: const BoxConstraints(minWidth: 240, maxWidth: 252),
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0x80A0A0A0)),
      ),
      padding: const EdgeInsets.all(15),
      child: Row(
        children: [
          Expanded(
            child: Text(
              placeholder,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w400,
                color: Color(0xFFA0A0A0)
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker() {
    return Container(
      constraints: const BoxConstraints(minWidth: 200),
      height: 51,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFFDDDDDD)),
      ),
      padding: const EdgeInsets.fromLTRB(17, 14, 17, 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 9),
          const Text(
            'Choose Date',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w400,
              color: Color(0xFFBBBBBB)
            ),
          ),
        ],
      ),
    );
  }
}
