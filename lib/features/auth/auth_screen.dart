import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../design/ritm_theme.dart';
import '../../design/ritm_widgets.dart';

/// Sign-in (design/Auth). Yandex Disk comes in the second stage, so for now the button honestly says "soon".
class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key, required this.onImport, required this.onConnectDisk, required this.importing, this.openLink = _openInBrowser});
  final VoidCallback onImport;
  final VoidCallback onConnectDisk;
  final bool importing;

  /// Opens the repository link; replaced in tests, where there is no browser.
  final ValueChanged<Uri> openLink;

  static final repository = Uri.parse('https://github.com/kolomensky/ritm');

  static void _openInBrowser(Uri url) => launchUrl(url, mode: LaunchMode.externalApplication);

  static const _points = [
    (Icons.cloud_outlined, 'Your files from the disk — no subscriptions, no catalogs'),
    (Icons.download_rounded, 'Offline copies on iPhone: MP3, FLAC, ALAC, AAC, WAV'),
    (Icons.smartphone_rounded, 'Plays in the background with lock screen controls'),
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
                  Text('Music that is always with you', style: RitmText.unbounded(30, 38, letterSpacing: -1)),
                  const SizedBox(height: 14),
                  Text('Connect Yandex Disk and pick albums — ritm saves them to your iPhone and plays them offline.', style: RitmText.onest(16, 24, FontWeight.w400, color: RitmColors.textMuted)),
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
                  RitmPillButton(label: 'Connect Yandex Disk', primary: true, height: 56, onTap: onConnectDisk),
                  const SizedBox(height: 12),
                  RitmPillButton(label: 'Add from Files', height: 56, onTap: importing ? null : onImport),
                  const SizedBox(height: 18),
                  Text('ritm reads only the folders you choose. Sign-in goes through Yandex — the app never sees your password.', textAlign: TextAlign.center, style: RitmText.onest(12, 18, FontWeight.w400, color: RitmColors.textMuted)),
                  const SizedBox(height: 20),
                  Center(child: Text('Made by Evgeny Kolomensky', style: RitmText.onest(12, 18, FontWeight.w400, color: RitmColors.textMuted))),
                  Center(
                    child: Semantics(
                      link: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => openLink(repository),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Text('$repository', style: RitmText.onest(12, 18, FontWeight.w500, color: RitmColors.orange)),
                        ),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}
