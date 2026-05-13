import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/passbook_scanner/passbook_scanner_bloc.dart';
import '../../blocs/passbook_scanner/passbook_scanner_event.dart';
import '../../blocs/passbook_scanner/passbook_scanner_state.dart';
import '../../repositories/passbook_scanner_repository.dart';
import '../widgets/bank_result_widget.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/image_preview_widget.dart';
import '../widgets/loading_widget.dart';
import '../widgets/scan_action_button.dart';

class PassbookScannerScreen extends StatelessWidget {
  const PassbookScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PassbookScannerBloc(
        repository: context.read<PassbookScannerRepository>(),
      ),
      child: const PassbookScannerView(),
    );
  }
}

class PassbookScannerView extends StatelessWidget {
  const PassbookScannerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Passbook Scanner'),
        actions: [
          BlocBuilder<PassbookScannerBloc, PassbookScannerState>(
            builder: (context, state) {
              if (state is PassbookScannerSuccess || state is PassbookScannerError) {
                return IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Reset Scanner',
                  onPressed: () => context.read<PassbookScannerBloc>().add(ResetPassbookScanner()),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocConsumer<PassbookScannerBloc, PassbookScannerState>(
        listener: (context, state) {
          if (state is PassbookScannerError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is PassbookScannerLoading) {
            return const LoadingWidget();
          }

          if (state is PassbookScannerSuccess) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ImagePreviewWidget(imageFile: state.imageFile),
                  const SizedBox(height: 24),
                  BankResultWidget(details: state.bankDetails),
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
                    title: 'Scan Passbook Using Camera',
                    onTap: () => context.read<PassbookScannerBloc>().add(ScanPassbookFromCamera()),
                  ),
                  const SizedBox(height: 12),
                  ScanActionButton(
                    icon: Icons.refresh,
                    title: 'Reset Scanner',
                    isPrimary: false,
                    onTap: () => context.read<PassbookScannerBloc>().add(ResetPassbookScanner()),
                  ),
                ],
              ),
            );
          }

          if (state is PassbookScannerError) {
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
                    onTap: () => context.read<PassbookScannerBloc>().add(ScanPassbookFromCamera()),
                  ),
                  const SizedBox(height: 16),
                  ScanActionButton(
                    icon: Icons.refresh,
                    title: 'Reset Scanner',
                    isPrimary: false,
                    onTap: () => context.read<PassbookScannerBloc>().add(ResetPassbookScanner()),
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
                    title: 'Scan Passbook Using Camera',
                    onTap: () => context.read<PassbookScannerBloc>().add(ScanPassbookFromCamera()),
                  ),
                  const SizedBox(height: 16),
                  ScanActionButton(
                    icon: Icons.photo_library,
                    title: 'Pick Passbook Image From Gallery',
                    isPrimary: false,
                    onTap: () => context.read<PassbookScannerBloc>().add(ScanPassbookFromGallery()),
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
