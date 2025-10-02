import 'package:flutter/material.dart';
import 'services/stamps_service.dart';
import 'services/visage_service.dart';
import 'models/stamps_result.dart';
import 'models/visage_result.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Visage & Stamps Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Visage & Stamps Demo'),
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
  String _resultMessage = 'Presiona un botón para comenzar';
  bool _isLoading = false;

  Future<void> _startStampsCapture() async {
    setState(() {
      _isLoading = true;
      _resultMessage = 'Iniciando captura de documentos...';
    });

    try {
      final result = await StampsService.startStampsCapture(documentType: 1);
      final stampsResult = StampsResult.fromMap(result);

      setState(() {
        _isLoading = false;
        _resultMessage = 'Stamps capturado exitosamente!\n\n'
            'Tipo: ${stampsResult.typeProcess}\n'
            'Frontal: ${stampsResult.frontCropUri ?? 'N/A'}\n'
            'Reverso: ${stampsResult.backCropUri ?? 'N/A'}';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _resultMessage = 'Error en Stamps: $e';
      });
    }
  }

  Future<void> _startVisageDetection() async {
    setState(() {
      _isLoading = true;
      _resultMessage = 'Iniciando detección facial...';
    });

    try {
      final result = await VisageService.startVisageDetection();
      final visageResult = VisageResult.fromMap(result);

      setState(() {
        _isLoading = false;
        _resultMessage = 'Visage completado exitosamente!\n\n'
            'Tipo: ${visageResult.typeProcess}\n'
            'Video: ${visageResult.videoUri ?? 'N/A'}';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _resultMessage = 'Error en Visage: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text(
                'Demo de Visage y Stamps SDK',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),

              if (_isLoading)
                const CircularProgressIndicator()
              else
                Text(
                  _resultMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14),
                ),

              const SizedBox(height: 50),

              ElevatedButton.icon(
                onPressed: _isLoading ? null : _startStampsCapture,
                icon: const Icon(Icons.document_scanner),
                label: const Text('Capturar Documento (Stamps)'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: _isLoading ? null : _startVisageDetection,
                icon: const Icon(Icons.face),
                label: const Text('Detección Facial (Visage)'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
