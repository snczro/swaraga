import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CreditLine extends StatelessWidget {
  const CreditLine({super.key, required this.data, this.label = 'Foto'});

  final Map<String, dynamic> data;
  final String label;

  @override
  Widget build(BuildContext context) {
    String read(String key) => (data[key] ?? '').toString().trim();

    final author = read('credit_author');
    final license = read('credit_license');
    final source = read('credit_source_url');

    if (author.isEmpty && license.isEmpty && source.isEmpty) {
      return const SizedBox.shrink();
    }

    final text = [
      '$label: ${author.isEmpty ? 'Wikimedia Commons' : author}',
      if (license.isNotEmpty) license,
      if (author.isNotEmpty) 'Wikimedia Commons',
    ].join(' · ');

    return InkWell(
      onTap: source.isEmpty
          ? null
          : () => launchUrl(
                Uri.parse(source),
                mode: LaunchMode.externalApplication,
              ),
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(
          text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            color: Colors.black54,
            decoration: source.isEmpty ? null : TextDecoration.underline,
          ),
        ),
      ),
    );
  }
}