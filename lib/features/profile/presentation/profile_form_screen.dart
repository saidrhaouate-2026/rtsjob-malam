import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/language_sheet.dart';
import '../../auth/domain/phone_number.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../trades/domain/trade.dart';
import '../domain/app_user.dart';
import '../domain/moroccan_city.dart';

import '../../artisan/presentation/artisan_providers.dart';
import '../../media/presentation/media_providers.dart';
import '../../media/presentation/user_avatar.dart';
import 'profile_providers.dart';
import '../../../core/settings/app_settings.dart';
import '../../admin/presentation/admin_providers.dart';
import '../../../core/router/session_redirect.dart';
import '../../../shared/widgets/error_snackbar.dart';
import '../../tracking/presentation/tracking_widgets.dart' show openExternal;
import '../../auth/presentation/password_screens.dart';
import 'terms_widgets.dart';
import '../../invite/presentation/invite.dart';

/// Politique de confidentialité (hébergée sur Firebase Hosting).
final privacyPolicyUri = Uri.parse(
  'https://malam-a1f50.web.app/confidentialite',
);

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
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _password = TextEditingController();
  final _passwordConfirm = TextEditingController();

  /// Numéro saisi à la main (compte Google : pas de numéro vérifié par SMS).
  final _phoneInput = TextEditingController();
  bool _termsAccepted = false;
  bool _showTermsError = false;
  final _district = TextEditingController();
  final Set<Trade> _trades = {};
  String _city = launchCity;
  bool _showTradesError = false;
  bool _saving = false;
  bool _photoBusy = false;

  @override
  void initState() {
    super.initState();
    if (!widget.isCreate) {
      final user = ref.read(currentUserProvider).value;
      _firstName.text = user?.firstName ?? '';
      _lastName.text = user?.lastName ?? '';
      _district.text = user?.district ?? '';
      final city = MoroccanCity.fromId(user?.city);
      if (city != null) _city = city.id;
      _trades.addAll(ref.read(currentArtisanProvider).value?.trades ?? []);
    }
  }

  bool get _isArtisan => _role == UserRole.artisan;

  Future<void> _deleteAccount() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteAccountTitle),
        content: Text(l10n.deleteAccountBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            key: const Key('confirm-delete-account'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.deleteAccountConfirm),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final uid = ref.read(authRepositoryProvider).currentUid;
    if (uid == null) return;
    try {
      await ref.read(userRepositoryProvider).requestDeletion(uid);
      messenger.showSnackBar(SnackBar(content: Text(l10n.deleteAccountDone)));
      ref.read(phoneAuthControllerProvider.notifier).reset();
      await ref.read(authRepositoryProvider).signOut();
    } catch (e) {
      showErrorSnackBar(messenger, l10n.saveError, e);
    }
  }

  Future<void> _changePhoto({required bool remove}) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    String? path;
    if (!remove) {
      final camera = await askPhotoSource(context, keyPrefix: 'avatar');
      if (camera == null || !mounted) return;
      final local = await ref
          .read(mediaCaptureProvider)
          .pickPhoto(camera: camera);
      if (local == null || !mounted) return;
      setState(() => _photoBusy = true);
      try {
        path = await ref
            .read(mediaStorageProvider)
            .uploadAvatar(
              user.uid,
              'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg',
              local,
            );
      } catch (e) {
        showErrorSnackBar(messenger, l10n.saveError, e);
        if (mounted) setState(() => _photoBusy = false);
        return;
      }
    }
    try {
      await ref.read(userRepositoryProvider).setPhoto(user.uid, path);
    } catch (e) {
      showErrorSnackBar(messenger, l10n.saveError, e);
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _password.dispose();
    _passwordConfirm.dispose();
    _phoneInput.dispose();
    _district.dispose();
    super.dispose();
  }

  UserRole get _role => widget.isCreate
      ? (ref.read(pendingRoleProvider) ?? UserRole.client)
      : (ref.read(currentUserProvider).value?.role ?? UserRole.client);

  /// Inscription avec Google : le numéro est saisi, pas de mot de passe.
  bool get _google =>
      widget.isCreate && ref.read(authRepositoryProvider).usesGoogle;

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final formOk = _formKey.currentState!.validate();
    final needsTrades = _isArtisan && _trades.isEmpty;
    final needsTerms = widget.isCreate && !_termsAccepted;
    setState(() {
      _showTradesError = needsTrades;
      _showTermsError = needsTerms;
    });
    if (!formOk || needsTrades || needsTerms) return;

    setState(() => _saving = true);
    final repo = ref.read(userRepositoryProvider);
    try {
      if (widget.isCreate) {
        final auth = ref.read(authRepositoryProvider);
        // Le mot de passe d'abord : les prochaines connexions se feront
        // avec le numéro et ce mot de passe, sans SMS.
        if (!_google) await auth.setPassword(_password.text);
        final phone = _google
            ? MoroccanPhone.normalize(_phoneInput.text)!
            : auth.currentPhone ?? '';
        await repo.createProfile(
          AppUser(
            uid: auth.currentUid!,
            role: _role,
            name: ProfileValidation.fullName(_firstName.text, _lastName.text),
            firstName: _firstName.text.trim(),
            lastName: _lastName.text.trim(),
            phone: phone,
            city: _city,
            district: _district.text.trim(),
          ),
          trades: [
            for (final t in Trade.values)
              if (_trades.contains(t)) t,
          ],
        );
        ref.read(passwordResetProvider.notifier).set(false);
        // La navigation vers l'accueil se fait automatiquement.
      } else {
        final user = ref.read(currentUserProvider).value!;
        await repo.updateProfile(
          user.copyWith(
            firstName: _firstName.text.trim(),
            lastName: _lastName.text.trim(),
            city: _city,
            district: _district.text.trim(),
          ),
        );
        final artisan = ref.read(currentArtisanProvider).value;
        final trades = [
          for (final t in Trade.values)
            if (_trades.contains(t)) t,
        ];
        if (_isArtisan &&
            artisan != null &&
            (artisan.trades.length != trades.length ||
                !artisan.trades.every(_trades.contains))) {
          await ref
              .read(artisanRepositoryProvider)
              .updateTrades(artisan.uid, trades);
        }
        messenger.showSnackBar(SnackBar(content: Text(l10n.saved)));
        if (mounted && context.canPop()) context.pop();
      }
    } catch (e) {
      String? detail;
      if (widget.isCreate && errorCode(e) == 'permission-denied') {
        final auth = ref.read(authRepositoryProvider);
        detail = await repo.diagnoseWriteFailure(
          auth.currentUid ?? '',
          phoneSent: _google
              ? '${MoroccanPhone.normalize(_phoneInput.text)} (Google)'
              : auth.currentPhone ?? '(vide)',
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
    final showTrades = _isArtisan;
    final google = _google;
    final lang = Localizations.localeOf(context).languageCode;
    final me = widget.isCreate ? null : ref.watch(currentUserProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isCreate ? l10n.profileTitle : l10n.myProfile),
        actions: const [LanguageButton(), SizedBox(width: 4)],
      ),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          // Tous les champs restent construits (et donc vérifiés à
          // l'enregistrement), même ceux qui sont hors de l'écran.
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (me != null) ...[
                  Center(
                    child: UserAvatar(
                      key: const Key('profile-avatar'),
                      name: me.name,
                      photoPath: me.photoUrl,
                      radius: 44,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.profilePhoto,
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton.icon(
                        key: const Key('change-photo'),
                        onPressed: _photoBusy
                            ? null
                            : () => _changePhoto(remove: false),
                        icon: _photoBusy
                            ? const SizedBox.square(
                                dimension: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.photo_camera_outlined),
                        label: Text(
                          me.photoUrl == null
                              ? l10n.addPhoto
                              : l10n.changePhoto,
                        ),
                      ),
                      if (me.photoUrl != null)
                        TextButton.icon(
                          key: const Key('remove-photo'),
                          onPressed: _photoBusy
                              ? null
                              : () => _changePhoto(remove: true),
                          icon: const Icon(Icons.delete_outline),
                          label: Text(l10n.removePhoto),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  key: const Key('first-name-field'),
                  controller: _firstName,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.givenName],
                  decoration: InputDecoration(labelText: l10n.firstNameLabel),
                  validator: (v) => ProfileValidation.isValidNamePart(v ?? '')
                      ? null
                      : l10n.namePartInvalid,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('last-name-field'),
                  controller: _lastName,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.familyName],
                  decoration: InputDecoration(labelText: l10n.lastNameLabel),
                  validator: (v) => ProfileValidation.isValidNamePart(v ?? '')
                      ? null
                      : l10n.namePartInvalid,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  key: const Key('city-field'),
                  initialValue: _city,
                  isExpanded: true,
                  menuMaxHeight: 420,
                  decoration: InputDecoration(labelText: l10n.cityLabel),
                  items: [
                    for (final c in MoroccanCity.all)
                      DropdownMenuItem(value: c.id, child: Text(c.label(lang))),
                  ],
                  onChanged: (v) => setState(() => _city = v ?? _city),
                  validator: (v) =>
                      MoroccanCity.fromId(v) == null ? l10n.cityInvalid : null,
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
                if (google)
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: TextFormField(
                      key: const Key('profile-phone-field'),
                      controller: _phoneInput,
                      keyboardType: TextInputType.phone,
                      autofillHints: const [
                        AutofillHints.telephoneNumberNational,
                      ],
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9 +]')),
                        LengthLimitingTextInputFormatter(17),
                      ],
                      validator: (v) => MoroccanPhone.normalize(v ?? '') == null
                          ? l10n.errorInvalidPhone
                          : null,
                      decoration: InputDecoration(
                        labelText: l10n.phoneForCallsLabel,
                        hintText: l10n.phoneHint,
                        helperText: l10n.phoneForCallsHelp,
                        helperMaxLines: 3,
                        errorMaxLines: 2,
                        prefixIcon: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 16,
                            end: 8,
                          ),
                          child: Text(
                            MoroccanPhone.countryCode,
                            style: text.titleMedium,
                          ),
                        ),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 0,
                          minHeight: 0,
                        ),
                      ),
                    ),
                  )
                else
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
                  Text(
                    widget.isCreate ? l10n.tradesLabel : l10n.myTrades,
                    style: text.titleMedium,
                  ),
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
                  if (widget.isCreate) ...[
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
                ],
                if (widget.isCreate && !google) ...[
                  const SizedBox(height: 24),
                  Text(l10n.passwordLabel, style: text.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    l10n.passwordExplain,
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  PasswordField(
                    key: const Key('password-field'),
                    controller: _password,
                    label: l10n.passwordLabel,
                    validator: (v) => validatePassword(l10n, v),
                  ),
                  const SizedBox(height: 14),
                  PasswordField(
                    key: const Key('password-confirm-field'),
                    controller: _passwordConfirm,
                    label: l10n.passwordConfirmLabel,
                    validator: (v) =>
                        v == _password.text ? null : l10n.passwordMismatch,
                  ),
                ],
                if (widget.isCreate) ...[
                  const SizedBox(height: 16),
                  TermsCheckbox(
                    value: _termsAccepted,
                    showError: _showTermsError,
                    onChanged: (v) => setState(() {
                      _termsAccepted = v;
                      _showTermsError = false;
                    }),
                  ),
                ],
                if (!widget.isCreate) ...[
                  const SizedBox(height: 24),
                  Text(l10n.themeLabel, style: text.titleMedium),
                  const SizedBox(height: 10),
                  SegmentedButton<ThemeChoice>(
                    key: const Key('theme-choice'),
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: ThemeChoice.auto,
                        icon: const Icon(Icons.brightness_auto_outlined),
                        label: Text(l10n.themeAuto),
                      ),
                      ButtonSegment(
                        value: ThemeChoice.light,
                        icon: const Icon(Icons.light_mode_outlined),
                        label: Text(l10n.themeLight),
                      ),
                      ButtonSegment(
                        value: ThemeChoice.dark,
                        icon: const Icon(Icons.dark_mode_outlined),
                        label: Text(l10n.themeDark),
                      ),
                    ],
                    selected: {ref.watch(themeChoiceProvider)},
                    onSelectionChanged: (s) =>
                        ref.read(themeChoiceProvider.notifier).set(s.first),
                  ),
                  if (ref.watch(themeChoiceProvider) == ThemeChoice.auto) ...[
                    const SizedBox(height: 6),
                    Text(
                      l10n.themeAutoHint,
                      style: text.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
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
                  const SizedBox(height: 4),
                  TextButton.icon(
                    key: const Key('invite-friends'),
                    icon: const Icon(Icons.person_add_alt_1),
                    label: Text(l10n.inviteTitle),
                    onPressed: () => shareInvite(
                      context,
                      ref,
                      artisan: _role == UserRole.artisan,
                    ),
                  ),
                  TextButton.icon(
                    key: const Key('open-blocked'),
                    icon: const Icon(Icons.block),
                    label: Text(l10n.blockedUsersTitle),
                    onPressed: () => context.push(AppRoutes.blockedUsers),
                  ),
                  if (!ref.watch(authRepositoryProvider).usesGoogle)
                    TextButton.icon(
                      key: const Key('change-password'),
                      icon: const Icon(Icons.lock_outline),
                      label: Text(l10n.changePassword),
                      onPressed: () => context.push(AppRoutes.changePassword),
                    ),
                  TextButton.icon(
                    key: const Key('privacy-policy'),
                    icon: const Icon(Icons.privacy_tip_outlined),
                    label: Text(l10n.privacyPolicy),
                    onPressed: () => openExternal(context, privacyPolicyUri),
                  ),
                  TextButton.icon(
                    key: const Key('delete-account'),
                    style: TextButton.styleFrom(foregroundColor: colors.error),
                    icon: const Icon(Icons.delete_forever_outlined),
                    label: Text(l10n.deleteAccount),
                    onPressed: _deleteAccount,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
