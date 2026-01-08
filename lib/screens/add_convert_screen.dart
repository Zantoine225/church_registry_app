import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/convert_model.dart';
import '../providers/convert_provider.dart';
import '../services/auth_service.dart';
import '../utils/date_formatter.dart';

class AddConvertScreen extends StatefulWidget {
  final dynamic convert;
  const AddConvertScreen({super.key, this.convert});

  @override
  State<AddConvertScreen> createState() => _AddConvertScreenState();
}

class _AddConvertScreenState extends State<AddConvertScreen> {
  final _formKey = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _phone = TextEditingController();
  final _location = TextEditingController();
  final _provenance = TextEditingController();
  final _responsible = TextEditingController();
  DateTime? _dob;
  String _status = 'nouveau';

  @override
  void initState() {
    super.initState();
    // if editing, prefill fields
    final c = widget.convert;
    if (c != null) {
      _first.text = c.firstName ?? '';
      _last.text = c.lastName ?? '';
      _phone.text = c.phone ?? '';
      _location.text = c.location ?? '';
      _provenance.text = c.provenance ?? '';
      _responsible.text = c.responsibleName ?? '';
      _dob = c.dob;
      _status = c.status ?? 'nouveau';
    }
  }

  @override
  Widget build(BuildContext context) {
    final convertProvider = Provider.of<ConvertProvider>(context, listen: false);
    final auth = Provider.of<AuthService>(context, listen: false);
    final recordedBy = auth.currentUser?.email ?? auth.currentUser?.uid ?? 'inconnu';
    final isEditing = widget.convert != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier le converti' : 'Ajouter un nouveau converti'),
        actions: isEditing ? [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Confirmer la suppression'),
                  content: const Text('Voulez-vous vraiment supprimer ce converti ?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Annuler'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('Supprimer'),
                    ),
                  ],
                ),
              );
              if (confirm == true && widget.convert?.id != null) {
                await convertProvider.deleteConvert(widget.convert!.id!);
                if (mounted) {
                  Navigator.of(context).pop(); // Fermer le formulaire
                  Navigator.of(context).pop(); // Retourner à la liste
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Converti supprimé avec succès'),
                      duration: Duration(seconds: 2),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
          ),
        ] : null,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _first,
                decoration: const InputDecoration(labelText: 'Nom'),
                textInputAction: TextInputAction.next,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Le nom est requis';
                  if (v.trim().length < 2) return 'Le nom doit contenir au moins 2 caractères';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _last,
                decoration: const InputDecoration(labelText: 'Prénom'),
                textInputAction: TextInputAction.next,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Le prénom est requis';
                  if (v.trim().length < 2) return 'Le prénom doit contenir au moins 2 caractères';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _dob ?? DateTime(2000),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  if (d != null) setState(() => _dob = d);
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date de naissance',
                    prefixIcon: Icon(Icons.calendar_today),
                    suffixIcon: Icon(Icons.arrow_drop_down),
                  ),
                  child: Text(
                    _dob == null 
                      ? 'Sélectionnez une date' 
                      : DateFormatter.formatDate(_dob!),
                    style: TextStyle(
                      color: _dob == null ? Colors.grey[600] : Colors.black87,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                    child: TextFormField(
                  controller: _phone,
                  decoration: const InputDecoration(labelText: 'Téléphone'),
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Le téléphone est requis';
                    final cleanPhone = v.trim().replaceAll(RegExp(r'[\s\-()]'), '');
                    if (cleanPhone.length != 10 || !RegExp(r'^[0-9]{10}$').hasMatch(cleanPhone)) {
                      return 'Le numéro doit contenir exactement 10 chiffres';
                    }
                    return null;
                  },
                )),
                const SizedBox(width: 12),
                Expanded(
                    child: TextFormField(
                  controller: _location,
                  decoration: const InputDecoration(labelText: 'Lieu de résidence'),
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Le lieu de résidence est requis';
                    return null;
                  },
                )),
              ]),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _status,
                items: const [
                DropdownMenuItem(value: 'baptisé', child: Text('Baptisé')),
                DropdownMenuItem(value: 'nouveau', child: Text('Nouveau')),
                DropdownMenuItem(value: 'en suivi', child: Text('En suivi')),
                DropdownMenuItem(value: 'natif', child: Text('Natif')),
              ], onChanged: (v) => setState(() => _status = v ?? 'nouveau'), decoration: const InputDecoration(labelText: 'Statut'), validator: (v) {
                  if (v == null || v.isEmpty) return 'Choisir un statut';
                  return null;
                }),
              const SizedBox(height: 16),
              TextFormField(controller: _provenance, decoration: const InputDecoration(labelText: 'Provenance')),
              const SizedBox(height: 16),
              TextFormField(
                controller: _responsible,
                decoration: const InputDecoration(labelText: 'Nom du responsable'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Le nom du responsable est requis';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  if (_dob != null && _dob!.isAfter(DateTime.now())) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('La date de naissance ne peut pas être dans le futur')));
                    return;
                  }
                  final existing = widget.convert;
                  final model = ConvertModel(
                    id: existing?.id,
                    firstName: _first.text.trim(),
                    lastName: _last.text.trim(),
                    dob: _dob,
                    location: _location.text.trim(),
                    phone: _phone.text.trim(),
                    status: _status,
                    provenance: _provenance.text.trim(),
                    responsibleName: _responsible.text.trim(),
                    recordedBy: existing?.recordedBy ?? recordedBy,
                    recordedAt: existing?.recordedAt ?? DateTime.now(),
                  );

                  if (existing != null && existing.id != null) {
                    await convertProvider.updateConvert(model);
                    if (mounted) {
                      Navigator.of(context).pop(); // Retour à l'écran précédent
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Converti mis à jour avec succès'),
                          duration: Duration(seconds: 2),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  } else {
                    await convertProvider.addConvert(model);
                    if (mounted) {
                      Navigator.of(context).pop(); // Retour à l'écran précédent
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Converti ajouté avec succès'),
                          duration: Duration(seconds: 2),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  }
                },
                child: Text(widget.convert != null ? 'Mettre à jour' : 'Enregistrer'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
