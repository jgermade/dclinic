import 'package:material_ui/material_ui.dart';

/// Prototype 2: Long clinical intake form exercising keyboard traversal,
/// autocomplete, date picker, text paste, and IME input.
class ClinicalFormPrototype extends StatefulWidget {
  const ClinicalFormPrototype({super.key});

  @override
  State<ClinicalFormPrototype> createState() => _ClinicalFormPrototypeState();
}

class _ClinicalFormPrototypeState extends State<ClinicalFormPrototype> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _chiefComplaintController = TextEditingController();
  final _clinicalNotesController = TextEditingController();

  DateTime? _birthDate;
  String _selectedAllergy = '';
  String _selectedProcedure = '';
  bool _anticoagulants = false;
  bool _consentSigned = false;
  String _submissionSummary = 'Fill out the clinical form and press Save.';

  static const _allergyOptions = [
    'None known',
    'Penicillin / Amoxicillin',
    'Latex',
    'Lidocaine / Local anesthetics',
    'Ibuprofen / NSAIDs',
    'Chlorhexidine',
  ];

  static const _procedureOptions = [
    'Comprehensive oral examination',
    'Prophylaxis & scaling',
    'Composite restoration',
    'Endodontic therapy (root canal)',
    'Periodontal charting',
    'Dental implant consultation',
  ];

  @override
  void dispose() {
    _fullNameController.dispose();
    _nationalIdController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _chiefComplaintController.dispose();
    _clinicalNotesController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(1990, 6, 15),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Select patient date of birth',
    );
    if (picked != null) {
      setState(() => _birthDate = picked);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      setState(() {
        _submissionSummary = 'Please fix the highlighted fields before saving.';
      });
      return;
    }
    final dob = _birthDate == null
        ? 'not set'
        : '${_birthDate!.year}-${_birthDate!.month.toString().padLeft(2, '0')}-${_birthDate!.day.toString().padLeft(2, '0')}';
    setState(() {
      _submissionSummary =
          'Saved patient "${_fullNameController.text.trim()}" (DOB: $dob, '
          'allergy: ${_selectedAllergy.isEmpty ? "none" : _selectedAllergy}, '
          'procedure: ${_selectedProcedure.isEmpty ? "none" : _selectedProcedure}).';
    });
  }

  @override
  Widget build(BuildContext context) {
    final dobLabel = _birthDate == null
        ? 'Select date of birth'
        : '${_birthDate!.year}-${_birthDate!.month.toString().padLeft(2, '0')}-${_birthDate!.day.toString().padLeft(2, '0')}';

    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(_submissionSummary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Patient Identification',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _fullNameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Full name (test accents / IME: José, Niño)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                        ? 'Full name is required'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _nationalIdController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'DNI / NIE / Passport',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickBirthDate,
                          icon: const Icon(Icons.calendar_today),
                          label: Text(dobLabel),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Phone',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Medical History & Autocomplete',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Autocomplete<String>(
                    optionsBuilder: (textEditingValue) {
                      if (textEditingValue.text.isEmpty) {
                        return _allergyOptions;
                      }
                      final query = textEditingValue.text.toLowerCase();
                      return _allergyOptions.where(
                        (option) => option.toLowerCase().contains(query),
                      );
                    },
                    onSelected: (value) =>
                        setState(() => _selectedAllergy = value),
                    fieldViewBuilder:
                        (context, controller, focusNode, onFieldSubmitted) {
                          return TextFormField(
                            controller: controller,
                            focusNode: focusNode,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Known allergies (autocomplete)',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (value) => _selectedAllergy = value,
                          );
                        },
                  ),
                  const SizedBox(height: 12),
                  Autocomplete<String>(
                    optionsBuilder: (textEditingValue) {
                      if (textEditingValue.text.isEmpty) {
                        return _procedureOptions;
                      }
                      final query = textEditingValue.text.toLowerCase();
                      return _procedureOptions.where(
                        (option) => option.toLowerCase().contains(query),
                      );
                    },
                    onSelected: (value) =>
                        setState(() => _selectedProcedure = value),
                    fieldViewBuilder:
                        (context, controller, focusNode, onFieldSubmitted) {
                          return TextFormField(
                            controller: controller,
                            focusNode: focusNode,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Planned procedure (autocomplete)',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (value) => _selectedProcedure = value,
                          );
                        },
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: const Text('Patient takes anticoagulants'),
                    value: _anticoagulants,
                    onChanged: (value) =>
                        setState(() => _anticoagulants = value),
                  ),
                  CheckboxListTile(
                    title: const Text('Informed consent signed (GDPR / health)'),
                    value: _consentSigned,
                    onChanged: (value) =>
                        setState(() => _consentSigned = value ?? false),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _chiefComplaintController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Chief complaint',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _clinicalNotesController,
                    maxLines: 6,
                    keyboardType: TextInputType.multiline,
                    decoration: const InputDecoration(
                      labelText:
                          'Detailed clinical notes (test copy/paste, selection, IME)',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.save),
                      label: const Text('Save clinical intake'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
