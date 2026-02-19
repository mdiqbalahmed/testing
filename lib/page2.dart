import 'package:flutter/material.dart';

class Page2 extends StatefulWidget {
  const Page2({super.key});

  @override
  State<Page2> createState() => _Page2State();
}

class _Page2State extends State<Page2> {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightCmController = TextEditingController();
  final TextEditingController _heightFtController = TextEditingController();
  final TextEditingController _heightInController = TextEditingController();

  String _result = "";
  Color _resultColor = Colors.black;

  // Dropdown for weight
  final List<String> _weightUnits = ['kg', 'lbs'];
  String _selectedWeightUnit = 'kg';

  // Dropdown for height type
  final List<String> _heightUnits = ['cm', 'ft'];
  String _selectedHeightUnit = 'cm';

  void _calculateBMI() {
    FocusScope.of(context).unfocus();

    // Weight input
    double? weight = double.tryParse(_weightController.text);
    if (weight == null || weight <= 0) {
      setState(() {
        _result = "Please enter a valid weight";
        _resultColor = Colors.red;
      });
      return;
    }

    if (_selectedWeightUnit == 'lbs') {
      weight = weight * 0.453592; // convert lbs to kg
    }

    // Height input
    double heightCm;
    if (_selectedHeightUnit == 'cm') {
      double? cm = double.tryParse(_heightCmController.text);
      if (cm == null || cm <= 0) {
        setState(() {
          _result = "Please enter valid height in cm";
          _resultColor = Colors.red;
        });
        return;
      }
      heightCm = cm;
    } else {
      // ft + in
      double? ft = double.tryParse(_heightFtController.text);
      double? inch = double.tryParse(_heightInController.text);
      if (ft == null || ft < 0 || inch == null || inch < 0) {
        setState(() {
          _result = "Please enter valid height in ft and in";
          _resultColor = Colors.red;
        });
        return;
      }
      heightCm = ft * 30.48 + inch * 2.54; // convert to cm
    }

    if (heightCm < 50 || heightCm > 300) {
      setState(() {
        _result = "Please enter height between 50-300 cm";
        _resultColor = Colors.red;
      });
      return;
    }

    // Calculate BMI
    final bmi = weight / ((heightCm / 100) * (heightCm / 100));
    final (category, color) = _getBMICategory(bmi);

    setState(() {
      _result = "BMI: ${bmi.toStringAsFixed(1)}\n($category)";
      _resultColor = color;
    });
  }

  (String, Color) _getBMICategory(double bmi) {
    if (bmi < 18.5) return ("Underweight 🟡", Colors.orange);
    if (bmi < 25) return ("Normal ✅", Colors.green);
    if (bmi < 30) return ("Overweight 🟠", Colors.orange);
    return ("Obese 🔴", Colors.red);
  }

  void _resetCalculator() {
    setState(() {
      _weightController.clear();
      _heightCmController.clear();
      _heightFtController.clear();
      _heightInController.clear();
      _result = "";
      _resultColor = Colors.black;
      _selectedWeightUnit = 'kg';
      _selectedHeightUnit = 'cm';
    });
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BMI Calculator'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _resetCalculator,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Weight Input + Dropdown
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _weightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Weight",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.monitor_weight),
                      hintText: "Enter weight",
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: _selectedWeightUnit,
                  items: _weightUnits
                      .map(
                        (unit) =>
                            DropdownMenuItem(value: unit, child: Text(unit)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedWeightUnit = value);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Height Input + Dropdown
            Row(
              children: [
                Expanded(
                  child: _selectedHeightUnit == 'cm'
                      ? TextField(
                          controller: _heightCmController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: "Height (cm)",
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.height),
                            hintText: "Enter height in cm",
                          ),
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _heightFtController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: "Feet",
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _heightInController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: "Inches",
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: _selectedHeightUnit,
                  items: _heightUnits
                      .map(
                        (unit) =>
                            DropdownMenuItem(value: unit, child: Text(unit)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedHeightUnit = value);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _calculateBMI,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      "Calculate",
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _resetCalculator,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.deepPurple),
                    ),
                    child: const Text(
                      "Reset",
                      style: TextStyle(fontSize: 18, color: Colors.deepPurple),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Result
            if (_result.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _resultColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _resultColor.withOpacity(0.3)),
                ),
                child: Text(
                  _result,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: _resultColor,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightCmController.dispose();
    _heightFtController.dispose();
    _heightInController.dispose();
    super.dispose();
  }
}
