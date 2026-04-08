import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class BusinessQrScreen extends StatelessWidget {
  final String businessName;
  final String businessCode;

  const BusinessQrScreen({
    super.key,
    required this.businessName,
    required this.businessCode,
  });

  @override
  Widget build(BuildContext context) {
    final qrData = 'lookapppro://business/$businessCode';

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR del negocio'),
        centerTitle: true,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            businessName,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text('Código: $businessCode'),
          const SizedBox(height: 30),
          Center(
            child: QrImageView(
              data: qrData,
              size: 220,
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              qrData,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }
}
