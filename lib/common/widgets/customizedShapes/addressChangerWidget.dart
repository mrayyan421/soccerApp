import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

class CustomCountryStateCityPicker extends StatefulWidget {
  final ValueChanged<String> onCountryChanged;
  final ValueChanged<String> onStateChanged;
  final ValueChanged<String> onCityChanged;
  final String dropdownArrowImage;

  const CustomCountryStateCityPicker({
    Key? key,
    required this.onCountryChanged,
    required this.onStateChanged,
    required this.onCityChanged,
    this.dropdownArrowImage = 'assets/icons/custom_dropdown_arrow.png',
  }) : super(key: key);

  @override
  _CustomCountryStateCityPickerState createState() => _CustomCountryStateCityPickerState();
}

class _CustomCountryStateCityPickerState extends State<CustomCountryStateCityPicker> {
  List<Map<String, dynamic>> _countries = [];
  List<String> _states = [];
  List<String> _cities = [];

  String _selectedCountry = '';
  String _selectedState = '';
  String _selectedCity = '';

  @override
  void initState() {
    super.initState();
    _loadCountries();
  }

  Future<void> _loadCountries() async {
    try {
      final String data = await rootBundle.loadString('assets/country_data.json');
      final List<dynamic> jsonData = json.decode(data);
      setState(() {
        _countries = jsonData.cast<Map<String, dynamic>>();
      });
    } catch (e) {
      print('Error loading countries: $e');
    }
  }

  void _loadStates(String country) {
    // Implement state loading logic based on selected country
    final countryData = _countries.firstWhere((c) => c['name'] == country, orElse: () => {});
    setState(() {
      _states = List<String>.from(countryData['states'] ?? []);
      _selectedState = '';
      _cities = [];
      _selectedCity = '';
    });
  }

  void _loadCities(String country, String state) {
    // Implement city loading logic based on selected state
    final countryData = _countries.firstWhere((c) => c['name'] == country, orElse: () => {});
    final stateData = (countryData['states'] as List?)?.firstWhere(
            (s) => s['name'] == state,
        orElse: () => {}
    );
    setState(() {
      _cities = List<String>.from(stateData['cities'] ?? []);
      _selectedCity = '';
    });
  }

  Widget _buildCustomDropdown({
    required String title,
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
    bool enabled = true,
  }) {
    return GestureDetector(
      onTap: enabled ? () => _showCustomOptionsDialog(title, options, onChanged) : null,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
          color: enabled ? Colors.white : Colors.grey.shade100,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value.isEmpty ? 'Select $title' : value,
                style: TextStyle(
                  fontSize: 16,
                  color: value.isEmpty ? Colors.grey.shade500 : Colors.black,
                ),
              ),
            ),
            Image.asset(
              widget.dropdownArrowImage,
              width: 16,
              height: 16,
              color: enabled ? Colors.grey.shade600 : Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  void _showCustomOptionsDialog(String title, List<String> options, ValueChanged<String> onChanged) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          child: Container(
            constraints: BoxConstraints(maxHeight: 400),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Select $title',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Divider(),
                Expanded(
                  child: ListView.builder(
                    itemCount: options.length,
                    itemBuilder: (BuildContext context, int index) {
                      return ListTile(
                        title: Text(options[index]),
                        onTap: () {
                          onChanged(options[index]);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Country Dropdown
        _buildCustomDropdown(
          title: 'Country',
          value: _selectedCountry,
          options: _countries.map((c) => c['name'] as String).toList(),
          onChanged: (value) {
            setState(() {
              _selectedCountry = value;
              _loadStates(value);
            });
            widget.onCountryChanged(value);
          },
        ),
        SizedBox(height: 16),

        // State Dropdown
        _buildCustomDropdown(
          title: 'State',
          value: _selectedState,
          options: _states,
          onChanged: (value) {
            setState(() {
              _selectedState = value;
              _loadCities(_selectedCountry, value);
            });
            widget.onStateChanged(value);
          },
          enabled: _selectedCountry.isNotEmpty,
        ),
        SizedBox(height: 16),

        // City Dropdown
        _buildCustomDropdown(
          title: 'City',
          value: _selectedCity,
          options: _cities,
          onChanged: (value) {
            setState(() {
              _selectedCity = value;
            });
            widget.onCityChanged(value);
          },
          enabled: _selectedState.isNotEmpty,
        ),
      ],
    );
  }
}