import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

import '../../../core/settings/settings_controller.dart';
import '../../../core/theme/app_theme.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _apiKeyCtrl = TextEditingController();
  final _endpointCtrl = TextEditingController();
  bool _isTesting = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Inisialisasi text controller dengan data dari provider setelah frame pertama
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(settingsProvider);
      if (state.customApiKey != null) _apiKeyCtrl.text = state.customApiKey!;
      if (state.customEndpoint != null) _endpointCtrl.text = state.customEndpoint!;
    });
  }

  @override
  void dispose() {
    _apiKeyCtrl.dispose();
    _endpointCtrl.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    final apiKey = _apiKeyCtrl.text.trim();
    final endpoint = _endpointCtrl.text.trim();
    
    if (apiKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('API Key tidak boleh kosong')),
      );
      return;
    }

    setState(() => _isTesting = true);

    try {
      final url = endpoint.isNotEmpty 
          ? endpoint 
          : 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey';

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [{"parts": [{"text": "Hello"}]}],
          "generationConfig": {"maxOutputTokens": 10}
        }),
      );

      if (mounted) {
        if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Koneksi API berhasil!'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Koneksi gagal: ${response.statusCode} - ${response.body}'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Terjadi kesalahan: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isTesting = false);
    }
  }

  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);
    await ref.read(settingsProvider.notifier).saveSettings(
      apiKey: _apiKeyCtrl.text.trim(),
      endpoint: _endpointCtrl.text.trim(),
    );
    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengaturan berhasil disimpan')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan AI'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Konfigurasi Kustom AI',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Gunakan kunci API atau penyedia layanan (provider) pilihanmu. Kosongkan untuk menggunakan bawaan Lingo Chat.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          
          TextField(
            controller: _apiKeyCtrl,
            decoration: const InputDecoration(
              labelText: 'Custom API Key (Gemini)',
              hintText: 'AIzaSy...',
              prefixIcon: Icon(Icons.key),
            ),
            obscureText: true,
          ),
          const SizedBox(height: 16),
          
          TextField(
            controller: _endpointCtrl,
            decoration: const InputDecoration(
              labelText: 'Custom Endpoint URL (Opsional)',
              hintText: 'https://...',
              prefixIcon: Icon(Icons.link),
            ),
          ),
          const SizedBox(height: 32),
          
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isTesting ? null : _testConnection,
                  icon: _isTesting 
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.wifi_tethering),
                  label: const Text('Test Koneksi API'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _saveSettings,
                  icon: _isSaving
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.save),
                  label: const Text('Simpan Pengaturan'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
