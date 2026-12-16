import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../model/game.dart';

class GameArtwork extends StatelessWidget {
  const GameArtwork(this.url, {super.key});

  final String url;

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: bgElevated,
      child: Center(
        child: Icon(Icons.videogame_asset_outlined, color: textSecondary),
      ),
    );
    final uri = Uri.tryParse(url.trim());
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return placeholder;
    }
    return Image.network(
      uri.toString(),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => placeholder,
    );
  }
}

class GameSearch extends StatelessWidget {
  const GameSearch({
    super.key,
    required this.controller,
    required this.label,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: const Icon(Icons.search_rounded, color: brandSecondary),
      suffixIcon: controller.text.isEmpty
          ? null
          : IconButton(
              tooltip: 'Hapus pencarian',
              onPressed: () {
                controller.clear();
                onChanged('');
              },
              icon: const Icon(Icons.close),
            ),
    ),
  );
}

class PageMessage extends StatelessWidget {
  const PageMessage(
    this.message, {
    super.key,
    this.icon = Icons.info_outline,
    this.loading = false,
    this.action,
    this.onAction,
  });

  final String message;
  final IconData icon;
  final bool loading;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (loading)
          const CircularProgressIndicator(color: brandSecondary)
        else
          Icon(icon, color: textSecondary, size: 36),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center),
        if (action != null)
          TextButton(onPressed: onAction, child: Text(action!)),
      ],
    ),
  );
}

void openDetail(BuildContext context, int id) {
  FocusManager.instance.primaryFocus?.unfocus();
  Navigator.of(context).pushNamed('/detail', arguments: id);
}

class GameCard extends StatelessWidget {
  const GameCard(
    this.game, {
    super.key,
    this.actions,
    this.onOpen,
    this.caption,
    this.enabled = true,
  });

  final Game game;
  final Widget? actions;
  final VoidCallback? onOpen;
  final String? caption;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: borderSubtle),
    ),
    child: Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: enabled
                ? (onOpen ?? () => openDetail(context, game.id))
                : null,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Flexible(
                    flex: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 112),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: GameArtwork(game.thumbnail),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          game.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${displayText(game.genre)} · ${displayText(game.platform)}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: textSecondary),
                        ),
                        if (caption != null)
                          Text(
                            caption!,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        ?actions,
      ],
    ),
  );
}
