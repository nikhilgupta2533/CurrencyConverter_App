import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CurrencyConverterMaterialPage extends StatefulWidget {
  const CurrencyConverterMaterialPage({super.key});

  @override
  State<CurrencyConverterMaterialPage> createState() =>
      _CurrencyConverterMaterialPageState();
}

class _CurrencyConverterMaterialPageState
    extends State<CurrencyConverterMaterialPage> {
  double result = 0;
  double dollarRate = 0; // 🔹 Added for live rate
  final TextEditingController textEditingController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchDollarRate(); // 🔹 Fetch rate on startup
  }

  Future<void> fetchDollarRate() async {
    final response =
    await http.get(Uri.parse('https://api.exchangerate-api.com/v4/latest/USD'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      dollarRate = data['rates']['INR'];
      setState(() {});
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to fetch exchange rate')),
      );
    }
  }

  void convert() {
    final input = textEditingController.text.trim();
    final value = double.tryParse(input);

    if (value != null && dollarRate > 0) {
      result = value * dollarRate;
    } else {
      result = 0;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid input or rate not loaded')),
      );
    }

    setState(() {});
  }

  @override
  void dispose() {
    textEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderSide: const BorderSide(
        width: 2.0,
        style: BorderStyle.solid,
      ),
      borderRadius: BorderRadius.circular(5),
    );

    return Scaffold(
      backgroundColor: Colors.blueGrey,
      appBar: AppBar(
        backgroundColor: Colors.blueGrey,
        elevation: 0,
        title: const Text('💰Currency Converter💰', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              // TextField(decoration: InputDecoration(prefixIcon: Icon(Icons.currency_rupee)),),
              // Text(
              //   'INR ${result != 0 ? result.toStringAsFixed(1) : result.toStringAsFixed(0)}',
              //   style: const TextStyle(
              //     fontSize: 55,
              //     fontWeight: FontWeight.bold,
              //     color: Color.fromARGB(255, 255, 255, 255),
              //   ),
              // ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.currency_rupee,
                    size: 55,
                    color: Colors.white,
                  ),
                  Text(
                    result != 0 ? result.toStringAsFixed(1) : result.toStringAsFixed(0),
                    style: const TextStyle(
                      fontSize: 55,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 255, 255, 255),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 8),
              Text(
                dollarRate > 0
                    ? 'Live Rate: 1 USD = ₹${dollarRate.toStringAsFixed(2)}'
                    : 'Fetching live rate...',
                style: TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: textEditingController,
                style: const TextStyle(
                  color: Colors.black,
                ),
                decoration: InputDecoration(
                  hintText: 'Please enter the amount in USD',
                  hintStyle: const TextStyle(
                    color: Colors.black,
                  ),
                  prefixIcon: const Icon(Icons.monetization_on_outlined),
                  prefixIconColor: Colors.black,
                  filled: true,
                  fillColor: Colors.white,
                  focusedBorder: border,
                  enabledBorder: border,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: convert,
                style: TextButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                child: const Text('Convert'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
