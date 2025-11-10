import 'package:flutter/material.dart';

class CoachSearchBar extends StatefulWidget {
  final Function(String) onSearch;

  const CoachSearchBar({Key? key, required this.onSearch}) : super(key: key);

  @override
  _CoachSearchBarState createState() => _CoachSearchBarState();
}

class _CoachSearchBarState extends State<CoachSearchBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _controller,
        onChanged: widget.onSearch,
        decoration: InputDecoration(
          hintText: 'Search coaches...',
          prefixIcon: Icon(Icons.search, color: Colors.blue[800]),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}