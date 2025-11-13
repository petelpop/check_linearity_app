// Aplikasi Flutter untuk mengecek apakah suatu transformasi vektor adalah
// transformasi linear atau tidak dengan menguji dua syarat utama:
// 1. T(u + v) = T(u) + T(v)
// 2. T(k·u) = k·T(u)

import 'package:flutter/material.dart';
import 'check_linearity.dart';
import 'dart:math';

void main() {
  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Check Linearity',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Cek Linearitas Transformasi'),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  /// Dimensi vektor yang dipilih (2, 3, atau 4)
  int _dimension = 2;
  
  /// Controller untuk input ekspresi matematika setiap komponen transformasi
  /// Contoh untuk dim=2: _customExpCtrls[0] untuk T1, _customExpCtrls[1] untuk T2
  late List<TextEditingController> _customExpCtrls;
  
  /// Teks hasil pengecekan linearitas (ditampilkan jika sukses)
  String _resultText = '';
  
  /// Teks pesan error (ditampilkan jika ada kesalahan)
  String _errorText = '';

  
  @override
  void initState() {
    super.initState();
    _createCustomControllers();
  }

  /// Membuat controller untuk setiap input ekspresi transformasi
  /// dengan nilai default berupa nama variabel (x, y, z, w)
  void _createCustomControllers() {
    _customExpCtrls = List.generate(_dimension, (i) {
      if (_dimension == 2) {
        return TextEditingController(text: i == 0 ? 'x' : 'y');
      } else if (_dimension == 3) {
        return TextEditingController(text: ['x', 'y', 'z'][i]);
      } else {
        return TextEditingController(text: ['x', 'y', 'z', 'w'][i]);
      }
    });
  }

  /// Membersihkan semua controller untuk mencegah memory leak
  void _disposeCustomControllers() {
    for (var c in _customExpCtrls) {
      c.dispose();
    }
  }

  @override
  void dispose() {
    _disposeCustomControllers();
    super.dispose();
  }

  /// Handler ketika user mengubah dimensi vektor
  /// Akan membuat ulang controller dengan jumlah sesuai dimensi baru
  void _onDimensionChanged(int? newDim) {
    if (newDim == null) return;
    setState(() {
      _disposeCustomControllers();
      _dimension = newDim;
      _createCustomControllers();
      _resultText = '';
      _errorText = '';
    });
  }

  // Parser matematika sederhana untuk mengevaluasi ekspresi user
  
  /// Mengevaluasi ekspresi matematika dengan mengganti variabel (x,y,z,w)
  /// dengan nilai dari vektor v
  /// 
  /// Contoh:
  /// - expr = "2*x + y", v = [1, 2] → hasil = 2*1 + 2 = 4
  /// - expr = "x*x", v = [3, 4] → hasil = 3*3 = 9
  double _evaluateExpression(String expr, Vector v) {
    String normalized = expr.trim().toLowerCase();
    
    // Mapping variabel ke nilai vektor
    Map<String, double> vars = {};
    if (_dimension >= 1) vars['x'] = v[0];
    if (_dimension >= 2) vars['y'] = v[1];
    if (_dimension >= 3) vars['z'] = v[2];
    if (_dimension >= 4) vars['w'] = v[3];
    
    // Ganti semua variabel dengan nilainya
    for (var entry in vars.entries) {
      normalized = normalized.replaceAll(entry.key, entry.value.toString());
    }
    
    // Evaluasi ekspresi matematika
    return _evalMath(normalized);
  }

  /// Evaluasi ekspresi matematika yang sudah tidak mengandung variabel
  /// Mendukung operator: +, -, *, /, ^, dan tanda kurung ()
  double _evalMath(String expr) {
    expr = expr.replaceAll(' ', '');
    
    // Handle pangkat (^) dengan regex
    if (expr.contains('^')) {
      final powerPattern = RegExp(r'(\d+\.?\d*)\^(\d+)');
      expr = expr.replaceAllMapped(powerPattern, (match) {
        double base = double.parse(match.group(1)!);
        int exp = int.parse(match.group(2)!);
        return (pow(base, exp)).toString();
      });
    }
    
    try {
      // Parse dengan recursive descent parser
      return _parseExpression(expr);
    } catch (e) {
      throw FormatException('Cannot evaluate expression: $expr');
    }
  }

  /// Entry point parser - mulai dari operator precedence terendah
  double _parseExpression(String expr) {
    return _parseAddSub(expr);
  }

  /// Parse operator penjumlahan dan pengurangan (precedence terendah)
  double _parseAddSub(String expr) {
    int level = 0;
    // Scan dari kanan ke kiri untuk right-associativity
    for (int i = expr.length - 1; i >= 0; i--) {
      if (expr[i] == ')') level++;
      if (expr[i] == '(') level--;
      if (level == 0) {
        if (expr[i] == '+') {
          return _parseAddSub(expr.substring(0, i)) + _parseMulDiv(expr.substring(i + 1));
        }
        if (expr[i] == '-' && i > 0) {
          return _parseAddSub(expr.substring(0, i)) - _parseMulDiv(expr.substring(i + 1));
        }
      }
    }
    return _parseMulDiv(expr);
  }

  /// Parse operator perkalian dan pembagian
  double _parseMulDiv(String expr) {
    int level = 0;
    for (int i = expr.length - 1; i >= 0; i--) {
      if (expr[i] == ')') level++;
      if (expr[i] == '(') level--;
      if (level == 0) {
        if (expr[i] == '*') {
          return _parseMulDiv(expr.substring(0, i)) * _parsePower(expr.substring(i + 1));
        }
        if (expr[i] == '/') {
          return _parseMulDiv(expr.substring(0, i)) / _parsePower(expr.substring(i + 1));
        }
      }
    }
    return _parsePower(expr);
  }

  /// Parse operator pangkat
  double _parsePower(String expr) {
    int level = 0;
    for (int i = expr.length - 1; i >= 0; i--) {
      if (expr[i] == ')') level++;
      if (expr[i] == '(') level--;
      if (level == 0 && expr[i] == '^') {
        return pow(_parseUnary(expr.substring(0, i)), _parsePower(expr.substring(i + 1))).toDouble();
      }
    }
    return _parseUnary(expr);
  }

  /// Parse operator tanda negatif dan tanda kurung
  double _parseUnary(String expr) {
    if (expr.startsWith('-')) {
      return -_parseUnary(expr.substring(1));
    }
    if (expr.startsWith('(') && expr.endsWith(')')) {
      return _parseExpression(expr.substring(1, expr.length - 1));
    }
    return double.parse(expr);
  }

  
  /// Membangun fungsi transformasi dari ekspresi yang diinput user
  /// 
  /// Return: Fungsi yang menerima Vector dan mengembalikan Vector hasil transformasi
  /// Contoh: jika user input T1="2*x", T2="y", maka fungsi akan return T([x,y]) = [2*x, y]
  Transformation _buildTransformation() {
    return (Vector v) {
      Vector result = [];
      for (int i = 0; i < _dimension; i++) {
        String expr = _customExpCtrls[i].text.trim();
        // Validasi sudah dilakukan di _checkLinearityPressed, jadi expr pasti tidak kosong
        result.add(_evaluateExpression(expr, v));
      }
      return result;
    };
  }

  
  /// Handler untuk tombol "Cek Linearitas"
  /// 
  /// Alur:
  /// 1. Reset pesan error dan hasil
  /// 2. Validasi input (tidak boleh ada yang kosong)
  /// 3. Build fungsi transformasi dari ekspresi user
  /// 4. Panggil checkLinearity() untuk menguji 2 aksioma
  /// 5. Tampilkan hasil atau error
  void _checkLinearityPressed() {
    setState(() {
      _errorText = '';
      _resultText = '';
    });

    // Validasi: cek apakah ada ekspresi yang kosong
    bool hasEmpty = false;
    for (int i = 0; i < _dimension; i++) {
      if (_customExpCtrls[i].text.trim().isEmpty) {
        hasEmpty = true;
        break;
      }
    }

    if (hasEmpty) {
      setState(() {
        _errorText = 'Semua ekspresi harus diisi! Tidak boleh ada yang kosong.';
      });
      return;
    }

    try {
      // Build fungsi transformasi dari input user
      Transformation T_func = _buildTransformation();
      
      // Cek linearitas dengan menguji 2 syarat transformasi linear
      bool isLinear = checkLinearity(T_func, _dimension);

      setState(() {
        _resultText = isLinear
            ? '✓ Linear: fungsi memenuhi aksioma linearitas'
            : '✗ Tidak linear: fungsi tidak memenuhi aksioma linearitas';
      });
    } catch (e) {
      setState(() {
        _errorText = 'Error: ${e.toString()}';
      });
    }
  }

  
  /// Membangun widget input untuk setiap komponen transformasi
  /// 
  /// Return: List widget Row yang berisi label (T1=, T2=, dst) dan TextField
  /// untuk input ekspresi matematika
  List<Widget> _buildCustomExpressionInputs() {
    List<Widget> widgets = [];
    List<String> varNames = _dimension == 2 
        ? ['x', 'y'] 
        : _dimension == 3 
            ? ['x', 'y', 'z'] 
            : ['x', 'y', 'z', 'w'];
    
    for (int i = 0; i < _dimension; i++) {
      widgets.add(
        Row(
          children: [
            SizedBox(
              width: 50,
              child: Text(
                'T${i + 1} =',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: TextField(
                controller: _customExpCtrls[i],
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  hintText: 'Contoh: 2*${varNames[i]}',
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
            ),
          ],
        ),
      );
      if (i < _dimension - 1) widgets.add(const SizedBox(height: 10));
    }
    
    return widgets;
  }

  
  /// Membangun tampilan utama aplikasi
  /// 
  /// Layout:
  /// 1. Dropdown pilihan dimensi (2, 3, atau 4)
  /// 2. Input ekspresi untuk setiap komponen transformasi
  /// 3. Tombol "Cek Linearitas"
  /// 4. Area hasil/error
  /// 5. Info box cara kerja
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pilih dimensi vektor (2, 3, atau 4):', 
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButton<int>(
              value: _dimension,
              items: const [2, 3, 4]
                  .map((d) => DropdownMenuItem(value: d, child: Text('$d')))
                  .toList(),
              onChanged: _onDimensionChanged,
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              'Masukkan ekspresi untuk setiap komponen output:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              'Gunakan variabel: ${_dimension == 2 ? 'x, y' : _dimension == 3 ? 'x, y, z' : 'x, y, z, w'}',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 12),
            ..._buildCustomExpressionInputs(),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _checkLinearityPressed,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Cek Linearitas'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
            const SizedBox(height: 16),
            if (_errorText.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade300),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_errorText, style: const TextStyle(color: Colors.red))),
                  ],
                ),
              ),
            if (_resultText.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _resultText.startsWith('✓') ? Colors.green.shade50 : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _resultText.startsWith('✓') ? Colors.green.shade300 : Colors.orange.shade300,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _resultText.startsWith('✓') ? Icons.check_circle : Icons.cancel,
                      color: _resultText.startsWith('✓') ? Colors.green : Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _resultText,
                        style: TextStyle(
                          color: _resultText.startsWith('✓') ? Colors.green.shade900 : Colors.orange.shade900,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ℹ️ Cara kerja:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '• Aplikasi menguji transformasi dengan vektor sample dari check_linearity.dart',
                    style: TextStyle(fontSize: 12),
                  ),
                  Text(
                    '• Linear jika: T(u+v) = T(u)+T(v) DAN T(k·u) = k·T(u)',
                    style: TextStyle(fontSize: 12),
                  ),
                  Text(
                    '• Transformasi dengan offset/bias TIDAK linear',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
