import 'package:material_ui/material_ui.dart';

import '../../design/ritm_theme.dart';
import '../../design/ritm_widgets.dart';

/// Вход (design/Auth). Яндекс Диск подключается вторым этапом, поэтому кнопка пока честно говорит «скоро».
class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key, required this.onImport, required this.onConnectDisk, required this.importing});
  final VoidCallback onImport;
  final VoidCallback onConnectDisk;
  final bool importing;

  static const _points = [
    (Icons.cloud_outlined, 'Твои файлы с диска — без подписок и каталогов'),
    (Icons.download_rounded, 'Офлайн-копии на iPhone: MP3, FLAC, ALAC, AAC, WAV'),
    (Icons.smartphone_rounded, 'Играет в фоне и управляется с экрана блокировки'),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: IntrinsicHeight(
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, MediaQuery.paddingOf(context).top + 28, 24, 20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  ClipRRect(borderRadius: BorderRadius.circular(22), child: Image.asset('assets/ritm-icon.png', width: 88, height: 88, fit: BoxFit.cover)),
                  const SizedBox(height: 28),
                  Text('Музыка, которая всегда с тобой', style: RitmText.unbounded(30, 38, letterSpacing: -1)),
                  const SizedBox(height: 14),
                  Text('Подключи Яндекс Диск, выбери альбомы — ritm сохранит их на iPhone и сыграет без сети.', style: RitmText.onest(16, 24, FontWeight.w400, color: RitmColors.textMuted)),
                  const SizedBox(height: 28),
                  for (final (icon, text) in _points)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Row(children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(color: RitmColors.surface, borderRadius: BorderRadius.circular(14)),
                          child: Icon(icon, size: 22, color: RitmColors.orange),
                        ),
                        const SizedBox(width: 14),
                        Expanded(child: Text(text, style: RitmText.onest(15, 20, FontWeight.w400))),
                      ]),
                    ),
                  const Spacer(),
                  const SizedBox(height: 12),
                  RitmPillButton(label: 'Подключить Яндекс Диск', primary: true, height: 56, onTap: onConnectDisk),
                  const SizedBox(height: 12),
                  RitmPillButton(label: 'Добавить из «Файлов»', height: 56, onTap: importing ? null : onImport),
                  const SizedBox(height: 18),
                  Text('ritm читает только папки, которые ты выберешь. Вход идёт через Яндекс — пароль приложение не видит.', textAlign: TextAlign.center, style: RitmText.onest(12, 18, FontWeight.w400, color: RitmColors.textMuted)),
                ]),
              ),
            ),
          ),
        ),
      );
}
