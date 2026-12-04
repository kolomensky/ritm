import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:audio_session/audio_session.dart';
import 'app.dart';
import 'features/player/player_service.dart';
import 'package:audio_service/audio_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final audioSession = await AudioSession.instance;
  await audioSession.configure(const AudioSessionConfiguration.music());
  final handler = await AudioService.init(
    builder: MusicAudioHandler.new,
    config: const AudioServiceConfig(),
  );
  runApp(MusicOneApp(handler: handler));
}
