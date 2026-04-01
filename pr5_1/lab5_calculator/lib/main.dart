import 'package:flutter/material.dart';

void main() {
  runApp(const ReliabilityApp());
}

class ReliabilityApp extends StatelessWidget {
  const ReliabilityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Калькулятор Надійності ЕПС',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const Task1Screen(),
    const Task2Screen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Практична робота №5', style: TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.account_tree_outlined),
            selectedIcon: Icon(Icons.account_tree),
            label: 'Надійність (Завд. 1)',
          ),
          NavigationDestination(
            icon: Icon(Icons.attach_money_outlined),
            selectedIcon: Icon(Icons.attach_money),
            label: 'Збитки (Завд. 2)',
          ),
        ],
      ),
    );
  }
}

//  Завдання 1: Надійність 

class Task1Screen extends StatefulWidget {
  const Task1Screen({super.key});

  @override
  State<Task1Screen> createState() => _Task1ScreenState();
}

class _Task1ScreenState extends State<Task1Screen> {
  // Контролери з дефолтними значеннями з контрольного прикладу 3.1
  final _w1 = TextEditingController(text: '0.01');
  final _t1 = TextEditingController(text: '30');
  
  final _w2 = TextEditingController(text: '0.07');
  final _t2 = TextEditingController(text: '10');
  
  final _w3 = TextEditingController(text: '0.015');
  final _t3 = TextEditingController(text: '100');
  
  final _w4 = TextEditingController(text: '0.02');
  final _t4 = TextEditingController(text: '15');
  
  final _w5 = TextEditingController(text: '0.18');
  final _t5 = TextEditingController(text: '2');
  
  final _kpMax = TextEditingController(text: '43');
  final _wSection = TextEditingController(text: '0.02');

  String _result = '';

  void _calculate() {
    try {
      double w1 = double.parse(_w1.text);
      double t1 = double.parse(_t1.text);
      double w2 = double.parse(_w2.text);
      double t2 = double.parse(_t2.text);
      double w3 = double.parse(_w3.text);
      double t3 = double.parse(_t3.text);
      double w4 = double.parse(_w4.text);
      double t4 = double.parse(_t4.text);
      double w5 = double.parse(_w5.text);
      double t5 = double.parse(_t5.text);
      
      double kpMax = double.parse(_kpMax.text);
      double wSection = double.parse(_wSection.text);

      double wOc = w1 + w2 + w3 + w4 + w5;
      double tBoc = (w1 * t1 + w2 * t2 + w3 * t3 + w4 * t4 + w5 * t5) / wOc;
      double kaOc = (wOc * tBoc) / 8760;
      double kpOc = 1.2 * (kpMax / 8760);

      double wDk = 2 * wOc * (kaOc + kpOc);
      double wDs = wDk + wSection;

      setState(() {
        _result = '''
ОДНОКОЛОВА СИСТЕМА
w_oc = ${wOc.toStringAsFixed(4)} рік⁻¹
t_B.oc = ${tBoc.toStringAsFixed(2)} год.
k_a.oc = ${kaOc.toStringAsExponential(3)}
k_p.oc = ${kpOc.toStringAsExponential(3)}

ДВОКОЛОВА СИСТЕМА
w_dk = ${wDk.toStringAsExponential(3)} рік⁻¹
w_ds = ${wDs.toStringAsFixed(5)} рік⁻¹
''';
      });
    } catch (e) {
      setState(() => _result = 'Помилка введення даних. Перевірте формат чисел.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        _buildSectionTitle('Елегазовий вимикач 110 кВ'),
        _buildInputRow('ω', _w1, 't_B', _t1),
        _buildSectionTitle('ПЛ-110 кВ'),
        _buildInputRow('ω', _w2, 't_B', _t2),
        _buildSectionTitle('Трансформатор 110/10 кВ'),
        _buildInputRow('ω', _w3, 't_B', _t3),
        _buildSectionTitle('Ввідний вимикач 10 кВ'),
        _buildInputRow('ω', _w4, 't_B', _t4),
        _buildSectionTitle('Збірні шини 10 кВ'),
        _buildInputRow('ω', _w5, 't_B', _t5),
        const Divider(height: 32),
        _buildInputRow('k_p.max', _kpMax, 'ω секц.', _wSection),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: _calculate,
          icon: const Icon(Icons.calculate),
          label: const Text('Розрахувати надійність'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        if (_result.isNotEmpty) _buildResultCard(_result),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black54)),
    );
  }

  Widget _buildInputRow(String label1, TextEditingController ctrl1, String label2, TextEditingController ctrl2) {
    return Row(
      children: [
        Expanded(child: _buildTextField(label1, ctrl1)),
        const SizedBox(width: 16),
        Expanded(child: _buildTextField(label2, ctrl2)),
      ],
    );
  }
}

//  Завдання 2: Збитки 

class Task2Screen extends StatefulWidget {
  const Task2Screen({super.key});

  @override
  State<Task2Screen> createState() => _Task2ScreenState();
}

class _Task2ScreenState extends State<Task2Screen> {
  // Контролери з дефолтними значеннями з контрольного прикладу 3.2
  final _omega = TextEditingController(text: '0.01');
  final _tB = TextEditingController(text: '0.045'); 
  final _pm = TextEditingController(text: '5120');
  final _tm = TextEditingController(text: '6451');
  final _kp = TextEditingController(text: '0.004');
  final _zA = TextEditingController(text: '23.6');
  final _zP = TextEditingController(text: '17.6');

  String _result = '';

  void _calculate() {
    try {
      double omega = double.parse(_omega.text);
      double tB = double.parse(_tB.text);
      double pm = double.parse(_pm.text);
      double tm = double.parse(_tm.text);
      double kp = double.parse(_kp.text);
      double zA = double.parse(_zA.text);
      double zP = double.parse(_zP.text);

      double mwA = omega * tB * pm * tm;
      double mwP = kp * pm * tm;
      double totalZ = (zA * mwA) + (zP * mwP);

      setState(() {
        _result = '''
МАТЕМАТИЧНЕ СПОДІВАННЯ НЕДОВІДПУЩЕННЯ:
Аварійного: ${mwA.toStringAsFixed(1)} кВт·год
Планового: ${mwP.toStringAsFixed(1)} кВт·год

ЗБИТКИ ВІД ПЕРЕРВ:
M(З) = ${totalZ.toStringAsFixed(2)} грн.
''';
      });
    } catch (e) {
      setState(() => _result = 'Помилка введення даних. Перевірте формат чисел.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        const Text('Параметри трансформатора', style: TextStyle(fontWeight: FontWeight.w500, color: Colors.black54)),
        const SizedBox(height: 8),
        _buildInputRow('ω (відмов)', _omega, 't_b (відновл.)', _tB),
        const SizedBox(height: 12),
        _buildInputRow('P_м (навантаж.)', _pm, 'T_м (час)', _tm),
        const SizedBox(height: 12),
        _buildTextField('k_p (простій)', _kp),
        const Divider(height: 32),
        const Text('Питомі збитки (грн/кВт·год)', style: TextStyle(fontWeight: FontWeight.w500, color: Colors.black54)),
        const SizedBox(height: 8),
        _buildInputRow('Аварійні (З_а)', _zA, 'Планові (З_п)', _zP),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: _calculate,
          icon: const Icon(Icons.analytics_outlined),
          label: const Text('Розрахувати збитки'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        if (_result.isNotEmpty) _buildResultCard(_result),
      ],
    );
  }

  Widget _buildInputRow(String label1, TextEditingController ctrl1, String label2, TextEditingController ctrl2) {
    return Row(
      children: [
        Expanded(child: _buildTextField(label1, ctrl1)),
        const SizedBox(width: 16),
        Expanded(child: _buildTextField(label2, ctrl2)),
      ],
    );
  }
}

// Спільні UI елементи 

Widget _buildTextField(String label, TextEditingController controller) {
  return TextFormField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey.shade50,
    ),
  );
}

Widget _buildResultCard(String text) {
  return Container(
    margin: const EdgeInsets.only(top: 24),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.teal.shade50,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.teal.shade200),
    ),
    child: Text(
      text,
      style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.black87),
    ),
  );
}