import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              // Logo
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Colors.orange, Colors.pink],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.orange.withValues(alpha: 0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text('ক', style: TextStyle(fontSize: 44, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
              const SizedBox(height: 8),
              const Text('হাতের লেখা', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('Bangla Alphabet Learning App', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Credits', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 16),
              _CreditRow(title: 'Voice (AI)', detail: 'ElevenLabs', url: 'https://elevenlabs.io'),
              const SizedBox(height: 12),
              _CreditRow(title: 'Research', detail: 'Google Translate', url: 'https://translate.google.com'),
              const SizedBox(height: 12),
              _CreditRow(title: 'AI Assistant', detail: 'Anthropic Claude', url: 'https://anthropic.com'),
              const SizedBox(height: 12),
              _CreditRow(title: 'Images', detail: 'Wikimedia Commons (CC)', url: 'https://commons.wikimedia.org'),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                'Made with ❤️ for everyone who loves Bangla language.',
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreditRow extends StatelessWidget {
  final String title;
  final String detail;
  final String url;

  const _CreditRow({required this.title, required this.detail, required this.url});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
        GestureDetector(
          onTap: () => launchUrl(Uri.parse(url)),
          child: Text(detail, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange)),
        ),
      ],
    );
  }
}
