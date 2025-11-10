import 'package:flutter/material.dart';

class DobWidget extends StatelessWidget {
  const DobWidget({
    super.key,
    required this.dayController,
    required this.monthController,
    required this.yearController,
  });

  final TextEditingController dayController;
  final TextEditingController monthController;
  final TextEditingController yearController;

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(1900),
      lastDate: now,
    );

    if (pickedDate != null) {
      dayController.text = pickedDate.day.toString().padLeft(2, '0');
      monthController.text = pickedDate.month.toString().padLeft(2, '0');
      yearController.text = pickedDate.year.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _pickDate(context),
      child: AbsorbPointer( // disables manual typing, only picker allowed
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: dayController,
                decoration: InputDecoration(
                  labelText: "Day",
                  labelStyle: Theme.of(context)
                      .textTheme
                      .labelSmall!
                      .copyWith(fontWeight: FontWeight.w100),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: TextField(
                controller: monthController,
                decoration: InputDecoration(
                  labelText: "Month",
                  labelStyle: Theme.of(context)
                      .textTheme
                      .labelSmall!
                      .copyWith(fontWeight: FontWeight.w100,fontSize: 10),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: TextField(
                controller: yearController,
                decoration: InputDecoration(
                  labelText: "Year",
                  labelStyle: Theme.of(context)
                      .textTheme
                      .labelSmall!
                      .copyWith(fontWeight: FontWeight.w100),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
