import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/app_providers.dart';

const String _bgmEnabledPrefsKey = 'auradeck_bgm_enabled_v1';

class BgmController extends Notifier<bool> with WidgetsBindingObserver {
  SharedPreferences? _prefs;
  AudioPlayer? _player;
  bool _started = false;

  @override
  bool build() {
    try {
      _prefs = ref.read(sharedPreferencesProvider);
    } catch (_) {
      _prefs = null;
    }
    final enabled = _prefs?.getBool(_bgmEnabledPrefsKey) ?? true;
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(this);
      try {
        _player?.dispose();
      } catch (_) {}
    });
    if (enabled) {
      _syncPlayback(true);
    }
    return enabled;
  }

  Future<void> toggle() async {
    final next = !state;
    state = next;
    await _prefs?.setBool(_bgmEnabledPrefsKey, next);
    await _syncPlayback(next);
  }

  Future<void> _syncPlayback(bool shouldPlay) async {
    try {
      if (shouldPlay) {
        _player ??= AudioPlayer();
        if (!_started) {
          await _player!.setReleaseMode(ReleaseMode.loop);
          await _player!.setVolume(0.26);
          await _player!.play(AssetSource('audio/vault_bgm.wav'));
          _started = true;
        } else {
          await _player!.resume();
        }
      } else {
        await _player?.pause();
      }
    } catch (_) {
      // Ignore in headless/widget tests without native audio plugin.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      try {
        _player?.pause();
      } catch (_) {}
    } else if (state == AppLifecycleState.resumed && this.state) {
      _syncPlayback(true);
    }
  }
}

final bgmProvider = NotifierProvider<BgmController, bool>(BgmController.new);
