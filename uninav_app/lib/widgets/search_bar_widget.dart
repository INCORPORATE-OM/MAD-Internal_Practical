import 'package:flutter/material.dart';

class CampusSearchBar extends StatelessWidget {
  const CampusSearchBar({super.key, required this.onSearch});

  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: SearchBar(
        hintText: 'Search classrooms, offices, facilities...',
        leading: const Icon(Icons.search),
        onChanged: onSearch,
        elevation: const WidgetStatePropertyAll(4),
      ),
    );
  }
}
