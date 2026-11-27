import 'package:flutter/material.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Apple 공식 "Apple로 로그인" 버튼(2026-11-27 App Store 심사 반려 4 — 직접 그린 버튼은
/// Apple 디자인 자원이 아닌 로고·모양이라 거절됐다). 로고·글꼴·모양은 패키지가 Apple 규격대로 그린다.
/// [onPressed] 가 null 이면 흐리게 막는다(공식 위젯은 null 을 받지 않는다).
Widget appleSignInButton(
  String text,
  VoidCallback? onPressed, {
  double height = 44,
}) => Opacity(
  opacity: onPressed == null ? 0.5 : 1,
  child: IgnorePointer(
    ignoring: onPressed == null,
    child: SignInWithAppleButton(
      onPressed: onPressed ?? () {},
      text: text,
      height: height,
      style: SignInWithAppleButtonStyle.white,
      borderRadius: const BorderRadius.all(Radius.circular(12)),
    ),
  ),
);
