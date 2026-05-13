import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/card_scanner/card_scanner_bloc.dart';
import '../../blocs/card_scanner/card_scanner_event.dart';
import '../../blocs/card_scanner/card_scanner_state.dart';
import '../../repositories/card_scanner_repository.dart';
import '../widgets/card_result_widget.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/image_preview_widget.dart';
import '../widgets/loading_widget.dart';
import '../widgets/scan_action_button.dart';

class CardScannerScreen extends StatelessWidget {
  const CardScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CardScannerBloc(
        repository: context.read<CardScannerRepository>(),
      ),
      child: const CardScannerView(),
    );
  }
}

class CardScannerView extends StatelessWidget {
  const CardScannerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Card Scanner'),
        actions: [
          BlocBuilder<CardScannerBloc, CardScannerState>(
            builder: (context, state) {
              if (state is CardScannerSuccess || state is CardScannerError) {
                return IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Reset Scanner',
                  onPressed: () => context.read<CardScannerBloc>().add(ResetCardScanner()),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocConsumer<CardScannerBloc, CardScannerState>(
        listener: (context, state) {
          if (state is CardScannerError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is CardScannerLoading) {
            return const LoadingWidget();
          }

          if (state is CardScannerSuccess) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ImagePreviewWidget(imageFile: state.imageFile),
                  const SizedBox(height: 24),
                  CardResultWidget(details: state.cardDetails),
                  const SizedBox(height: 16),
                  ExpansionTile(
                    title: const Text('View Raw OCR Text'),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          state.rawText,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontFamily: 'monospace',
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  ScanActionButton(
                    icon: Icons.camera_alt,
                    title: 'Scan Card Using Camera',
                    onTap: () => context.read<CardScannerBloc>().add(ScanCardFromCamera()),
                  ),
                  const SizedBox(height: 12),
                  ScanActionButton(
                    icon: Icons.refresh,
                    title: 'Reset Scanner',
                    isPrimary: false,
                    onTap: () => context.read<CardScannerBloc>().add(ResetCardScanner()),
                  ),
                ],
              ),
            );
          }

          if (state is CardScannerError) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ImagePreviewWidget(imageFile: state.imageFile),
                  const SizedBox(height: 24),
                  ErrorStateWidget(message: state.message),
                  const SizedBox(height: 32),
                  ScanActionButton(
                    icon: Icons.camera_alt,
                    title: 'Try Again with Camera',
                    onTap: () => context.read<CardScannerBloc>().add(ScanCardFromCamera()),
                  ),
                  const SizedBox(height: 16),
                  ScanActionButton(
                    icon: Icons.refresh,
                    title: 'Reset Scanner',
                    isPrimary: false,
                    onTap: () => context.read<CardScannerBloc>().add(ResetCardScanner()),
                  ),
                ],
              ),
            );
          }

          // Initial state
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const ImagePreviewWidget(),
                  const SizedBox(height: 32),
                  ScanActionButton(
                    icon: Icons.camera_alt,
                    title: 'Scan Card Using Camera',
                    onTap: () => context.read<CardScannerBloc>().add(ScanCardFromCamera()),
                  ),
                  const SizedBox(height: 16),
                  ScanActionButton(
                    icon: Icons.photo_library,
                    title: 'Pick Card Image From Gallery',
                    isPrimary: false,
                    onTap: () => context.read<CardScannerBloc>().add(ScanCardFromGallery()),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
