import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'repositories/card_scanner_repository.dart';
import 'repositories/passbook_scanner_repository.dart';
import 'services/image_picker_service.dart';
import 'services/ocr_service.dart';
import 'ui/screens/home_screen.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final ImagePickerService _imagePickerService;
  late final OcrService _ocrService;
  late final CardScannerRepository _cardScannerRepository;
  late final PassbookScannerRepository _passbookScannerRepository;

  @override
  void initState() {
    super.initState();
    _imagePickerService = ImagePickerService();
    _ocrService = OcrService();
    _cardScannerRepository = CardScannerRepository(
      imagePickerService: _imagePickerService,
      ocrService: _ocrService,
    );
    _passbookScannerRepository = PassbookScannerRepository(
      imagePickerService: _imagePickerService,
      ocrService: _ocrService,
    );
  }

  @override
  void dispose() {
    _ocrService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: _cardScannerRepository),
        RepositoryProvider.value(value: _passbookScannerRepository),
      ],
      child: MaterialApp(
        title: 'OCR Scanner',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.blue,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
