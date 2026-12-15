import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/gear_item.dart';
import '../services/local_database_service.dart';

class FormItemScreen extends StatefulWidget {
  final GearItem? initialItem;
  final bool isStandaloneEdit;
  final VoidCallback? onSavedInTab;

  const FormItemScreen({
    super.key,
    this.initialItem,
    this.isStandaloneEdit = false,
    this.onSavedInTab,
  });

  @override
  State<FormItemScreen> createState() => _FormItemScreenState();
}

class _FormItemScreenState extends State<FormItemScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  static const List<String> _categories = [
    'Kamera',
    'Lensa',
    'Lighting',
    'Audio & Tripod',
  ];

  late String _selectedCategory;
  String? _imagePath;
  bool _isSaving = false;

  bool get _isEditing => widget.initialItem != null;

  @override
  void initState() {
    super.initState();
    final GearItem? initial = widget.initialItem;
    if (initial != null) {
      _nameController.text = initial.name;
      _selectedCategory = _categories.contains(initial.category)
          ? initial.category
          : _categories.first;
      _priceController.text = initial.price.toString();
      _descriptionController.text = initial.description;
      _imagePath = initial.imagePath;
    } else {
      _selectedCategory = _categories.first;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 85,
      );
      if (pickedFile == null || !mounted) return;
      setState(() {
        _imagePath = pickedFile.path;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat mengakses galeri atau kamera.'),
        ),
      );
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Ambil Foto Kamera'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.camera);
                },
              ),
              if (_imagePath != null && _imagePath!.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: const Text('Hapus Foto Terpilih'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    setState(() => _imagePath = null);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  int _parsePrice(String rawText) {
    final String digitsOnly = rawText.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digitsOnly) ?? 0;
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final int parsedPrice = _parsePrice(_priceController.text);
    if (parsedPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harga harus lebih dari 0.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      if (_isEditing && widget.initialItem?.id != null) {
        final GearItem updated = GearItem(
          id: widget.initialItem!.id,
          name: _nameController.text.trim(),
          category: _selectedCategory,
          price: parsedPrice,
          description: _descriptionController.text.trim(),
          imagePath: _imagePath,
        );
        await LocalDatabaseService.instance.updateGearItem(updated);
        if (!mounted) return;

        if (widget.isStandaloneEdit) {
          Navigator.pop<GearItem>(context, updated);
        } else {
          widget.onSavedInTab?.call();
        }
      } else {
        final GearItem newItem = GearItem(
          name: _nameController.text.trim(),
          category: _selectedCategory,
          price: parsedPrice,
          description: _descriptionController.text.trim(),
          imagePath: _imagePath,
        );
        await LocalDatabaseService.instance.insertGearItem(newItem);
        if (!mounted) return;

        _nameController.clear();
        _priceController.clear();
        _descriptionController.clear();
        setState(() {
          _selectedCategory = _categories.first;
          _imagePath = null;
        });

        widget.onSavedInTab?.call();
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget _buildImagePickerBox(ColorScheme colorScheme) {
    final String? path = _imagePath;
    final bool hasValidFile =
        path != null && path.isNotEmpty && File(path).existsSync();

    return InkWell(
      onTap: _showImageSourceSheet,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 170,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: hasValidFile
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(
                    File(path),
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: FilledButton.tonalIcon(
                      onPressed: _showImageSourceSheet,
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('Ganti Foto'),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 40,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Unggah foto item',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Ketuk untuk memilih dari galeri atau kamera',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    final Widget formBody = SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!widget.isStandaloneEdit) ...[
                const Text(
                  'Formulir Input',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _isEditing ? 'Ubah data item' : 'Tambah atau ubah data',
                  style: TextStyle(
                    fontSize: 13,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              _buildImagePickerBox(colorScheme),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama item',
                  border: OutlineInputBorder(),
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama item wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
                items: _categories
                    .map(
                      (String category) => DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      ),
                    )
                    .toList(),
                onChanged: (String? value) {
                  if (value != null) {
                    setState(() => _selectedCategory = value);
                  }
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga',
                  hintText: 'Contoh: 2500000',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Harga wajib diisi';
                  }
                  if (_parsePrice(value) <= 0) {
                    return 'Masukkan harga valid lebih dari 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Deskripsi wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 22),
              FilledButton(
                onPressed: _isSaving ? null : _handleSave,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Simpan Data',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );

    if (widget.isStandaloneEdit) {
      return Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Formulir Input',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                'Tambah atau ubah data',
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        body: formBody,
      );
    }

    return formBody;
  }
}