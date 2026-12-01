import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/config/supabase_config.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/screens/about_screen.dart';

void main() {
  group('SupabaseConfig', () {
    test('returns false when URL or anon key is empty', () {
      expect(
        SupabaseConfig.isConfigured(supabaseUrl: '', supabaseAnonKey: ''),
        isFalse,
      );
      expect(
        SupabaseConfig.isConfigured(
          supabaseUrl: 'https://contoh-project.supabase.co',
          supabaseAnonKey: '   ',
        ),
        isFalse,
      );
      expect(
        SupabaseConfig.isConfigured(
          supabaseUrl: '',
          supabaseAnonKey: 'contoh-anon-key-palsu',
        ),
        isFalse,
      );
    });

    test('returns true when both URL and anon key are provided', () {
      expect(
        SupabaseConfig.isConfigured(
          supabaseUrl: 'https://contoh-project.supabase.co',
          supabaseAnonKey: 'contoh-anon-key-palsu',
        ),
        isTrue,
      );
    });
  });

  testWidgets('HomeScreen displays title and navigates to AboutScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KosFinderApp());

    expect(find.text('KosFinder'), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsOneWidget);

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();

    expect(find.byType(AboutScreen), findsOneWidget);
    expect(find.text('Tentang Aplikasi'), findsOneWidget);
    expect(
      find.text('2415051076 - I Kadek Agus Dwi Adnyana'),
      findsOneWidget,
    );
  });
}
