import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_client/api/api_config.dart';
import 'package:flutter_client/api/cloud_config.dart';

void main() {
  test('default backend points at the shipped tunnel', () {
    expect(
      CloudConfig.defaultApiBaseUrl,
      'https://perfect-dallas-venue-directed.trycloudflare.com',
    );
  });

  test('migrates old loopback and quick-tunnel defaults', () async {
    SharedPreferences.setMockInitialValues({
      'api.baseUrl': 'http://127.0.0.1:8000',
    });
    expect((await ApiConfig.load()).apiBaseUrl, CloudConfig.defaultApiBaseUrl);

    SharedPreferences.setMockInitialValues({
      'api.baseUrl': 'https://old-example.trycloudflare.com',
    });
    expect((await ApiConfig.load()).apiBaseUrl, CloudConfig.defaultApiBaseUrl);
  });

  test('keeps an explicitly saved custom backend', () async {
    SharedPreferences.setMockInitialValues({
      'api.baseUrl': 'https://api.example.com',
      'api.defaultUrlVersion': 2,
    });
    expect((await ApiConfig.load()).apiBaseUrl, 'https://api.example.com');
  });
}
