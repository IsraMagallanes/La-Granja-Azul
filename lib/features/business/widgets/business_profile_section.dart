import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/error_mapper.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/form_kit.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../auth/controllers/auth_providers.dart';
import '../../auth/models/session_state.dart';
import '../../menu/controllers/menu_providers.dart';
import '../controllers/business_providers.dart';
import '../models/business_profile.dart';
import '../services/business_service.dart';

/// «Información comercial» en Configuración. Solo la ve y la edita el
/// Superadmin (dueño); para el resto de roles no se construye. No hay campo de
/// nombre comercial: la identidad de La Granja Azul es fija.
class BusinessProfileSection extends ConsumerStatefulWidget {
  const BusinessProfileSection({super.key});

  @override
  ConsumerState<BusinessProfileSection> createState() =>
      _BusinessProfileSectionState();
}

class _BusinessProfileSectionState
    extends ConsumerState<BusinessProfileSection> {
  final _form = GlobalKey<FormState>();
  final _ruc = TextEditingController();
  final _legalName = TextEditingController();
  final _description = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _whatsapp = TextEditingController();
  final _email = TextEditingController();
  final _hours = TextEditingController();
  final _story = TextEditingController();
  final _mission = TextEditingController();
  final _vision = TextEditingController();
  final _social = {
    for (final n in SocialNetwork.values) n: TextEditingController(),
  };

  bool _loaded = false; // el formulario se llena una sola vez con lo guardado
  bool _busy = false;
  String? _error;
  String? _notice;
  Uint8List? _newLogo; // elegido, aún sin guardar
  bool _removeLogo = false;

  List<TextEditingController> get _all => [
    _ruc,
    _legalName,
    _description,
    _address,
    _phone,
    _whatsapp,
    _email,
    _hours,
    _story,
    _mission,
    _vision,
    ..._social.values,
  ];

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(BusinessProfile p) {
    _ruc.text = p.ruc;
    _legalName.text = p.legalName;
    _description.text = p.description;
    _address.text = p.address;
    _phone.text = p.phone;
    _whatsapp.text = p.whatsapp;
    _email.text = p.email;
    _hours.text = p.hours;
    _story.text = p.story;
    _mission.text = p.mission;
    _vision.text = p.vision;
    for (final n in SocialNetwork.values) {
      _social[n]!.text = p.social[n] ?? '';
    }
  }

  BusinessProfile _draft() => BusinessProfile(
    ruc: _ruc.text,
    legalName: _legalName.text,
    description: _description.text,
    address: _address.text,
    phone: _phone.text,
    whatsapp: _whatsapp.text,
    email: _email.text,
    hours: _hours.text,
    social: {for (final e in _social.entries) e.key: e.value.text},
    story: _story.text,
    mission: _mission.text,
    vision: _vision.text,
  );

  Future<void> _pickLogo() async {
    try {
      final bytes = await ref.read(dishPhotoPickerProvider).pick();
      if (bytes == null || !mounted) return;
      setState(() {
        _newLogo = bytes;
        _removeLogo = false;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = ErrorMapper.map(e).message);
    }
  }

  Future<void> _save(BusinessService service) async {
    final session = ref.read(sessionProvider).value;
    if (session is! Authenticated || _busy) return;
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    final saved = context.l10n.businessGuardado;
    try {
      final clean = await service.save(
        session.user,
        _draft(),
        logo: _newLogo,
        removeLogo: _removeLogo,
      );
      if (!mounted) return;
      _fill(clean); // muestra lo normalizado (WhatsApp, enlaces)
      setState(() {
        _newLogo = null;
        _removeLogo = false;
        _notice = saved;
      });
    } catch (e) {
      if (mounted) setState(() => _error = ErrorMapper.map(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).value;
    final service = ref.watch(businessServiceProvider);
    if (session is! Authenticated ||
        !BusinessService.canEdit(session.user) ||
        service == null) {
      return const SizedBox.shrink();
    }
    final l = context.l10n;
    final stored = ref.watch(businessProfileProvider);
    if (!_loaded && stored.hasValue) {
      _loaded = true;
      _fill(stored.requireValue);
    }
    final storedLogo = ref.watch(businessLogoProvider).value;
    final shownLogo = _removeLogo ? null : (_newLogo ?? storedLogo);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: PanelCard(
        title: l.businessTitulo,
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.businessSubtitulo,
                style: TextStyle(color: AppColors.inkMuted, height: 1.4),
              ),
              const SizedBox(height: 16),
              FormSection(
                title: l.businessLogo,
                subtitle: l.businessLogoAyuda,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          border: Border.all(color: AppColors.line),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: shownLogo == null
                            ? Icon(
                                Icons.image_outlined,
                                color: AppColors.inkMuted,
                              )
                            : Padding(
                                padding: const EdgeInsets.all(6),
                                child: Image.memory(
                                  shownLogo,
                                  key: const ValueKey('business-logo-preview'),
                                  fit: BoxFit.contain,
                                ),
                              ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              key: const ValueKey('business-pick-logo'),
                              icon: const Icon(Icons.upload),
                              onPressed: _busy ? null : _pickLogo,
                              label: Text(l.businessCambiarLogo),
                            ),
                            if (shownLogo != null)
                              TextButton.icon(
                                key: const ValueKey('business-remove-logo'),
                                icon: const Icon(Icons.delete_outline),
                                onPressed: _busy
                                    ? null
                                    : () => setState(() {
                                        _newLogo = null;
                                        _removeLogo = true;
                                      }),
                                label: Text(l.businessQuitarLogo),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              FormSection(
                title: l.businessDatosLegales,
                children: [
                  FormRow(
                    flex: const [2, 3],
                    children: [
                      TextFormField(
                        key: const ValueKey('business-ruc'),
                        controller: _ruc,
                        keyboardType: TextInputType.number,
                        maxLength: 11,
                        decoration: InputDecoration(labelText: l.receiptRuc),
                        validator: BusinessValidation.ruc,
                      ),
                      TextFormField(
                        key: const ValueKey('business-legal-name'),
                        controller: _legalName,
                        maxLength: BusinessValidation.maxLegalName,
                        decoration: InputDecoration(
                          labelText: l.receiptRazonSocial,
                        ),
                        validator: BusinessValidation.legalName,
                      ),
                    ],
                  ),
                  TextFormField(
                    key: const ValueKey('business-description'),
                    controller: _description,
                    maxLines: 3,
                    maxLength: BusinessValidation.maxDescription,
                    decoration: InputDecoration(
                      labelText: l.businessDescripcion,
                    ),
                    validator: BusinessValidation.description,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              FormSection(
                title: l.businessContacto,
                children: [
                  TextFormField(
                    key: const ValueKey('business-address'),
                    controller: _address,
                    maxLength: BusinessValidation.maxAddress,
                    decoration: InputDecoration(labelText: l.businessDireccion),
                    validator: BusinessValidation.address,
                  ),
                  FormRow(
                    children: [
                      TextFormField(
                        key: const ValueKey('business-phone'),
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: l.businessTelefono,
                        ),
                        validator: BusinessValidation.phone,
                      ),
                      TextFormField(
                        key: const ValueKey('business-whatsapp'),
                        controller: _whatsapp,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: l.businessWhatsapp,
                          helperText: l.businessWhatsappAyuda,
                        ),
                        validator: BusinessValidation.whatsapp,
                      ),
                    ],
                  ),
                  TextFormField(
                    key: const ValueKey('business-email'),
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(labelText: l.businessCorreo),
                    validator: BusinessValidation.email,
                  ),
                  TextFormField(
                    key: const ValueKey('business-hours'),
                    controller: _hours,
                    maxLines: 3,
                    maxLength: BusinessValidation.maxHours,
                    decoration: InputDecoration(
                      labelText: l.businessHorarios,
                      helperText: l.businessHorariosAyuda,
                    ),
                    validator: BusinessValidation.hours,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              FormSection(
                title: l.businessRedes,
                subtitle: l.businessRedesAyuda,
                children: [
                  for (final n in SocialNetwork.values)
                    TextFormField(
                      key: ValueKey('business-social-${n.field}'),
                      controller: _social[n],
                      keyboardType: TextInputType.url,
                      decoration: InputDecoration(labelText: n.label),
                      validator: (v) => BusinessValidation.social(n, v),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              FormSection(
                title: l.businessQuienesSomos,
                subtitle: l.businessQuienesSomosAyuda,
                children: [
                  for (final (key, controller, label) in [
                    ('story', _story, l.publicHistoria),
                    ('mission', _mission, l.publicMision),
                    ('vision', _vision, l.publicVision),
                  ])
                    TextFormField(
                      key: ValueKey('business-$key'),
                      controller: controller,
                      maxLines: 4,
                      maxLength: BusinessValidation.maxLong,
                      decoration: InputDecoration(labelText: label),
                      validator: BusinessValidation.longText,
                    ),
                ],
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _error!,
                    key: const ValueKey('business-error'),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (_notice != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _notice!,
                    key: const ValueKey('business-saved'),
                    style: TextStyle(
                      color: AppColors.successFg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  key: const ValueKey('business-save'),
                  icon: const Icon(Icons.save_outlined),
                  onPressed: _busy ? null : () => _save(service),
                  label: Text(_busy ? l.businessGuardando : l.businessGuardar),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
