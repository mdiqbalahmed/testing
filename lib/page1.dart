import 'package:flutter/material.dart';

class Page1 extends StatefulWidget {
  const Page1({super.key});

  @override
  State<Page1> createState() => _Page1State();
}

class _Page1State extends State<Page1> {
  String _output = "0"; // Current display
  String _input = ""; // Current input
  String _operator = "";
  final List<String> _history = []; // Store previous calculations

  void _buttonPressed(String value) {
    setState(() {
      if (value == "C") {
        _input = "";
        _output = "0";
        _operator = "";
      } else if (value == "=") {
        try {
          if (_operator.isNotEmpty && _input.contains(_operator)) {
            final parts = _input.split(_operator);
            if (parts.length == 2) {
              double num1 = double.parse(parts[0]);
              double num2 = double.parse(parts[1]);
              double result = 0;

              switch (_operator) {
                case '+':
                  result = num1 + num2;
                  break;
                case '-':
                  result = num1 - num2;
                  break;
                case '×':
                  result = num1 * num2;
                  break;
                case '÷':
                  result = num2 != 0 ? num1 / num2 : double.nan;
                  break;
              }

              _output = result.toString();
              _history.add("$_input = $_output");
              _input = _output;
              _operator = "";
            }
          }
        } catch (e) {
          _output = "Error";
        }
      } else if (["+", "-", "×", "÷"].contains(value)) {
        if (_input.isNotEmpty && !_input.contains(RegExp(r'[+\-×÷]'))) {
          _input += value;
          _operator = value;
        }
      } else {
        _input += value;
      }

      if (_input.isNotEmpty) _output = _input;
    });
  }

  Widget _buildButton(String text, {Color? color}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? Colors.deepPurple.shade200,
            padding: const EdgeInsets.all(24),
          ),
          onPressed: () => _buttonPressed(text),
          child: Text(text, style: const TextStyle(fontSize: 24)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calculator')),
      body: Column(
        children: [
          // History display
          Container(
            height: 100,
            padding: const EdgeInsets.all(8),
            color: Colors.grey.shade200,
            child: ListView.builder(
              reverse: true,
              itemCount: _history.length,
              itemBuilder: (context, index) {
                return Text(
                  _history[_history.length - 1 - index],
                  style: const TextStyle(fontSize: 18, color: Colors.black54),
                );
              },
            ),
          ),
          // Current output
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.bottomRight,
              child: Text(
                _output,
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          // Buttons
          Column(
            children: [
              Row(
                children: [
                  _buildButton("7"),
                  _buildButton("8"),
                  _buildButton("9"),
                  _buildButton("÷", color: Colors.orange),
                ],
              ),
              Row(
                children: [
                  _buildButton("4"),
                  _buildButton("5"),
                  _buildButton("6"),
                  _buildButton("×", color: Colors.orange),
                ],
              ),
              Row(
                children: [
                  _buildButton("1"),
                  _buildButton("2"),
                  _buildButton("3"),
                  _buildButton("-", color: Colors.orange),
                ],
              ),
              Row(
                children: [
                  _buildButton("0"),
                  _buildButton("C", color: Colors.red),
                  _buildButton("=", color: Colors.green),
                  _buildButton("+", color: Colors.orange),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
