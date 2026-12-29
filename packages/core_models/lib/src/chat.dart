import 'package:meta/meta.dart';

/// 전체 채팅 메시지 1건.
///
/// 순수 모델 — 저장소/네트워크를 모른다(직렬화만 제공).
@immutable
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.userId,
    required this.nickname,
    required this.body,
    required this.createdAt,
    this.isAdmin = false,
    this.badge = '',
    this.guildId,
    this.avatar,
  });

  /// 서버가 부여한 메시지 id(신고·차단 대상 식별용).
  final String id;

  /// 보낸 사람의 계정 id. **차단은 이 값 기준**(닉네임은 바뀔 수 있다).
  final String userId;

  final String nickname;
  final String body;
  final DateTime createdAt;

  /// 운영자가 보낸 메시지.
  ///
  /// **서버(service_role)만 true 로 넣을 수 있다** — RLS 가 클라이언트의 true
  /// 삽입을 막는다. 닉네임은 누구나 '운영자'로 바꿀 수 있으므로 이 값만이
  /// 진짜 운영자라는 근거다. 화면은 반드시 이 값으로 배지를 판단한다.
  final bool isAdmin;

  /// 보낸 사람의 대표 대회 뱃지(`champion:1`). 없으면 빈 문자열.
  ///
  /// **DB 트리거가 넣을 때 `profiles.badge` 에서 찍는다** — 클라이언트가 보낸
  /// 값은 덮어쓴다. 앱이 넣게 두면 누구나 챔피언을 달고 말할 수 있다.
  final String badge;

  /// 길드 채팅이면 그 길드 id, 전체 채팅이면 null(2026-10-01 길드 1단계).
  /// 읽기·쓰기는 DB 정책이 **전체 + 내 길드**로 막는다 — 앱이 거르는 건 화면 분리용이다.
  final String? guildId;

  /// 보낸 사람의 프로필 그림 id(2026-10-10). **DB 트리거가 넣을 때 `profiles.avatar` 에서 찍는다**(뱃지와 같은 방식).
  /// null = 기본 프로필(고르지 않음 · 컬럼이 없는 옛 스키마).
  final String? avatar;

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    id: json['id'].toString(),
    userId: json['user_id'] as String,
    nickname: json['nickname'] as String? ?? '',
    body: json['body'] as String? ?? '',
    createdAt: DateTime.parse(json['created_at'] as String).toUtc(),
    // 컬럼이 없는 서버(구버전 스키마)에서도 안전하게 false 로 읽는다.
    isAdmin: json['is_admin'] == true,
    badge: json['badge'] as String? ?? '',
    guildId: json['guild_id']?.toString(),
    avatar: json['avatar'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'nickname': nickname,
    'body': body,
    'created_at': createdAt.toUtc().toIso8601String(),
    'is_admin': isAdmin,
    if (badge.isNotEmpty) 'badge': badge,
    'guild_id': ?guildId,
    'avatar': ?avatar,
  };
}

final _laugh = RegExp(r'w{2,}', caseSensitive: false);
final _hangul = RegExp(r'[\uAC00-\uD7A3]');
final _kana = RegExp(r'[\u3040-\u30FF\uFF66-\uFF9F]');
final _han = RegExp(r'[\u4E00-\u9FFF]');
final _latin = RegExp(r'[A-Za-z\u00C0-\u024F]');
final _letter = RegExp(r'\p{L}', unicode: true);
final _jamo = RegExp(r'[\u1100-\u11FF\u3130-\u318F]');

/// [text] 를 앱 언어 [lang](ko·en·ja)으로 번역할 필요가 있나 — 앱(요청)과 서버(실제 번역)가 같은 판정을 쓴다.
///
/// 글자 종류만 센다: 다른 언어 글자가 내 언어 글자보다 많을 때만. ㅋㅋ·www·이모티콘·숫자만 있는 글은 보내지 않는다(무료 한도).
/// 라틴 문자는 낱말이 길어 3글자를 1로 친다. 한자만 있는 글은 일본어로 본다.
/// shortcut: 라틴 문자는 모두 영어로 본다(스페인어 등은 영어 앱에서 원문 그대로), 지원 언어를 늘릴 때 고친다.
bool chatNeedsTranslation(String text, String lang) {
  if (text.startsWith('#help:')) return false; // 길드 도움 요청 카드(글이 아니다)
  final n = _letterCounts(text);
  final own = n[lang];
  if (own == null) return false;
  return n.values.fold(0, (a, b) => a + b) - own > own;
}

/// 글의 언어(ko·en·ja) — 가장 많은 글자 종류. 그 밖의 문자가 가장 많거나 글자가 없으면 null(모름).
String? chatLanguageOf(String text) {
  final top = _letterCounts(
    text,
  ).entries.reduce((a, b) => b.value > a.value ? b : a);
  return top.value == 0 || top.key.isEmpty ? null : top.key;
}

/// 언어별 글자 수. 빈 키 = 그 밖의 문자.
Map<String, int> _letterCounts(String text) {
  final t = text.replaceAll(_laugh, '');
  int n(RegExp r) => r.allMatches(t).length;
  final hangul = n(_hangul);
  final japanese = n(_kana) + n(_han);
  final latin = n(_latin);
  return {
    'ko': hangul,
    'ja': japanese,
    'en': latin ~/ 3,
    '': n(_letter) - hangul - japanese - latin - n(_jamo),
  };
}

/// 메시지 검사 결과.
enum ChatCheckResult {
  ok,

  /// 빈 문자열이거나 공백뿐.
  empty,

  /// 길이 초과.
  tooLong,

  /// 금칙어 포함 → 전송 거부.
  blocked,

  /// 너무 빨리 연속 전송(도배).
  tooFast,
}

/// 채팅 규칙 + 금칙어 필터.
///
/// **단어 목록과 수치는 전부 JSON(`chat.json`)에서 주입**한다(§6).
/// 코드에 금칙어를 박지 않는 이유: 운영 중 목록만 갈아끼울 수 있어야 한다.
///
/// 검사는 **보낼 때와 보여줄 때 양쪽에서** 한다. 목록이 갱신되기 전에
/// 서버에 들어간 과거 메시지도 가려지게 하기 위함이다.
@immutable
class ChatRules {
  const ChatRules({
    this.bannedWords = const [],
    this.maxLength = 100,
    this.minIntervalSeconds = 3,
    this.historyLimit = 50,
    this.maskChar = '*',
    this.reservedNames = const [],
    this.translateDailyChars = 0,
  });

  /// 금칙어(소문자·공백제거 기준으로 비교).
  final List<String> bannedWords;

  final int maxLength;

  /// 연속 전송 최소 간격(초) — 도배 방지.
  final int minIntervalSeconds;

  /// 화면에 유지할 최근 메시지 수.
  final int historyLimit;

  final String maskChar;

  /// 운영자 사칭 금지 이름(부분 일치). 수치가 아니라 정책이라 JSON(chat.json)에 둔다.
  final List<String> reservedNames;

  /// 채팅 번역에 하루 동안 보낼 수 있는 글자 수(서버 전체 합). 0 = 번역 끔.
  final int translateDailyChars;

  factory ChatRules.fromJson(Map<String, dynamic> json) => ChatRules(
    bannedWords: [
      for (final w in (json['bannedWords'] as List? ?? const []))
        (w as String).toLowerCase(),
    ],
    maxLength: (json['maxLength'] as num?)?.toInt() ?? 100,
    minIntervalSeconds: (json['minIntervalSeconds'] as num?)?.toInt() ?? 3,
    historyLimit: (json['historyLimit'] as num?)?.toInt() ?? 50,
    maskChar: json['maskChar'] as String? ?? '*',
    reservedNames: [
      for (final w in (json['reservedNames'] as List? ?? const []))
        (w as String).toLowerCase(),
    ],
    translateDailyChars: (json['translateDailyChars'] as num?)?.toInt() ?? 0,
  );

  /// 비교용 정규화 — 소문자화 + 공백/구두점 제거.
  /// `씨 발` 처럼 사이를 띄워 필터를 피하는 것을 막는다.
  static String normalize(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[\s\.\,\-_~!@#$%^&*()+=|/\\]'), '');

  /// 금칙어를 포함하는지.
  bool hasBannedWord(String text) {
    if (bannedWords.isEmpty) return false;
    final n = normalize(text);
    for (final w in bannedWords) {
      if (w.isEmpty) continue;
      if (n.contains(normalize(w))) return true;
    }
    return false;
  }

  /// 표시용 마스킹 — 원문에서 금칙어 부분을 [maskChar] 로 가린다.
  /// 정규화 때문에 위치가 어긋날 수 있어, **단순 포함 시 통째로 가린다**.
  String mask(String text) {
    if (!hasBannedWord(text)) return text;
    return maskChar * text.length.clamp(1, maxLength);
  }

  /// 운영자를 사칭하는 이름인지.
  ///
  /// 채팅의 운영자 표시는 DB 의 `is_admin` 이 근거지만, **닉네임 자체가
  /// '운영자'면 유저는 배지를 보지 않고 이름만 보고 믿는다.** 그래서 이름
  /// 단계에서 막는다. 부분 일치로 본다 — '운영자입니다' 같은 우회를 막기 위해.
  bool isReservedName(String name) {
    if (reservedNames.isEmpty) return false;
    final n = normalize(name);
    for (final w in reservedNames) {
      if (w.isEmpty) continue;
      if (n.contains(normalize(w))) return true;
    }
    return false;
  }

  /// 닉네임에 **쓸 수 있는 문자**인지. 허용 목록 방식이다 —
  /// 금지 목록으로 두면 유니코드에 새 결합 문자가 생길 때마다 뚫린다.
  ///
  /// 허용: 한글 완성형(가~힣) · 라틴 문자 · 숫자 · 히라가나 · 가타카나 ·
  /// 한자(CJK) · 공백 · `_ - .`
  ///
  /// ⚠️ **글로벌 출시(ko/en/ja)라 가나·한자를 반드시 허용해야 한다.**
  /// 일본 유저 닉네임을 막는 건 깨진 닉네임보다 훨씬 큰 사고다.
  ///
  /// 막는 것 = **조합 안 된 한글 자모**(ㅃ·ㄸ 낱자, U+1100~U+11FF 등)와
  /// **결합 문자**(U+0300~U+036F 등). 이것들은 세로로 쌓여 `maxLines: 1` 을
  /// 뚫고 줄 높이를 밀어낸다 — 순위표·채팅·전투 화면이 통째로 흐트러진다
  /// (2026-08-27 실기에서 발견). 길이 제한이 8자여도 자모 8개면 충분히 뭉갠다.
  static final RegExp _nicknameCharset = RegExp(
    r'^['
    r'가-힣' // 한글 완성형
    r'A-Za-z0-9'
    r'぀-ゟ' // 히라가나
    r'゠-ヿ' // 가타카나
    r'一-鿿' // 한자(CJK 통합)
    // 반각 가타카나 — **탁점·반탁점(ﾞﾟ U+FF9E~FF9F)까지** 포함해야 한다.
    // ｶﾌﾞﾄ 처럼 흔한 이름이 탁점 하나 때문에 막힌다(2026-08-27 테스트에서 잡힘).
    r'ｦ-ﾟ'
    r' _\-\.'
    r']+$',
  );

  /// 닉네임 문자 구성이 정상인지. [nicknameAllowed] 와 [maskNickname] 이 함께 쓴다.
  bool nicknameCharsOk(String name) {
    final t = name.trim();
    return t.isNotEmpty && _nicknameCharset.hasMatch(t);
  }

  /// 닉네임으로 쓸 수 있는지. 채팅과 **같은 금칙어 목록**을 공유한다
  /// (닉네임은 랭킹·스카우트·채팅에 그대로 노출되므로 기준이 같아야 한다).
  bool nicknameAllowed(String name) =>
      name.trim().isNotEmpty &&
      nicknameCharsOk(name) &&
      !hasBannedWord(name) &&
      !isReservedName(name);

  /// 표시용 닉네임. 금칙어가 든 이름은 [fallback] 으로 대체한다.
  ///
  /// 이미 서버에 등록된 이름은 되돌릴 수 없으므로 **보여줄 때 가린다**.
  /// 별표 대신 중립적인 이름을 쓰는 이유: 별표는 오히려 눈에 띄어
  /// "무슨 말이었을까" 하는 관심을 끈다.
  ///
  /// [isAdmin] 이 true 면 **그대로 둔다** — 진짜 운영자 메시지까지 가리면
  /// 안 되기 때문이다. 이 값은 서버만 세울 수 있으므로 우회할 수 없다.
  String maskNickname(
    String name, {
    String fallback = '이용자',
    bool isAdmin = false,
  }) {
    if (isAdmin) return name;
    // 문자 구성이 깨진 이름도 가린다. 등록을 막기 **전에** 만들어진 이름은
    // 되돌릴 수 없으므로, 금칙어와 같은 원칙으로 보여줄 때 대체한다.
    return (hasBannedWord(name) ||
            isReservedName(name) ||
            !nicknameCharsOk(name))
        ? fallback
        : name;
  }

  /// 전송 전 검사. [lastSentAt] 이 null 이면 첫 전송.
  ChatCheckResult check(String body, {DateTime? lastSentAt, DateTime? now}) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return ChatCheckResult.empty;
    if (trimmed.length > maxLength) return ChatCheckResult.tooLong;
    if (hasBannedWord(trimmed)) return ChatCheckResult.blocked;
    if (lastSentAt != null && now != null) {
      final gap = now.difference(lastSentAt).inSeconds;
      if (gap < minIntervalSeconds) return ChatCheckResult.tooFast;
    }
    return ChatCheckResult.ok;
  }
}
