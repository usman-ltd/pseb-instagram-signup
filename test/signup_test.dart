import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instagram_signup_demo/main.dart';

final viewport = GlobalKey();
const evidenceDir = String.fromEnvironment('EVIDENCE_DIR');
const evidenceSans = String.fromEnvironment('EVIDENCE_SANS');
const evidenceSerif = String.fromEnvironment('EVIDENCE_SERIF');
const evidenceIcons = String.fromEnvironment('EVIDENCE_ICONS');
Finder field(String id) => find.byKey(ValueKey(id));

Future<void> screenshot(WidgetTester tester, String name) async {
  if (evidenceDir.isEmpty) return;
  await tester.runAsync(() async {
    final boundary =
        viewport.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final screenshot = await boundary.toImage(pixelRatio: 2);
    final data = (await screenshot.toByteData(format: ui.ImageByteFormat.png))!;
    final file = File('$evidenceDir/$name.png');
    await file.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    screenshot.dispose();
  });
}

Future<void> loadFont(String name, String path) async {
  if (path.isEmpty) return;
  final data = await File(path).readAsBytes();
  final loader = FontLoader(name)
    ..addFont(Future.value(ByteData.sublistView(data)));
  await loader.load();
}

Future<void> enter(WidgetTester tester, String id, String value) async {
  await tester.ensureVisible(field(id));
  await tester.enterText(field(id), value);
}

Future<void> validForm(WidgetTester tester, String email) async {
  await enter(tester, 'email', email);
  await enter(tester, 'name', 'Amina Khan');
  await enter(tester, 'username', 'aminakhan');
  await enter(tester, 'password', 'DemoPass8');
  await enter(tester, 'confirm', 'DemoPass8');
}

Future<void> submit(WidgetTester tester) async {
  await tester.ensureVisible(field('submit'));
  await tester.tap(field('submit'));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await loadFont('Ahem', evidenceSans);
    await loadFont('Roboto', evidenceSans);
    await loadFont('serif', evidenceSerif);
    await loadFont('MaterialIcons', evidenceIcons);
  });

  Future<void> mount(
    WidgetTester tester, {
    Size size = const Size(430, 800),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      RepaintBoundary(key: viewport, child: const SignUpApp()),
    );
    await tester.pumpAndSettle();
  }

  test('duplicate checker trims spaces and ignores case', () {
    expect(isEmailAlreadyRegistered(' TEST@GMAIL.COM '), isTrue);
    expect(isEmailAlreadyRegistered('amina@example.com'), isFalse);
  });

  testWidgets('loads all five sign-up fields', (tester) async {
    await mount(tester);
    for (final id in ['email', 'name', 'username', 'password', 'confirm']) {
      expect(field(id), findsOneWidget);
    }
    expect(find.text('Instagram'), findsOneWidget);
    await screenshot(tester, '01-signup-screen');
  });

  testWidgets('shows inline feedback for bad values', (tester) async {
    await mount(tester);
    await enter(tester, 'email', 'not-an-email');
    await enter(tester, 'name', 'Al');
    await enter(tester, 'username', 'ab');
    await enter(tester, 'password', '123');
    await enter(tester, 'confirm', '456');
    await submit(tester);
    for (final msg in [
      'Enter a valid email address.',
      'Full name must be at least 3 characters.',
      'Username must be at least 3 characters.',
      'Use at least 8 characters.',
      'Passwords do not match.',
    ]) {
      expect(find.text(msg), findsOneWidget);
    }
    expect(find.byType(AlertDialog), findsNothing);
    await screenshot(tester, '02-inline-validation');
  });

  testWidgets('blank form cannot submit on a small phone', (tester) async {
    await mount(tester, size: const Size(320, 568));
    await submit(tester);
    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your full name.'), findsOneWidget);
    expect(find.text('Enter your username.'), findsOneWidget);
    expect(find.text('Enter a password.'), findsOneWidget);
    expect(find.text('Confirm your password.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('duplicate email blocks success and clears when edited', (
    tester,
  ) async {
    await mount(tester);
    await validForm(tester, 'test@gmail.com');
    await submit(tester);
    expect(find.text('User already exists'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    await screenshot(tester, '03-duplicate-email');
    await enter(tester, 'email', 'amina@example.com');
    await tester.pumpAndSettle();
    expect(find.text('User already exists'), findsNothing);
  });

  testWidgets('valid new email shows a dismissible success dialog', (
    tester,
  ) async {
    await mount(tester);
    await validForm(tester, 'amina@example.com');
    await submit(tester);
    expect(find.text('Account created'), findsOneWidget);
    expect(
      find.text('Your account has been created successfully.'),
      findsOneWidget,
    );
    await screenshot(tester, '04-success-dialog');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
