import 'package:material_ui/material_ui.dart';

import '../../design/ritm_theme.dart';
import '../../design/ritm_widgets.dart';

/// Disk (design/Disk). The folder list and downloads arrive together with Yandex sign-in;
/// until then the screen explains what is coming and offers the working path — Files.
class DiskScreen extends StatelessWidget {
  const DiskScreen({super.key, required this.onImport, required this.importing});
  final VoidCallback onImport;
  final bool importing;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        RitmHeader(children: [
          Expanded(child: SizedBox(height: RitmSpace.tap, child: Align(alignment: Alignment.centerLeft, child: Text('Disk', style: RitmText.display)))),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Text('Yandex Disk is not connected yet', style: RitmText.onest(14, 20, FontWeight.w400, color: RitmColors.textMuted)),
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
                  Text('Connection is coming soon', style: RitmText.label),
                  const SizedBox(height: 2),
                  Text('Disk folders and downloads to iPhone will appear here', style: RitmText.caption),
                ]),
              ),
            ]),
            const SizedBox(height: 16),
            Text('For now you can add music from the Files app — including the Yandex Disk folder if it is installed on your iPhone.', style: RitmText.onest(14, 20, FontWeight.w400, color: RitmColors.textMuted)),
            const SizedBox(height: 16),
            RitmPillButton(label: 'Add from Files', primary: true, onTap: importing ? null : onImport),
          ]),
        ),
      ]);
}
