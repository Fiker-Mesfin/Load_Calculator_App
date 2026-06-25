import 'package:flutter/material.dart';
import '../models/load_record.dart';
import '../services/load_calculator_service.dart';
import '../widgets/result_card.dart';
import '../services/storage_service.dart';
import 'history_screen.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _applianceController = TextEditingController();
  final _voltageController = TextEditingController();
  final _currentController = TextEditingController();
  final _hoursController = TextEditingController();
  final _rateController = TextEditingController();
  LoadRecord? _record;
  bool _isCalculated = false;

  @override
  void dispose() {
    _applianceController.dispose();
    _voltageController.dispose();
    _currentController.dispose();
    _hoursController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  void _calculateLoad() async {
    if (!_formKey.currentState!.validate()) return;

    final result = LoadCalculatorService.calculate(
      applianceName: _applianceController.text.trim(),
      voltage: double.parse(_voltageController.text),
      current: double.parse(_currentController.text),
      hoursPerDay: double.parse(_hoursController.text),
      ratePerKwh: double.parse(_rateController.text),
    );

    await StorageService.saveRecord(result);
    setState(() {
      _record = result;
      _isCalculated = true;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('⚡ Calculation saved successfully!'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: Colors.indigo,
      ),
    );
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    _applianceController.clear();
    _voltageController.clear();
    _currentController.clear();
    _hoursController.clear();
    _rateController.clear();
    setState(() {
      _record = null;
      _isCalculated = false;
    });
  }

  InputDecoration _inputStyle(String label, String hint, IconData icon) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.indigo.shade400),
      filled: true,
      fillColor: Colors.white.withOpacity(0.9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.indigo.withOpacity(0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.indigo, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F8),
      body: Stack(
        children: [
          // Background "Circuit" Decoration
          Positioned(
            top: -20,
            right: -20,
            child: Icon(Icons.settings_input_component,
                size: 200, color: Colors.indigo.withOpacity(0.03)),
          ),
          Positioned(
            bottom: 50,
            left: -30,
            child: Icon(Icons.bolt,
                size: 150, color: Colors.blueAccent.withOpacity(0.03)),
          ),

          CustomScrollView(
            slivers: [
              // Collapsing App Bar for better space management
              SliverAppBar(
                expandedHeight: 140.0,
                floating: false,
                pinned: true,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: true,
                  title: const Text("Load Calculator",
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Colors.white)),
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF1A237E), Color(0xFF3949AB)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 40),
                        child: Icon(Icons.power, color: Colors.white.withOpacity(0.1), size: 100),
                      ),
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.history_rounded, color: Colors.white),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HistoryScreen())),
                  ),
                ],
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Text(
                        "Energy insights at your fingertips",
                        style: TextStyle(color: Colors.indigo.shade300, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 20),

                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            // Glassmorphism-style Form Card
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(25),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.indigo.withOpacity(0.08),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  )
                                ],
                              ),
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  TextFormField(
                                    controller: _applianceController,
                                    validator: (v) => v!.isEmpty ? 'Required' : null,
                                    decoration: _inputStyle('Appliance', 'e.g. Microwave', Icons.outlet_rounded),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          controller: _voltageController,
                                          keyboardType: TextInputType.number,
                                          decoration: _inputStyle('Volts (V)', '230', Icons.electrical_services),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: TextFormField(
                                          controller: _currentController,
                                          keyboardType: TextInputType.number,
                                          decoration: _inputStyle('Amps (A)', '0.5', Icons.sensors),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    controller: _hoursController,
                                    keyboardType: TextInputType.number,
                                    decoration: _inputStyle('Hours/Day', '8', Icons.timer_outlined),
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    controller: _rateController,
                                    keyboardType: TextInputType.number,
                                    decoration: _inputStyle('Rate per kWh', '0.12', Icons.monetization_on_outlined),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Main Action Buttons
                            Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Container(
                                    height: 55,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(15),
                                      gradient: const LinearGradient(colors: [Color(0xFF3949AB), Color(0xFF1E88E5)]),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.indigo.withOpacity(0.3),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        )
                                      ],
                                    ),
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                      ),
                                      onPressed: _calculateLoad,
                                      icon: const Icon(Icons.flash_on_rounded, color: Colors.white),
                                      label: const Text('CALCULATE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  height: 55,
                                  width: 55,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(15),
                                    border: Border.all(color: Colors.indigo.shade100),
                                  ),
                                  child: IconButton(
                                    onPressed: _clearForm,
                                    icon: const Icon(Icons.refresh_rounded, color: Colors.indigo),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 20),

                            // Animated Result Display
                            if (_record != null)
                              AnimatedOpacity(
                                duration: const Duration(milliseconds: 500),
                                opacity: _isCalculated ? 1.0 : 0.0,
                                child: ResultCard(record: _record!),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}