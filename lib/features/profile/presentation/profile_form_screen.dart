import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/language_sheet.dart';
import '../../auth/domain/phone_number.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../trades/domain/trade.dart';
import '../domain/app_user.dart';
import 'profile_providers.dart';
import '../../../core/settings/app_settings.dart';
import '../../admin/presentation/admin_providers.dart';
import '../../../core/router/session_redirect.dart';
import '../../../shared/widgets/error_snackbar.dart';

/// Formulaire de profil : création (fin d'inscription) ou modification.
class ProfileFormScreen extends ConsumerStatefulWidget {
  const ProfileFormScreen.create({super.key}) : isCreate = true;
  const ProfileFormScreen.edit({super.key}) : isCreate = false;

  final bool isCreate;

  @override
  ConsumerState<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends ConsumerState<ProfileFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _district = TextEditingController();
  final Set<Trade> _trades = {};
  bool _showTradesError = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (!widget.isCreate) {
      final user = ref.read(currentUserProvider).value;
      _name.text = user?.name ?? '';
      _district.text = user?.district ?? '';
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _district.dispose();
    super.dispose();
  }

  UserRole get _role => widget.isCreate
      ? (ref.read(pendingRoleProvider) ?? UserRole.client)
      : (ref.read(currentUserProvider).value?.role ?? UserRole.client);

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final formOk = _formKey.currentState!.validate();
    final needsTrades =
        widget.isCreate && _role == UserRole.artisan && _trades.isEmpty;
    setState(() => _showTradesError = needsTrades);
    if (!formOk || needsTrades) return;

    setState(() => _saving = true);
    final repo = ref.read(userRepositoryProvider);
    try {
      if (widget.isCreate) {
        final auth = ref.read(authRepositoryProvider);
        await repo.createProfile(
          AppUser(
            uid: auth.currentUid!,
            role: _role,
            name: _name.text.trim(),
            phone: auth.currentPhone ?? '',
            district: _district.text.trim(),
          ),
          trades: [
            for (final t in Trade.values)
              if (_trades.contains(t)) t,
          ],
        );
        // La navigation vers l'accueil se fait automatiquement.
      } else {
        final user = ref.read(currentUserProvider).value!;
        await repo.updateProfile(
          user.copyWith(
            name: _name.text.trim(),
            district: _district.text.trim(),
          ),
        );
        messenger.showSnackBar(SnackBar(content: Text(l10n.saved)));
        if (mounted && context.canPop()) context.pop();
      }
    } catch (e) {
      String? detail;
      if (widget.isCreate && errorCode(e) == 'permission-denied') {
        final auth = ref.read(authRepositoryProvider);
        detail = await repo.diagnoseWriteFailure(
          auth.currentUid ?? '',
          phoneSent: auth.currentPhone ?? '(vide)',
        );
      }
      showErrorSnackBar(messenger, l10n.saveError, e, detail: detail);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final phone = widget.isCreate
        ? ref.watch(authRepositoryProvider).currentPhone
        : ref.watch(currentUserProvider).value?.phone;
    final showTrades = widget.isCreate && _role == UserRole.artisan;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isCreate ? l10n.profileTitle : l10n.myProfile),
        actions: const [LanguageButton(), SizedBox(width: 4)],
      ),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              TextFormField(
                key: const Key('name-field'),
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                decoration: InputDecoration(labelText: l10n.nameLabel),
                validator: (v) => ProfileValidation.isValidName(v ?? '')
                    ? null
                    : l10n.nameInvalid,
              ),
              const SizedBox(height: 14),
              TextFormField(
                initialValue: launchCity,
                enabled: false,
                decoration: InputDecoration(labelText: l10n.cityLabel),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('district-field'),
                controller: _district,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.districtLabel,
                  hintText: l10n.districtHint,
                ),
                validator: (v) => ProfileValidation.isValidDistrict(v ?? '')
                    ? null
                    : l10n.districtInvalid,
              ),
              const SizedBox(height: 14),
              Directionality(
                textDirection: TextDirection.ltr,
                child: TextFormField(
                  initialValue: phone == null
                      ? ''
                      : MoroccanPhone.format(phone),
                  enabled: false,
                  decoration: InputDecoration(
                    labelText: l10n.phoneReadOnlyLabel,
                  ),
                ),
              ),
              if (showTrades) ...[
                const SizedBox(height: 24),
                Text(l10n.tradesLabel, style: text.titleMedium),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final trade in Trade.values)
                      FilterChip(
                        key: Key('trade-${trade.id}'),
                        avatar: Icon(trade.icon, size: 18),
                        label: Text(trade.label(l10n)),
                        selected: _trades.contains(trade),
                        onSelected: (on) => setState(() {
                          on ? _trades.add(trade) : _trades.remove(trade);
                          _showTradesError = false;
                        }),
                      ),
                  ],
                ),
                if (_showTradesError) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.tradesInvalid,
                    style: text.bodySmall?.copyWith(color: colors.error),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 20,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.artisanPendingNote,
                        style: text.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 28),
              FilledButton(
                key: const Key('save-profile'),
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(widget.isCreate ? l10n.finishSignUp : l10n.save),
              ),
              if (!widget.isCreate &&
                  (ref.watch(isAdminProvider).value ?? false)) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const Key('open-admin'),
                  icon: const Icon(Icons.admin_panel_settings_outlined),
                  label: Text(l10n.adminMode),
                  onPressed: () => context.push(AppRoutes.admin),
                ),
              ],
              if (!widget.isCreate) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const Key('sign-out'),
                  icon: const Icon(Icons.logout),
                  label: Text(l10n.signOut),
                  onPressed: () async {
                    // Plus de notifications sur ce téléphone pour ce compte.
                    final uid = ref.read(authRepositoryProvider).currentUid;
                    if (uid != null) {
                      try {
                        await ref
                            .read(userRepositoryProvider)
                            .saveDevice(
                              uid,
                              token: null,
                              locale: ref.read(localeProvider).languageCode,
                            );
                      } catch (_) {}
                    }
                    ref.read(phoneAuthControllerProvider.notifier).reset();
                    await ref.read(authRepositoryProvider).signOut();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
