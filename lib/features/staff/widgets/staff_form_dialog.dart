import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/validators/validators.dart';
import '../../identity/controllers/identity_providers.dart';
import '../../identity/models/identity_models.dart';
import '../../roles/models/user_role.dart';
import '../models/document_type.dart';
import '../models/staff_draft.dart';
import '../models/staff_member.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/form_kit.dart';
import '../../../core/widgets/app_dropdown.dart';

/// Formulario de alta o edición. El documento (tipo y número) puede corregirse
/// también en edición; el correo es de solo lectura. La consulta de identidad
/// solo sugiere nombres y apellidos: nunca bloquea el registro manual.
class StaffFormDialog extends ConsumerStatefulWidget {
  const StaffFormDialog({
    super.key,
    required this.assignableRoles,
    this.existing,
  });

  final List<UserRole> assignableRoles;
  final StaffMember? existing;

  static Future<StaffDraft?> show(
    BuildContext context, {
    required List<UserRole> assignableRoles,
    StaffMember? existing,
  }) => showDialog<StaffDraft>(
    context: context,
    builder: (_) =>
        StaffFormDialog(assignableRoles: assignableRoles, existing: existing),
  );

  @override
  ConsumerState<StaffFormDialog> createState() => _StaffFormDialogState();
}

class _StaffFormDialogState extends ConsumerState<StaffFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nombres = TextEditingController(text: widget.existing?.nombres);
  late final _apellidos = TextEditingController(
    text: widget.existing?.apellidos,
  );
  late final _documento = TextEditingController(
    text: widget.existing?.documento,
  );
  late final _email = TextEditingController(text: widget.existing?.email);
  late final _celular = TextEditingController(text: widget.existing?.celular);
  late final _alterno = TextEditingController(
    text: widget.existing?.celularAlterno,
  );
  late DocumentType _type = widget.existing?.documentType ?? DocumentType.dni;
  late UserRole? _role =
      widget.existing?.role ??
      (widget.assignableRoles.isEmpty ? null : widget.assignableRoles.last);
  late DateTime _ingreso = widget.existing?.fechaIngreso ?? DateTime.now();

  bool get _editing => widget.existing != null;

  bool _looking = false;
  String? _lookupMessage;
  bool _lookupFailed = false;

  /// Último documento consultado con éxito: no se vuelve a consultar (cada
  /// consulta consume la cuota del plan).
  String? _lastLookup;

  @override
  void dispose() {
    for (final c in [
      _nombres,
      _apellidos,
      _documento,
      _email,
      _celular,
      _alterno,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _ingreso,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _ingreso = picked);
  }

  IdentityKind get _kind =>
      _type == DocumentType.dni ? IdentityKind.dni : IdentityKind.ce;

  Future<void> _lookup() async {
    final error = _type.validate(_documento.text);
    if (error != null) {
      setState(() {
        _lookupFailed = true;
        _lookupMessage = error;
      });
      return;
    }
    final key = '${_kind.name}:${_type.normalize(_documento.text)}';
    if (key == _lastLookup) {
      setState(() {
        _lookupFailed = false;
        _lookupMessage =
            'Este documento ya se consultó. Los datos siguen en el formulario.';
      });
      return;
    }
    setState(() {
      _looking = true;
      _lookupMessage = null;
    });
    try {
      final person = await ref
          .read(identityLookupServiceProvider)
          .lookup(_kind, _documento.text);
      if (!mounted) return;
      setState(() {
        _nombres.text = person.nombres;
        _apellidos.text = person.apellidos;
        _lastLookup = key;
        _lookupFailed = false;
        _lookupMessage =
            'Datos completados. Revísalos y corrígelos si hace falta.';
      });
    } on IdentityLookupException catch (e) {
      if (!mounted) return;
      setState(() {
        _lookupFailed = true;
        _lookupMessage = e.kind == IdentityFailureKind.invalidNumber
            ? e.message
            : '${e.message} Puedes completar los datos manualmente.';
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _lookupFailed = true;
        _lookupMessage =
            'No se pudo consultar. Puedes completar los datos manualmente.';
      });
    } finally {
      if (mounted) setState(() => _looking = false);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate() || _role == null) return;
    Navigator.pop(
      context,
      StaffDraft(
        nombres: _nombres.text.trim(),
        apellidos: _apellidos.text.trim(),
        documentType: _type,
        documento: _documento.text,
        email: _email.text,
        celular: _celular.text.trim(),
        celularAlterno: _alterno.text,
        role: _role!,
        fechaIngreso: _ingreso,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return AppDialog(
      icon: _editing ? Icons.edit_outlined : Icons.person_add_alt_1_outlined,
      title: Text(_editing ? 'Editar trabajador' : 'Nuevo trabajador'),
      subtitle: _editing
          ? 'Actualiza los datos del trabajador.'
          : 'Registra a una persona del equipo y asígnale un rol.',
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: FormStack(
              children: [
                FormSection(
                  title: 'Datos personales',
                  children: [
                    FormRow(
                      children: [
                        TextFormField(
                          controller: _nombres,
                          decoration: const InputDecoration(
                            labelText: 'Nombres',
                          ),
                          validator: (v) =>
                              Validators.persona(v, field: 'Los nombres'),
                        ),
                        TextFormField(
                          controller: _apellidos,
                          decoration: const InputDecoration(
                            labelText: 'Apellidos',
                          ),
                          validator: (v) =>
                              Validators.persona(v, field: 'Los apellidos'),
                        ),
                      ],
                    ),
                    FormRow(
                      flex: const [5, 6],
                      children: [
                        AppDropdown<DocumentType>(
                          isExpanded: true,
                          initialValue: _type,
                          decoration: const InputDecoration(
                            labelText: 'Tipo de documento',
                          ),
                          items: [
                            for (final t in DocumentType.values)
                              DropdownMenuItem(value: t, child: Text(t.label)),
                          ],
                          onChanged: (v) => setState(() {
                            _type = v!;
                            _lookupMessage = null;
                          }),
                        ),
                        TextFormField(
                          controller: _documento,
                          decoration: InputDecoration(
                            labelText: _type.label,
                            counterText: '',
                          ),
                          keyboardType: _type == DocumentType.dni
                              ? TextInputType.number
                              : TextInputType.text,
                          inputFormatters: _type == DocumentType.dni
                              ? digits
                              : null,
                          maxLength: _type == DocumentType.dni ? 8 : 12,
                          validator: _type.validate,
                        ),
                      ],
                    ),
                    if (_editing)
                      const InfoBanner(
                        'Corrige el documento solo si estaba mal registrado. '
                        'El trabajador conserva su historial.',
                      ),
                    if (ref
                        .watch(identityLookupServiceProvider)
                        .isAvailable(_kind))
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: _looking ? null : _lookup,
                          icon: _looking
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.search),
                          label: Text(
                            _looking
                                ? 'Consultando…'
                                : 'Consultar y completar nombres',
                          ),
                        ),
                      )
                    else
                      const InfoBanner(
                        'La consulta automática no está disponible. '
                        'Completa los datos manualmente.',
                      ),
                    if (_lookupMessage != null)
                      InfoBanner(
                        _lookupMessage!,
                        danger: _lookupFailed,
                        icon: _lookupFailed
                            ? Icons.error_outline
                            : Icons.check_circle_outline,
                      ),
                  ],
                ),
                FormSection(
                  title: 'Contacto',
                  subtitle: 'El correo es el acceso a la aplicación.',
                  children: [
                    TextFormField(
                      controller: _email,
                      enabled: !_editing,
                      decoration: const InputDecoration(
                        labelText: 'Correo',
                        prefixIcon: Icon(Icons.mail_outline),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.email,
                    ),
                    FormRow(
                      children: [
                        TextFormField(
                          controller: _celular,
                          decoration: const InputDecoration(
                            labelText: 'Celular',
                            prefixText: '+51 ',
                            counterText: '',
                          ),
                          keyboardType: TextInputType.phone,
                          inputFormatters: digits,
                          maxLength: 9,
                          validator: Validators.celular,
                        ),
                        TextFormField(
                          controller: _alterno,
                          decoration: const InputDecoration(
                            labelText: 'Celular alternativo (opcional)',
                            prefixText: '+51 ',
                            counterText: '',
                          ),
                          keyboardType: TextInputType.phone,
                          inputFormatters: digits,
                          maxLength: 9,
                          validator: Validators.celularOpcional,
                        ),
                      ],
                    ),
                  ],
                ),
                FormSection(
                  title: 'Puesto',
                  children: [
                    FormRow(
                      children: [
                        AppDropdown<UserRole>(
                          isExpanded: true,
                          initialValue: _role,
                          decoration: const InputDecoration(labelText: 'Rol'),
                          items: [
                            for (final r in widget.assignableRoles)
                              DropdownMenuItem(value: r, child: Text(r.label)),
                          ],
                          validator: (v) =>
                              v == null ? 'Selecciona un rol.' : null,
                          onChanged: (v) => setState(() => _role = v),
                        ),
                        PickerField(
                          label: 'Fecha de ingreso',
                          value: StaffMember.formatDate(_ingreso),
                          onTap: _pickDate,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Guardar')),
      ],
    );
  }
}
