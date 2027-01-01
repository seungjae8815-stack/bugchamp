import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app/data/game_data.dart';
import 'package:app/data/save_repository.dart';
import 'package:app/domain/chat_service.dart';
import 'package:app/domain/game_server.dart';
import 'package:app/domain/guild_service.dart';
import 'package:app/domain/play_prefs.dart';
import 'package:app/domain/providers.dart';
import 'package:app/domain/save_controller.dart';
import 'package:app/features/chat/blocked_users.dart';
import 'package:app/features/chat/chat_screen.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:core_models/core_models.dart';
import 'package:core_save/core_save.dart';
import 'package:flutter/material.dart' hide Element;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements SaveRepository {
  _Repo(this._g);
  SaveGame _g;
  @override
  SaveLoadFailure? get lastFailure => null;
  @override
  Future<SaveGame> load() async => _g;
  @override
  Future<void> save(SaveGame g) async => _g = g;
  @override
  Future<void> clear() async {}
}

Map<String, dynamic> _read(String f) =>
    jsonDecode(File('assets/data/$f').readAsStringSync())
        as Map<String, dynamic>;

GameData _data() => GameData.fromDecoded(
  species: _read('species.json'),
  traps: _read('traps.json'),
  fields: _read('fields.json'),
  spawns: _read('spawns.json'),
  runConfig: _read('run_config.json'),
  chatRules: _read('chat.json'),
);

ChatMessage _msg(String id, String body, {String? guild}) => ChatMessage(
  id: id,
  userId: 'u-$id',
  nickname: '닉$id',
  body: body,
  createdAt: DateTime.utc(2026, 10, 5, 3, int.parse(id)),
  guildId: guild,
);

/// 서버(DB 정책 = 전체 + 내 길드 글) 흉내 — 받는 쪽 거르기는 앱의 [chatMessageVisible].
class _FakeChat implements ChatService {
  final all = <ChatMessage>[
    _msg('1', '전체 인사'),
    _msg('2', '길드 공지', guild: 'g1'),
    _msg('3', '남의 길드 글', guild: 'g9'),
  ];
  final sent = <({String body, String? guildId})>[];
  int fetches = 0;
  final _events = StreamController<ChatMessage>.broadcast();

  @override
  bool get available => true;

  @override
  Future<List<ChatMessage>> recent({
    int limit = 50,
    String? guildId,
    bool mixed = false,
  }) async {
    fetches++;
    return [
      for (final m in all)
        // DB 정책이 남의 길드 글은 애초에 안 준다.
        if (m.guildId != 'g9' &&
            chatMessageVisible(m, guildId: guildId, mixed: mixed))
          m,
    ];
  }

  @override
  Stream<ChatMessage> subscribe({String? guildId, bool mixed = false}) =>
      _events.stream.where(
        (m) => chatMessageVisible(m, guildId: guildId, mixed: mixed),
      );

  @override
  Future<bool> send({
    required String nickname,
    required String body,
    String badge = '',
    String? guildId,
    String? avatar,
  }) async {
    sent.add((body: body, guildId: guildId));
    return sendOk;
  }

  @override
  Future<bool> report({
    required String messageId,
    required String reason,
  }) async => true;

  @override
  Future<bool> deleteOwn({required String messageId}) async => true;

  ({Duration left, bool fresh}) status = (left: Duration.zero, fresh: false);
  bool sendOk = true;

  @override
  Future<({Duration left, bool fresh})> myStatus() async => status;

  @override
  Future<Map<String, String>> nicknamesOf(Iterable<String> userIds) async => {
    for (final id in userIds) id: '이름$id',
  };

  @override
  void dispose() {}
}

class _Guild extends GuildController {
  _Guild(this.id);
  final String? id;

  @override
  Future<GuildView> build() async => GuildView(
    guild: id == null ? null : GuildInfo(id: id!, name: id!),
  );
}

class _Translate extends NoGameServer {
  final asked = <List<int>>[];
  final askedGuild = <int>[];

  @override
  Future<ServerResult> chatTranslate(
    List<int> ids,
    String lang, {
    List<int> guildIds = const [],
  }) async {
    asked.add(ids);
    askedGuild.addAll(guildIds);
    return ServerResult.ok({
      't': {'4': '투구벌레가 나왔습니다'},
    });
  }
}

Future<_FakeChat> _pump(
  WidgetTester tester, {
  String? guildId,
  _Translate? server,
  List<ChatMessage> extra = const [],
  Widget? home,
}) async {
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final chat = _FakeChat()..all.addAll(extra);
  final container = ProviderContainer(
    overrides: [
      chatServiceProvider.overrideWithValue(chat),
      guildProvider.overrideWith(() => _Guild(guildId)),
      if (server != null) gameServerProvider.overrideWithValue(server),
      gameDataProvider.overrideWith((ref) => _data()),
      saveRepositoryProvider.overrideWithValue(
        _Repo(SaveGame.initial(createdAt: DateTime.utc(2026, 10))),
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.runAsync(() => container.read(saveControllerProvider.future));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home ?? ChatScreen(guildId: guildId),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return chat;
}

void main() {
  test('채팅 탭 필터 — 전체 탭 = 전체 + 내 길드 · 길드 탭 = 내 길드만 · 길드 없음 = 전체만', () {
    final global = _msg('1', 'a');
    final mine = _msg('2', 'b', guild: 'g1');
    final other = _msg('3', 'c', guild: 'g9');
    bool all(ChatMessage m) =>
        chatMessageVisible(m, guildId: 'g1', mixed: true);
    bool guild(ChatMessage m) => chatMessageVisible(m, guildId: 'g1');
    bool none(ChatMessage m) => chatMessageVisible(m);
    expect([global, mine, other].where(all), [global, mine]);
    expect([global, mine, other].where(guild), [mine]);
    expect([global, mine, other].where(none), [global]);
  });

  testWidgets('도배 경고 · 채팅 금지 안내', (tester) async {
    final chat = await _pump(tester);
    Future<void> say() async {
      await tester.enterText(find.byType(TextField).first, '안녕하세요');
      await tester.tap(find.byIcon(Icons.send_rounded).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    chat.status = (left: Duration.zero, fresh: true);
    await say();
    expect(find.textContaining('도배로'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 4));

    chat
      ..sendOk = false
      ..status = (left: const Duration(minutes: 4, seconds: 30), fresh: false);
    // 3초 간격 검사를 피하려고 실제 시계가 지나길 기다린다.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 3100)),
    );
    await say();
    expect(find.textContaining('4:30'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  testWidgets('차단한 사람의 가려진 글을 누르면 차단을 풀 수 있다', (tester) async {
    await _pump(tester);
    final ctx = tester.element(find.byType(ChatScreen));
    final c = ProviderScope.containerOf(ctx);
    await tester.runAsync(
      () => c.read(saveControllerProvider.notifier).setUserBlocked('u-1', true),
    );
    await tester.pumpAndSettle();
    expect(find.text('전체 인사'), findsNothing);

    await tester.tap(find.textContaining('차단 해제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('차단 해제').last);
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(c.read(saveControllerProvider).requireValue.blockedUserIds, isEmpty);
    expect(find.text('전체 인사'), findsOneWidget);
  });

  testWidgets('설정의 차단 목록 — 이름이 보이고 풀면 사라진다', (tester) async {
    await _pump(tester);
    final ctx = tester.element(find.byType(ChatScreen));
    final c = ProviderScope.containerOf(ctx);
    await tester.runAsync(
      () => c.read(saveControllerProvider.notifier).setUserBlocked('u-9', true),
    );
    unawaited(showBlockedUsers(ctx));
    await tester.pumpAndSettle();
    expect(find.text('이름u-9'), findsOneWidget);
    await tester.tap(find.text('차단 해제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('차단 해제').last);
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(find.text('이름u-9'), findsNothing);
    expect(c.read(saveControllerProvider).requireValue.blockedUserIds, isEmpty);
  });

  testWidgets('길드가 없으면 탭 없이 전체 채팅만', (tester) async {
    await _pump(tester);
    expect(find.byKey(const ValueKey('chatTab:1')), findsNothing);
    expect(find.text('전체 인사'), findsOneWidget);
    expect(find.text('길드 공지'), findsNothing);
  });

  testWidgets('전체 탭에는 길드 글이 [길드] 표시로 섞이고, 길드 탭에는 길드 글만 · 쓰는 곳도 탭을 따른다', (
    tester,
  ) async {
    final chat = await _pump(tester, guildId: 'g1');
    // 전체 탭(처음).
    expect(find.text('전체 인사'), findsOneWidget);
    expect(find.text('길드 공지'), findsOneWidget);
    expect(find.text('남의 길드 글'), findsNothing);
    expect(find.byKey(const ValueKey('chatGuildTag')), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '모두 안녕');
    await tester.tap(find.byIcon(Icons.send_rounded).first);
    await tester.pumpAndSettle();
    expect(chat.sent.last.guildId, isNull, reason: '전체 탭에서 쓰면 전체 글');

    // 길드 탭.
    await tester.tap(find.byKey(const ValueKey('chatTab:1')));
    await tester.pumpAndSettle();
    final guildPane = find.byKey(const ValueKey('chatPane:guild:g1'));
    expect(
      find.descendant(of: guildPane, matching: find.text('길드 공지')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: guildPane, matching: find.text('전체 인사')),
      findsNothing,
    );
    expect(
      find.descendant(
        of: guildPane,
        matching: find.byKey(const ValueKey('chatGuildTag')),
      ),
      findsNothing,
      reason: '길드 탭에는 표시가 필요 없다',
    );
    await tester.enterText(
      find.descendant(of: guildPane, matching: find.byType(TextField)),
      '길드원 안녕',
    );
    // 도배 방지(3초) 뒤에 보낸다.
    await tester.pump(const Duration(seconds: 4));
    await tester.tap(
      find.descendant(of: guildPane, matching: find.byIcon(Icons.send_rounded)),
    );
    await tester.pumpAndSettle();
    expect(chat.sent.last, (body: '길드원 안녕', guildId: 'g1'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('안 보이는 채팅창은 주기 조회를 하지 않고, 다시 보이면 채운다', (tester) async {
    // 조회는 앱이 앞에 있을 때만 돈다.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final visible = ValueNotifier(false);
    addTearDown(visible.dispose);
    final chat = await _pump(
      tester,
      guildId: 'g1',
      home: ValueListenableBuilder<bool>(
        valueListenable: visible,
        builder: (_, v, _) => Scaffold(
          body: ChatScreen(guildId: 'g1', embedded: true, visible: v),
        ),
      ),
    );
    final before = chat.fetches;
    // 조회 간격(8초)은 실제 시계로 잰다.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 8100)),
    );
    await tester.pump(const Duration(seconds: 9));
    expect(chat.fetches, before);
    visible.value = true;
    await tester.pumpAndSettle();
    expect(chat.fetches, greaterThan(before));
    final shown = chat.fetches;
    await tester.pump(const Duration(seconds: 9));
    expect(chat.fetches, greaterThan(shown));
  });

  testWidgets('목록은 튀지 않고 처음부터 최신 글', (tester) async {
    await _pump(
      tester,
      extra: [for (var i = 4; i < 40; i++) _msg('$i', '글 $i')],
    );
    expect(find.text('글 39'), findsOneWidget);
    expect(find.text('전체 인사'), findsNothing);
    expect(
      tester.getTopLeft(find.text('글 38')).dy,
      lessThan(tester.getTopLeft(find.text('글 39')).dy),
    );
    // 맨 아래가 0 = 열 때 옮길 거리가 없다(맨 위를 그린 뒤 아래로 튀며 번쩍이지 않는다).
    final list = tester.widget<ListView>(find.byType(ListView));
    expect(list.controller!.offset, 0);
  });

  testWidgets('글이 적으면 위에서부터 놓인다', (tester) async {
    await _pump(tester);
    expect(tester.getTopLeft(find.text('전체 인사')).dy, lessThan(300));
  });

  testWidgets('길드 글은 길드 번호로 따로 물어 번역을 보여 준다', (tester) async {
    final server = _Translate();
    await _pump(
      tester,
      guildId: 'g1',
      server: server,
      extra: [_msg('4', 'カブトムシが出ました', guild: 'g1')],
    );
    expect(server.askedGuild.toSet(), {4});
    expect(server.asked.expand((x) => x), isNot(contains(4)));
    expect(find.text('투구벌레가 나왔습니다'), findsOneWidget);
  });

  testWidgets('다른 언어 글은 번역으로 보이고, 원문 보기 · 끄기가 된다', (tester) async {
    addTearDown(() => PlayPrefs.instance.chatTranslate.value = true);
    final server = _Translate();
    await _pump(
      tester,
      server: server,
      extra: [_msg('4', 'カブトムシが出ました'), _msg('5', 'クワガタが欲しいです')],
    );
    expect(server.asked, [
      [4, 5],
    ], reason: '한국어 글은 묻지 않고, 한 번에 모아 묻는다');
    expect(find.text('투구벌레가 나왔습니다'), findsOneWidget);
    expect(find.text('クワガタが欲しいです'), findsOneWidget, reason: '번역이 없으면 원문');
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('chatOriginal:4')));
    await tester.pumpAndSettle();
    expect(find.text('カブトムシが出ました'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('chatOriginal:4')));
    await tester.pumpAndSettle();
    expect(find.text('투구벌레가 나왔습니다'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('chatTranslateSwitch')));
    await tester.pumpAndSettle();
    expect(find.text('투구벌레가 나왔습니다'), findsNothing);
    expect(find.byKey(const ValueKey('chatOriginal:4')), findsNothing);
  });
}
