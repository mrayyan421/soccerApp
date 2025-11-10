import 'package:flutter/material.dart';

class FileUploadBox extends StatelessWidget {
  final VoidCallback onTap;
  final List<String> files;

  const FileUploadBox({super.key, required this.onTap, required this.files});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(10),
        ),
        child: files.isEmpty
            ? const Center(
          child: Text("Attach Files", style: TextStyle(color: Colors.grey)),
        )
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: files.map((e) => Text(style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black),e.split('/').last)).toList(),
        ),
      ),
    );
  }
}
