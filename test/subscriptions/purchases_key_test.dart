import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:slapp/features/subscriptions/services/purchases_config.dart';

/// A test key copied out of the example config closed a shipped app
/// (Trinkets, 2026-11-04: RevenueCat's "Wrong API Key" dialog on launch).
void main() {
  test('the example config carries no RevenueCat key to copy', () {
    final config = jsonDecode(
      File('assets/config.example.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    for (final entry in config.entries) {
      if (entry.key.startsWith('REVENUECAT')) {
        expect(entry.value, isEmpty, reason: '${entry.key} must be blank');
      }
    }
  });

  test('a test key is recognised', () {
    expect(isTestPurchasesKey('test_abc'), isTrue);
    expect(isTestPurchasesKey('goog_abc'), isFalse);
    expect(isTestPurchasesKey(''), isFalse);
  });
}
