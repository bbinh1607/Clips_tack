import 'package:clips_tack/app/app.dart';
import 'package:clips_tack/core/error/failure.dart';
import 'package:clips_tack/core/di/injection.dart';
import 'package:clips_tack/core/typedef/typedef.dart';
import 'package:clips_tack/features/auth/domain/entities/user_entity.dart';
import 'package:clips_tack/features/auth/domain/repositories/auth_repository.dart';
import 'package:clips_tack/features/clipboard/domain/entities/clipboard_item.dart';
import 'package:clips_tack/features/clipboard/domain/repositories/clipboard_repository.dart';
import 'package:clips_tack/features/clipboard/presentation/bloc/clipboard_bloc.dart';
import 'package:clips_tack/features/clipboard/presentation/screen/clipboard_list_screen.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

  testWidgets('combines folder and tag filters and can clear them', (
    tester,
  ) async {
    final repository = getIt<ClipboardRepository>() as _FakeClipboardRepository;
    final timestamp = DateTime(2024);
    repository.items = [
      ClipboardItem(
        id: 'meeting',
        content: 'Meeting notes',
        createdAt: timestamp,
        folder: 'Work',
        tags: const ['project'],
      ),
      ClipboardItem(
        id: 'timesheet',
        content: 'Timesheet details',
        createdAt: timestamp,
        folder: 'work',
      ),
      ClipboardItem(
        id: 'supplies',
        content: 'Shopping list',
        createdAt: timestamp,
        folder: 'Home',
        tags: const ['Project'],
      ),
    ];

    await tester.pumpWidget(const ClipStackApp());
    await tester.pumpAndSettle();
    expect(find.text('Meeting notes'), findsOneWidget);
    expect(find.text('Shopping list'), findsOneWidget);

    await tester.tap(find.byTooltip('Filters'));
    await tester.pumpAndSettle();
    final dropdowns = find.byType(DropdownButton<String>);
    await tester.tap(dropdowns.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Work').last);
    await tester.pumpAndSettle();
    await tester.tap(dropdowns.last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.textContaining(RegExp(r'^project$', caseSensitive: false)).last,
    );
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Meeting notes'), findsOneWidget);
    expect(find.text('Timesheet details'), findsNothing);
    expect(find.text('Shopping list'), findsNothing);

    final bloc = tester
        .element(find.byType(ClipboardListScreen))
        .read<ClipboardBloc>();
    await tester.tap(find.byType(SearchBar));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, 'notes');
    await tester.pumpAndSettle();
    expect(find.text('Meeting notes'), findsOneWidget);
    expect(find.text('Shopping list'), findsNothing);

    expect(
      await bloc.addClip('Release notes', folder: 'work', tags: ['PROJECT']),
      isTrue,
    );
    await tester.pumpAndSettle();
    expect(find.text('Release notes'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Filters active'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Filters'), findsOneWidget);
    expect(
      bloc.state.visibleItems(pinnedOnly: false).map((item) => item.content),
      unorderedEquals([
        'Meeting notes',
        'Timesheet details',
        'Shopping list',
        'Release notes',
      ]),
    );
  });

  testWidgets('undo is available after deleting from clip details', (
    tester,
  ) async {
    final repository = getIt<ClipboardRepository>() as _FakeClipboardRepository;
    final item = ClipboardItem(
      id: 'plan',
      content: 'Weekend plan',
      createdAt: DateTime(2024),
    );
    repository.items = [item];

    await tester.pumpWidget(const ClipStackApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text(item.content));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();

    expect(repository.items, isEmpty);
    expect(find.text(item.content), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(repository.items, [item]);
    expect(find.text(item.content), findsOneWidget);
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
  List<ClipboardItem> items = [];

  @override
  Future<String?> readClipboardText() async => null;

  @override
  Future<void> writeClipboardText(String text) async {}

  @override
  Future<List<ClipboardItem>> loadItems() async => items;

  @override
  Future<void> saveItems(List<ClipboardItem> items) async {
    this.items = List.of(items);
  }
}
