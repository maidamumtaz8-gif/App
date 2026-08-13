import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/certificate_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class VerificationResultScreen extends StatelessWidget {
  final CertificateModel certificate;
  const VerificationResultScreen({super.key, required this.certificate});

  @override
  Widget build(BuildContext context) {
    final valid = certificate.status == CertificateStatus.valid;
    final color = valid ? AppColors.valid : AppColors.invalid;

    return Scaffold(
      appBar: AppBar(leading: const BackButton()),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    child: Icon(
                      valid ? Icons.check_rounded : Icons.close_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    valid ? 'Certificate is Valid' : 'Certificate is Invalid',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold, color: color),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    valid
                        ? 'This certificate is authentic and verified.'
                        : 'This certificate could not be verified.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textGrey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _row('Certificate ID', certificate.certificateId),
                  if (valid) ...[
                    const Divider(height: 24),
                    _row('Holder Name', certificate.holderName),
                    const Divider(height: 24),
                    _row('Course', certificate.course),
                    const Divider(height: 24),
                    _row('Issue Date', certificate.issueDate),
                  ] else ...[
                    const Divider(height: 24),
                    _row('Reason', certificate.reason),
                  ],
                ],
              ),
            ),
            const Spacer(),
            PrimaryButton(
              label: valid
                  ? (certificate.fileUrl != null
                      ? 'View Certificate'
                      : 'Done')
                  : 'Try Again',
              color: valid ? AppColors.offer : AppColors.rejected,
              onPressed: () async {
                if (!valid) {
                  Navigator.pop(context);
                  return;
                }
                final url = certificate.fileUrl;
                if (url == null) {
                  Navigator.pop(context);
                  return;
                }
                final uri = Uri.parse(url);
                final opened =
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                if (!opened && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Could not open the certificate file.')));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textGrey)),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
