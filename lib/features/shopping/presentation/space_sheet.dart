import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/sheets.dart';
import '../../receipts/receipt_field.dart';
import '../domain/shopping.dart';
import 'space_avatar.dart';

/// Makes a space, or changes the name, picture and colour of [space].
class SpaceSheet extends ConsumerStatefulWidget {
  const SpaceSheet({super.key, this.space});

  final ShoppingSpace? space;

  @override
  ConsumerState<SpaceSheet> createState() => _SpaceSheetState();
}

class _SpaceSheetState extends ConsumerState<SpaceSheet> {
  late final _name = TextEditingController(text: widget.space?.name.trName);
  late var _draft =
      widget.space ??
      const ShoppingSpace(
        id: '',
        name: '',
        isDefault: false,
        balanceMinor: 0,
        todayMinor: 0,
        monthMinor: 0,
      );

  /// A chosen photo that is not saved yet.
  String? _picked;

  @override
  void initState() {
    super.initState();
    // The first letter in the picture follows the name.
    _name.addListener(
      () => setState(() => _draft = _draft.copyWith(name: _name.text)),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final path = await pickPhoto(context, maxSize: 512);
    if (path != null && mounted) setState(() => _picked = path);
  }

  Future<void> _save() async {
    final navigator = Navigator.of(context);
    final repository = ref.read(shoppingRepositoryProvider);
    final photos = ref.read(receiptStoreProvider);
    final space = widget.space;
    final picked = _picked;
    String? added;
    try {
      if (picked != null && photos != null) added = await photos.add(picked);
      final avatar = added == null
          ? _draft.avatar
          : '${ShoppingSpace.photoPrefix}$added';
      if (space == null) {
        await repository.createSpace(
          _name.text,
          color: _draft.color,
          avatar: avatar,
        );
      } else {
        await repository.updateSpace(
          space.id,
          // A name the app translates stays as it is stored.
          name: _name.text == space.name.trName ? space.name : _name.text,
          color: _draft.color,
          avatar: avatar,
        );
        final old = space.photoName;
        if (old != null && avatar != space.avatar) {
          await photos?.remove(old).catchError((_) {});
        }
      }
    } catch (_) {
      if (added != null) await photos?.remove(added).catchError((_) {});
      rethrow;
    }
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final accent = accentOf(_draft);
    final picked = _picked;
    final hasPhoto = picked != null || _draft.photoName != null;
    final usual = _draft.isDefault ? personAvatar : letterAvatar;
    final avatar = hasPhoto
        ? null
        : spaceIcons.containsKey(_draft.avatar) ||
              _draft.avatar == personAvatar ||
              _draft.avatar == letterAvatar
        ? _draft.avatar
        : usual;
    void choose(String key) => setState(() {
      _picked = null;
      _draft = _draft.copyWith(avatar: key);
    });
    return Theme(
      data: AppTheme.tinted(accent, Theme.of(context).brightness),
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final scheme = theme.colorScheme;
          Widget label(String text) => Text(
            text,
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          );
          return SheetForm(
            title: widget.space == null ? 'New space'.tr : 'Edit space'.tr,
            children: [
              Center(
                child: SpaceAvatar(
                  space: _draft,
                  photo: picked == null ? null : File(picked),
                  size: 84,
                ),
              ),
              NameField(
                key: const Key('space-name'),
                controller: _name,
                hint: 'Home, office…'.tr,
                autofocus: false,
              ),
              label('Picture'.tr),
              Wrap(
                spacing: Insets.sm,
                runSpacing: Insets.sm,
                children: [
                  if (ref.watch(receiptStoreProvider) != null)
                    _Choice(
                      key: const Key('avatar-photo'),
                      label: 'Your own photo'.tr,
                      isChosen: hasPhoto,
                      onTap: _pickPhoto,
                      child: Icon(
                        LucideIcons.camera,
                        size: 20,
                        color: scheme.onSurface,
                      ),
                    ),
                  for (final (key, icon) in [
                    (personAvatar, LucideIcons.userRound),
                    (letterAvatar, null),
                    for (final MapEntry(:key, :value) in spaceIcons.entries)
                      (key, value),
                  ])
                    _Choice(
                      key: Key('avatar-$key'),
                      label: icon == null ? 'First letter'.tr : key,
                      isChosen: avatar == key,
                      onTap: () => choose(key),
                      child: Icon(
                        icon ?? LucideIcons.type,
                        size: 20,
                        color: avatar == key
                            ? scheme.primary
                            : scheme.onSurface,
                      ),
                    ),
                ],
              ),
              label('Colour'.tr),
              Wrap(
                spacing: Insets.sm,
                runSpacing: Insets.sm,
                children: [
                  for (final a in Accent.values)
                    _Choice(
                      key: Key('color-${a.name}'),
                      label: a.name,
                      isChosen: a == accent,
                      onTap: () => setState(
                        () => _draft = _draft.copyWith(color: a.name),
                      ),
                      fill: a.of(theme.brightness),
                      child: a == accent
                          ? Icon(
                              LucideIcons.check,
                              size: 20,
                              color: scheme.onPrimary,
                            )
                          : null,
                    ),
                ],
              ),
              SubmitButton(label: 'Save space'.tr, onSubmit: _save),
            ],
          );
        },
      ),
    );
  }
}

/// One round picture or colour to pick, with a ring when it is the chosen one.
class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.label,
    required this.isChosen,
    required this.onTap,
    this.fill,
    this.child,
  });

  /// For screen readers.
  final String label;
  final bool isChosen;
  final VoidCallback onTap;
  final Color? fill;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: label,
      button: true,
      selected: isChosen,
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              width: 2,
              color: isChosen ? scheme.primary : Colors.transparent,
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  fill ??
                  (isChosen
                      ? scheme.secondaryContainer
                      : scheme.surfaceContainerHighest),
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
