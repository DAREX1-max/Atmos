import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/errors/weather_exception.dart';
import '../../core/theme/atmos_theme.dart';
import '../../state/weather_provider.dart';
import '../widgets/atmospheric_background.dart';

class ApiSetupScreen extends StatefulWidget {
  const ApiSetupScreen({super.key});

  @override
  State<ApiSetupScreen> createState() => _ApiSetupScreenState();
}

class _ApiSetupScreenState extends State<ApiSetupScreen> {
  final _controller = TextEditingController();
  bool _obscure = true;
  bool _saving = false;
  String? _statusMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    final stored = context.read<WeatherProvider>().storedApiKey;
    if (stored.isNotEmpty) {
      _controller.text = stored;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _verifyAndSave() async {
    setState(() {
      _saving = true;
      _statusMessage = null;
      _isError = false;
    });

    try {
      await context.read<WeatherProvider>().saveAndVerifyApiKey(
            _controller.text,
          );
      if (!mounted) return;
      setState(() {
        _saving = false;
        _statusMessage = 'API key verified and saved locally on this device.';
        _isError = false;
      });
    } on WeatherException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _statusMessage = e.message;
        _isError = true;
      });
    }
  }

  Future<void> _clearKey() async {
    _controller.clear();
    await context.read<WeatherProvider>().clearStoredApiKey();
    if (!mounted) return;
    setState(() {
      _statusMessage = 'Saved API key cleared from this device.';
      _isError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final colors = context.atmosColors;
    final textTheme = Theme.of(context).textTheme;

    final sourceLabel = provider.storedApiKey.isNotEmpty
        ? 'Configured on this device'
        : provider.isUsingEnvApiKey
            ? 'Configured via build environment (--dart-define)'
            : 'Not configured yet';

    return Scaffold(
      body: AtmosphericBackground(
        condition: provider.weather?.current.condition,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    Expanded(
                      child: Text(
                        'API Key & Setup',
                        style: textTheme.titleLarge,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: colors.cardSurface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: colors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                provider.hasApiKey
                                    ? Icons.verified_user_rounded
                                    : Icons.vpn_key_rounded,
                                color: colors.accent,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'OpenWeatherMap Status',
                                  style: textTheme.titleMedium,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(sourceLabel, style: textTheme.bodyLarge),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _controller,
                            obscureText: _obscure,
                            autocorrect: false,
                            enableSuggestions: false,
                            decoration: InputDecoration(
                              labelText: 'OpenWeatherMap API Key',
                              hintText: 'Paste 32-character API key',
                              suffixIcon: IconButton(
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                          ),
                          if (_statusMessage != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              _statusMessage!,
                              style: textTheme.bodyMedium?.copyWith(
                                color: _isError
                                    ? Theme.of(context).colorScheme.error
                                    : colors.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: _saving ? null : _verifyAndSave,
                                  icon: _saving
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.check_rounded),
                                  label: Text(
                                    _saving ? 'Verifying...' : 'Verify & Save',
                                  ),
                                ),
                              ),
                              if (provider.storedApiKey.isNotEmpty) ...[
                                const SizedBox(width: 10),
                                OutlinedButton(
                                  onPressed: _saving ? null : _clearKey,
                                  child: const Text('Clear'),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: colors.cardSurface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: colors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'HOW TO GET A FREE API KEY',
                            style: textTheme.labelMedium,
                          ),
                          const SizedBox(height: 12),
                          const _GuideStep(
                            number: '1',
                            text:
                                'Create a free account at openweathermap.org and confirm your email.',
                          ),
                          const _GuideStep(
                            number: '2',
                            text:
                                'Open "My API keys" in your OpenWeatherMap profile and copy your active key.',
                          ),
                          const _GuideStep(
                            number: '3',
                            text:
                                'Wait up to 10–15 minutes for a newly created key to activate on OpenWeatherMap.',
                          ),
                          const _GuideStep(
                            number: '4',
                            text:
                                'Paste the key above for standalone APK use, or build with --dart-define-from-file=.env.json.',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuideStep extends StatelessWidget {
  const _GuideStep({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.atmosColors;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.accent.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: textTheme.labelMedium?.copyWith(color: colors.accent),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
