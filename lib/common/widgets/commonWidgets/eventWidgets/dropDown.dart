import 'dart:io' show Platform;
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class EventTypePicker extends StatelessWidget {
  final List<String> eventTypes = ['Campaign', 'Webinar', 'Workshop', 'Other'];
  final String selectedType;
  final Function(String) onChanged;

  EventTypePicker({
    Key? key,
    required this.selectedType,
    required this.onChanged,
  }) : super(key: key);

  static const TextStyle kEventTypeTextStyle = TextStyle(
    color: Colors.black,
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Platform.isIOS
            ? GestureDetector(
          onTap: () => _showCupertinoPicker(context),
          child: InputDecorator(
            decoration: const InputDecoration(labelText: 'Event Type'),
            child: Text(
              selectedType.isEmpty ? 'Select Event Type' : selectedType,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black),
            ),
          ),
        )
            : DropdownButtonFormField<String>(
          value: selectedType.isEmpty ? null : selectedType,
          items: eventTypes
              .map((type) => DropdownMenuItem(
            value: type,
            child: Text(type, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black)),
          ))
              .toList(),
          onChanged: (val) => onChanged(val ?? ''),
          decoration: const InputDecoration(labelText: 'Event Type'),
          dropdownColor: kColorConstants.klElevatedGrdClr2,
          iconEnabledColor: kColorConstants.klIconButtonColor,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black),
        ),
      ],
    );
  }

  void _showCupertinoPicker(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 250,
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: CupertinoPicker(
          backgroundColor: kColorConstants.klElevatedGrdClr2,
          itemExtent: 32,
          scrollController: FixedExtentScrollController(
            initialItem: eventTypes.indexOf(selectedType),
          ),
          onSelectedItemChanged: (index) => onChanged(eventTypes[index]),
          children: eventTypes
              .map((type) => Text(type, style: kEventTypeTextStyle))
              .toList(),
        ),
      ),
    );
  }
}