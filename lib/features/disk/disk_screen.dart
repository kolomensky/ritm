import 'package:material_ui/material_ui.dart';

import '../../design/ritm_theme.dart';
import '../../design/ritm_widgets.dart';

/// Диск (design/Disk). Список папок и скачивание появятся вместе с входом через Яндекс;
/// до тех пор экран объясняет, что будет, и предлагает рабочий путь — «Файлы».
class DiskScreen extends StatelessWidget {
  const DiskScreen({super.key, required this.onImport, required this.importing});
  final VoidCallback onImport;
  final bool importing;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        RitmHeader(children: [
          Expanded(child: SizedBox(height: RitmSpace.tap, child: Align(alignment: Alignment.centerLeft, child: Text('Диск', style: RitmText.display)))),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Text('Яндекс Диск ещё не подключён', style: RitmText.onest(14, 20, FontWeight.w400, color: RitmColors.textMuted)),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: RitmColors.surface, borderRadius: BorderRadius.circular(RitmRadii.card)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: RitmColors.elevated, borderRadius: BorderRadius.circular(RitmRadii.miniCover)),
                child: const Icon(Icons.cloud_outlined, size: 20, color: RitmColors.orange),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Подключение скоро появится', style: RitmText.label),
                  const SizedBox(height: 2),
                  Text('Здесь будут папки с диска и скачивание на iPhone', style: RitmText.caption),
                ]),
              ),
            ]),
            const SizedBox(height: 16),
            Text('Пока музыку можно добавить из приложения «Файлы» — в том числе из папки Яндекс Диска, если он установлен на iPhone.', style: RitmText.onest(14, 20, FontWeight.w400, color: RitmColors.textMuted)),
            const SizedBox(height: 16),
            RitmPillButton(label: 'Добавить из «Файлов»', primary: true, onTap: importing ? null : onImport),
          ]),
        ),
      ]);
}
