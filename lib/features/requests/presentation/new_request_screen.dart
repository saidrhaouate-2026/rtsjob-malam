import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/session_redirect.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../profile/domain/app_user.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../trades/domain/trade.dart';
import '../data/location_service.dart';
import '../domain/service_request.dart';
import 'request_providers.dart';
import 'request_widgets.dart';
import '../../media/presentation/media_providers.dart';
import '../../media/presentation/media_widgets.dart';
import '../../../shared/widgets/error_snackbar.dart';

enum _WhenChoice { now, today, schedule }

/// Nouvelle demande (écran 2). Photos et vocal : ajoutés avec Firebase Storage.
class NewRequestScreen extends ConsumerStatefulWidget {
  const NewRequestScreen({
    super.key,
    this.initialTrade,
    this.urgent = false,
    this.initialDescription,
    this.fromRequestId,
  });

  final Trade? initialTrade;
  final bool urgent;

  /// Texte tapé dans la recherche de l'accueil.
  final String? initialDescription;

  /// Demande annulée à republier : on reprend son adresse et son prix.
  final String? fromRequestId;

  @override
  ConsumerState<NewRequestScreen> createState() => _NewRequestScreenState();
}

class _NewRequestScreenState extends ConsumerState<NewRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _description = TextEditingController(
    text: widget.initialDescription ?? '',
  );
  final _address = TextEditingController();
  final _price = TextEditingController();

  late Trade? _trade = widget.initialTrade;
  _WhenChoice _when = _WhenChoice.now;
  DateTime? _scheduledAt;
  GeoLocation? _location;
  MediaDraft _media = const MediaDraft();

  bool _locating = false;
  bool _sending = false;
  bool _showTradeError = false;
  String? _addressError;
  String? _scheduleError;

  @override
  void initState() {
    super.initState();
    final from = widget.fromRequestId;
    if (from != null) {
      ref.read(requestProvider(from).future).then((old) {
        if (old == null || !mounted) return;
        setState(() {
          _trade ??= old.trade;
          if (_description.text.isEmpty) _description.text = old.description;
          _address.text = old.address;
          _location = old.location;
          if (old.clientPrice != null) _price.text = '${old.clientPrice}';
        });
      });
    }
  }

  @override
  void dispose() {
    _description.dispose();
    _address.dispose();
    _price.dispose();
    super.dispose();
  }

  String _locationMessage(AppLocalizations l10n, LocationFailure f) =>
      switch (f) {
        LocationFailure.serviceDisabled => l10n.locationServiceDisabled,
        LocationFailure.permissionDenied => l10n.locationPermissionDenied,
        LocationFailure.unavailable => l10n.locationUnavailable,
      };

  Future<void> _useMyLocation() async {
    final l10n = AppLocalizations.of(context);
    final service = ref.read(locationServiceProvider);
    setState(() {
      _locating = true;
      _addressError = null;
    });
    try {
      final position = await service.currentPosition();
      final address = await service.addressFor(position);
      if (!mounted) return;
      setState(() {
        _location = position;
        if (address != null) _address.text = address;
      });
    } on LocationException catch (e) {
      if (mounted) {
        setState(() => _addressError = _locationMessage(l10n, e.failure));
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _pickSchedule() async {
    final now = ref.read(clockProvider)();
    final initial = _scheduledAt ?? now.add(const Duration(hours: 2));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 29)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    setState(() {
      _when = _WhenChoice.schedule;
      _scheduledAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      _scheduleError = null;
    });
  }

  RequestWhen get _requestWhen => switch (_when) {
    _WhenChoice.now => const WhenNow(),
    _WhenChoice.today => const WhenToday(),
    _WhenChoice.schedule => WhenScheduled(_scheduledAt!),
  };

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final now = ref.read(clockProvider)();

    final formOk = _formKey.currentState!.validate();
    final scheduleOk =
        _when != _WhenChoice.schedule ||
        (_scheduledAt != null &&
            RequestValidation.isValidSchedule(_scheduledAt!, now));
    setState(() {
      _showTradeError = _trade == null;
      _scheduleError = scheduleOk ? null : l10n.scheduleInvalid;
      _addressError = null;
    });
    if (!formOk || !scheduleOk || _trade == null) return;

    setState(() => _sending = true);
    try {
      // Adresse tapée à la main : on cherche sa position.
      final location =
          _location ??
          await ref
              .read(locationServiceProvider)
              .locate(
                _address.text,
                city: ref.read(currentUserProvider).value?.city ?? launchCity,
              );
      if (location == null) {
        setState(() => _addressError = l10n.addressNotFound);
        return;
      }
      final id = await ref
          .read(requestRepositoryProvider)
          .create(
            RequestDraft(
              trade: _trade!,
              description: _description.text,
              address: _address.text,
              location: location,
              when: _requestWhen,
              clientPrice: RequestValidation.parsePrice(_price.text),
            ),
            clientId: ref.read(authRepositoryProvider).currentUid!,
          );
      // Photos et vocal : envoyés après la création de la demande (les règles
      // Storage vérifient que la demande existe et appartient au client).
      if (!_media.isEmpty) {
        try {
          final storage = ref.read(mediaStorageProvider);
          final photos = <String>[
            for (var i = 0; i < _media.photos.length; i++)
              await storage.upload(
                id,
                'photo_$i.jpg',
                _media.photos[i],
                'image/jpeg',
              ),
          ];
          final voice = _media.voicePath == null
              ? null
              : await storage.upload(
                  id,
                  'vocal.m4a',
                  _media.voicePath!,
                  'audio/mp4',
                );
          await ref
              .read(requestRepositoryProvider)
              .attachMedia(id, photos: photos, voicePath: voice);
        } catch (e) {
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.mediaUploadError)),
          );
        }
      }
      if (mounted) context.pushReplacement(AppRoutes.clientRequest(id));
    } catch (e) {
      String? detail;
      if (errorCode(e) == 'permission-denied') {
        detail = await ref
            .read(requestRepositoryProvider)
            .diagnoseCreateFailure(
              ref.read(authRepositoryProvider).currentUid ?? '',
            );
      }
      showErrorSnackBar(messenger, l10n.requestSendError, e, detail: detail);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Text(title, style: text.titleMedium),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.urgent ? l10n.urgentHelp : l10n.newRequestTitle),
      ),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          // Tous les champs restent construits pour être vérifiés.
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ---------- Métier ----------
                section(l10n.tradeLabel),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in Trade.values)
                      ChoiceChip(
                        key: Key('pick-${t.id}'),
                        showCheckmark: false,
                        avatar: Icon(t.icon, size: 18),
                        label: Text(t.label(l10n)),
                        selected: _trade == t,
                        onSelected: (_) => setState(() {
                          _trade = t;
                          _showTradeError = false;
                        }),
                      ),
                  ],
                ),
                if (_showTradeError)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      l10n.tradesInvalid,
                      style: text.bodySmall?.copyWith(color: colors.error),
                    ),
                  ),

                // ---------- Description ----------
                section(l10n.descriptionLabel),
                TextFormField(
                  key: const Key('description-field'),
                  controller: _description,
                  minLines: 3,
                  maxLines: 6,
                  maxLength: RequestValidation.descriptionMax,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(hintText: l10n.descriptionHint),
                  validator: (v) =>
                      RequestValidation.isValidDescription(v ?? '')
                      ? null
                      : l10n.descriptionInvalid,
                ),
                const SizedBox(height: 4),
                MediaInput(
                  value: _media,
                  onChanged: (m) => setState(() => _media = m),
                ),

                // ---------- Adresse ----------
                section(l10n.addressLabel),
                TextFormField(
                  key: const Key('address-field'),
                  controller: _address,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: l10n.addressHint,
                    prefixIcon: Icon(
                      _location != null
                          ? Icons.my_location
                          : Icons.place_outlined,
                      color: _location != null ? colors.primary : null,
                    ),
                    errorText: _addressError,
                    errorMaxLines: 3,
                  ),
                  validator: (v) => RequestValidation.isValidAddress(v ?? '')
                      ? null
                      : l10n.addressInvalid,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    key: const Key('use-location'),
                    onPressed: _locating ? null : _useMyLocation,
                    icon: _locating
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location),
                    label: Text(l10n.useMyLocation),
                  ),
                ),

                // ---------- Quand ----------
                section(l10n.whenLabel),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(l10n.whenNow),
                      selected: _when == _WhenChoice.now,
                      onSelected: (_) => setState(() {
                        _when = _WhenChoice.now;
                        _scheduleError = null;
                      }),
                    ),
                    ChoiceChip(
                      label: Text(l10n.whenToday),
                      selected: _when == _WhenChoice.today,
                      onSelected: (_) => setState(() {
                        _when = _WhenChoice.today;
                        _scheduleError = null;
                      }),
                    ),
                    ChoiceChip(
                      key: const Key('when-schedule'),
                      avatar: const Icon(Icons.event, size: 18),
                      label: Text(
                        _when == _WhenChoice.schedule && _scheduledAt != null
                            ? formatDateTime(context, _scheduledAt!)
                            : l10n.whenSchedule,
                      ),
                      selected: _when == _WhenChoice.schedule,
                      onSelected: (_) => _pickSchedule(),
                    ),
                  ],
                ),
                if (_scheduleError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _scheduleError!,
                      style: text.bodySmall?.copyWith(color: colors.error),
                    ),
                  ),

                // ---------- Prix ----------
                section(l10n.priceLabel),
                TextFormField(
                  key: const Key('price-field'),
                  controller: _price,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  decoration: InputDecoration(
                    hintText: l10n.priceHint,
                    suffixText: l10n.currencyDh,
                  ),
                  validator: (v) => RequestValidation.isValidPriceInput(v ?? '')
                      ? null
                      : l10n.priceInvalid,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.priceNote,
                  style: text.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  key: const Key('send-request'),
                  onPressed: _sending ? null : _submit,
                  icon: _sending
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  label: Text(l10n.sendRequest),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
