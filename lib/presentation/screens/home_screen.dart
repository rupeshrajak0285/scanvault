import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';

import '../../core/constants/scanner_type.dart';
import '../../dependency_injection/injection.dart';
import '../bloc/scanner_bloc.dart';
import '../bloc/scanner_state.dart';
import '../viewmodels/scanner_view_model.dart';
import '../widgets/image_preview.dart';
import '../widgets/result_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scannerBloc = context.read<ScannerBloc>();
    final viewModel = locator<ScannerViewModel>(param1: scannerBloc);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ScanVault'),
        actions: [
          IconButton(
            tooltip: 'Reset scan',
            onPressed: viewModel.reset,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<ScannerBloc, ScannerState>(
          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ImagePreview(imageFile: state.imageFile),
                const SizedBox(height: 16),
                _ScanActions(viewModel: viewModel),
                const SizedBox(height: 16),
                const _ScanTipsCard(),
                const SizedBox(height: 16),
                _ResultSection(state: state),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ScanActions extends StatelessWidget {
  const _ScanActions({required this.viewModel});

  final ScannerViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => viewModel.scanFromCamera(ScannerType.card),
                icon: const Icon(Icons.credit_card),
                label: const Text('Scan Card'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => viewModel.scanFromCamera(ScannerType.passbook),
                icon: const Icon(Icons.account_balance),
                label: const Text('Scan Passbook'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => viewModel.scanFromGallery(ScannerType.passbook),
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('Upload Bank Document'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => viewModel.scanFromGallery(ScannerType.card),
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: const Text('Upload Card Image'),
        ),
      ],
    );
  }
}

class _ScanTipsCard extends StatelessWidget {
  const _ScanTipsCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.lightbulb_outline,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Keep the document flat, fill most of the frame, avoid glare, and retake if text looks blurry.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultSection extends StatelessWidget {
  const _ResultSection({required this.state});

  final ScannerState state;

  @override
  Widget build(BuildContext context) {
    if (state is ScannerInitial) {
      return const _StatusCard(
        icon: Icons.document_scanner_outlined,
        title: 'Ready to scan',
        message:
            'Use the camera for cards and passbooks, or upload a bank document.',
      );
    }

    if (state is ScannerLoading) {
      return const _StatusCard(
        icon: Icons.search,
        title: 'Reading image',
        message: 'Extracting text and parsing structured details.',
        showProgress: true,
      );
    }

    if (state is ScannerFailure) {
      final failure = state as ScannerFailure;
      return _StatusCard(
        icon: Icons.error_outline,
        title: 'Scan issue',
        message: failure.message,
        rawText: failure.rawText,
      );
    }

    if (state is CardScanSuccess) {
      final success = state as CardScanSuccess;
      return _ResultCard(
        title: 'Card Details',
        rawText: success.rawText,
        copyText:
            'Card Number: ${success.details.maskedCardNumber}\nExpiry Date: ${success.details.expiryDate}\nHolder Name: ${success.details.cardHolderName}',
        children: [
          ResultTile(
            label: 'Card Number',
            value: success.details.maskedCardNumber,
          ),
          ResultTile(label: 'Expiry Date', value: success.details.expiryDate),
          ResultTile(
            label: 'Holder Name',
            value: success.details.cardHolderName,
          ),
        ],
      );
    }

    if (state is PassbookScanSuccess) {
      final success = state as PassbookScanSuccess;
      return _ResultCard(
        title: 'Bank Details',
        rawText: success.rawText,
        copyText:
            'Holder Name: ${success.details.accountHolderName}\nAccount No.: ${success.details.accountNumber}\nIFSC Code: ${success.details.ifscCode}',
        children: [
          ResultTile(
            label: 'Holder Name',
            value: success.details.accountHolderName,
          ),
          ResultTile(
            label: 'Account No.',
            value: success.details.accountNumber,
          ),
          ResultTile(label: 'IFSC Code', value: success.details.ifscCode),
        ],
      );
    }

    return const SizedBox.shrink();
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.title,
    required this.children,
    required this.rawText,
    required this.copyText,
  });

  final String title;
  final List<Widget> children;
  final String rawText;
  final String copyText;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            ...children,
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: copyText));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Extracted data copied')),
                );
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copy Extracted Data'),
            ),
            if (rawText.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              _RawOcrText(rawText: rawText),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.icon,
    required this.title,
    required this.message,
    this.showProgress = false,
    this.rawText = '',
  });

  final IconData icon;
  final String title;
  final String message;
  final bool showProgress;
  final String rawText;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(height: 10),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(message),
            if (showProgress) ...[
              const SizedBox(height: 14),
              const LinearProgressIndicator(),
            ],
            if (rawText.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              _RawOcrText(rawText: rawText),
            ],
          ],
        ),
      ),
    );
  }
}

class _RawOcrText extends StatelessWidget {
  const _RawOcrText({required this.rawText});

  final String rawText;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.zero,
      title: const Text('Raw OCR Text'),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: SelectableText(
            rawText,
            style: const TextStyle(fontFamily: 'monospace'),
          ),
        ),
      ],
    );
  }
}
