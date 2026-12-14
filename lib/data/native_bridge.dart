import 'package:flutter/services.dart';

/// Thin bridge to the few platform services the game needs.
/// Implemented natively in MainActivity.kt and AppDelegate.swift.
class NativeBridge {
  NativeBridge._();

  static const MethodChannel _channel = MethodChannel('pigmara/native');

  static Future<String?> saveDirectory() async {
    try {
      return await _channel.invokeMethod<String>('getSaveDir');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  static Future<void> playSound(String name) async {
    try {
      await _channel.invokeMethod<void>('playSound', {'name': name});
    } on MissingPluginException {
      // Desktop and tests run silently.
    } on PlatformException {
      // A missing sound must never break the game.
    }
  }

  static Future<void> setMusic(bool on) async {
    try {
      await _channel.invokeMethod<void>('setMusic', {'on': on});
    } on MissingPluginException {
      // No music on this platform.
    } on PlatformException {
      // Ignore.
    }
  }
}
