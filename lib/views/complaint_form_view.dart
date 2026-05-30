import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/complaint_categories.dart';
import '../core/validators.dart';
import '../models/picked_image.dart';
import '../widgets/app_scope.dart';

class ComplaintFormView extends StatefulWidget {
  const ComplaintFormView({super.key});

  @override
  State<ComplaintFormView> createState() => _ComplaintFormViewState();
}

class _ComplaintFormViewState extends State<ComplaintFormView> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _picker = ImagePicker();
  String _category = 'road';
  PickedImage? _photo;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Şikayet bildir')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(labelText: 'Başlık', prefixIcon: Icon(Icons.title)),
                  validator: (v) => FormValidators.required(v, label: 'Başlık'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  decoration: const InputDecoration(labelText: 'Açıklama', prefixIcon: Icon(Icons.notes)),
                  minLines: 4,
                  maxLines: 6,
                  validator: (v) => FormValidators.required(v, label: 'Açıklama'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey(_category),
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Kategori', prefixIcon: Icon(Icons.category)),
                  items: complaintCategoryMenuItems(),
                  onChanged: (value) => setState(() => _category = value ?? 'other'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _pickPhoto,
                  icon: Icon(kIsWeb ? Icons.photo_library : Icons.photo_camera),
                  label: Text(_photo == null ? _photoButtonLabel : 'Fotoğraf seçildi'),
                ),
                if (_photo != null) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      _photo!.bytes,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
                if (controller.error != null) ...[
                  const SizedBox(height: 12),
                  Text(controller.error!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w700)),
                ],
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: controller.loading ? null : _submit,
                  icon: const Icon(Icons.my_location),
                  label: Text(controller.loading ? 'Gönderiliyor' : 'Konumla birlikte gönder'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String get _photoButtonLabel => kIsWeb ? 'Galeriden fotoğraf seç' : 'Kamera ile fotoğraf çek';

  Future<void> _pickPhoto() async {
    final controller = AppScope.of(context);
    if (!kIsWeb) {
      final granted = await controller.permissions.ensureCamera();
      if (!granted) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kamera izni gerekli.')),
        );
        return;
      }
    }

    final image = await _picker.pickImage(
      source: kIsWeb ? ImageSource.gallery : ImageSource.camera,
      imageQuality: 70,
    );
    if (!mounted || image == null) return;

    final bytes = await image.readAsBytes();
    final name = image.name.isNotEmpty ? image.name : 'photo.jpg';
    setState(() => _photo = PickedImage(bytes: bytes, filename: name));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = AppScope.of(context);
    await controller.createComplaint(
      title: _title.text.trim(),
      description: _description.text.trim(),
      category: _category,
      photo: _photo,
    );
    if (!mounted) return;
    if (controller.error == null) {
      Navigator.of(context).pop();
    }
  }
}
