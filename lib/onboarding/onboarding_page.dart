import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    required this.initialApiBaseUrl,
    required this.onComplete,
  });

  final String initialApiBaseUrl;
  final Future<void> Function(String apiBaseUrl) onComplete;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  late final TextEditingController _apiBaseUrlController;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _apiBaseUrlController = TextEditingController(
      text: widget.initialApiBaseUrl,
    );
  }

  @override
  void dispose() {
    _apiBaseUrlController.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    final apiBaseUrl = _apiBaseUrlController.text.trim();
    if (apiBaseUrl.isEmpty || _saving) {
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      await widget.onComplete(apiBaseUrl);
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 28),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/branding/ling_icon.png',
                  width: 84,
                  height: 84,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Ling Agent',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              '先连接你的后端，然后就可以和绫聊天了。',
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppTheme.muted,
              ),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _apiBaseUrlController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: '服务器地址',
                hintText: 'http://192.168.0.177:8000',
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '手机真机调试时，请填写电脑在同一 Wi-Fi 下的局域网 IP，不要填 127.0.0.1。',
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: AppTheme.muted,
              ),
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _saving ? null : _complete,
              child: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('继续'),
            ),
          ],
        ),
      ),
    );
  }
}
