import 'package:clips_tack/app/app.dart';
import 'package:clips_tack/core/error/failure.dart';
import 'package:clips_tack/core/di/injection.dart';
import 'package:clips_tack/core/typedef/typedef.dart';
import 'package:clips_tack/features/auth/domain/entities/user_entity.dart';
import 'package:clips_tack/features/auth/domain/repositories/auth_repository.dart';
import 'package:clips_tack/features/clipboard/domain/entities/clipboard_item.dart';
import 'package:clips_tack/features/clipboard/domain/repositories/clipboard_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() async {
    await getIt.reset();
    await configureDependencies();
    await getIt.unregister<AuthRepository>();
    getIt
      ..unregister<ClipboardRepository>()
      ..registerLazySingleton<AuthRepository>(_FakeAuthRepository.new)
      ..registerLazySingleton<ClipboardRepository>(
        _FakeClipboardRepository.new,
      );
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('renders ClipStack home chrome', (WidgetTester tester) async {
    await tester.pumpWidget(const ClipStackApp());
    await tester.pumpAndSettle();

    expect(find.text('ClipStack'), findsOneWidget);
    expect(find.text('Search clipboard...'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.byIcon(Icons.content_paste_rounded), findsOneWidget);
  });

  testWidgets('imports Android shares at launch and while running', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    const channel = MethodChannel('clips_tack/mobile_shortcuts');
    const codec = StandardMethodCodec();
    final messenger = tester.binding.defaultBinaryMessenger;
    final pending = ['Cold start share'];
    final confirmed = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'peekSharedText':
          return pending.isEmpty ? null : pending.first;
        case 'finishSharedText':
          expect(call.arguments['saved'], isTrue);
          confirmed.add(pending.removeAt(0));
      }
      return null;
    });

    await tester.pumpWidget(const ClipStackApp());
    await tester.pumpAndSettle();
    expect(find.text('Cold start share'), findsOneWidget);
    expect(confirmed, ['Cold start share']);

    pending.add('Warm share');
    await messenger.handlePlatformMessage(
      channel.name,
      codec.encodeMethodCall(const MethodCall('onSharedTextAvailable')),
      null,
    );
    await tester.pumpAndSettle();
    expect(find.text('Warm share'), findsOneWidget);
    expect(confirmed, ['Cold start share', 'Warm share']);

    await tester.pumpWidget(const SizedBox.shrink());
    messenger.setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
  });
}

class _FakeAuthRepository implements AuthRepository {
  static const _user = UserEntity(id: 'test-user', email: 'test@gmail.com');

  @override
  DataState<bool> isLoggedIn() async => const Right<Failure, bool>(true);

  @override
  DataState<UserEntity?> currentUser() async {
    return const Right<Failure, UserEntity?>(_user);
  }

  @override
  DataState<UserEntity> login(String email, String password) async {
    return const Right<Failure, UserEntity>(_user);
  }

  @override
  DataState<UserEntity> loginWithGoogle() async {
    return const Right<Failure, UserEntity>(_user);
  }

  @override
  DataState<void> logout() async => const Right<Failure, void>(null);

  @override
  DataState<UserEntity> register(
    String email,
    String password, {
    String? name,
    String? avatarUrl,
    String? username,
  }) async {
    return const Right<Failure, UserEntity>(_user);
  }
}

class _FakeClipboardRepository implements ClipboardRepository {
  @override
  Future<String?> readClipboardText() async => null;

  @override
  Future<void> writeClipboardText(String text) async {}

  @override
  Future<List<ClipboardItem>> loadItems() async => <ClipboardItem>[];

  @override
  Future<void> saveItems(List<ClipboardItem> items) async {}
}
