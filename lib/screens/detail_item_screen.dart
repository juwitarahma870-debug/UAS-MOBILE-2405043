import 'dart:io';
import 'package:flutter/material.dart';
import '../models/gear_item.dart';
import '../services/local_database_service.dart';
import 'form_item_screen.dart';

class DetailItemScreen extends StatefulWidget {
  final GearItem item;

  const DetailItemScreen({
    super.key,
    required this.item,
  });

  @override
  State<DetailItemScreen> createState() => _DetailItemScreenState();
}

class _DetailItemScreenState extends State<DetailItemScreen> {
  late GearItem _currentItem;
  bool _hasChanged = false;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _currentItem = widget.item;
  }

  String _formatRupiah(int amount) {
    final String digits = amount.toString();
    final StringBuffer buffer = StringBuffer();
    int count = 0;

    for (int i = digits.length - 1; i >= 0; i--) {
      buffer.write(digits[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write('.');
      }
    }

    return 'Rp ${buffer.toString().split('').reversed.join()}';
  }

  Future<void> _handleEdit() async {
    final GearItem? updatedItem = await Navigator.push<GearItem>(
      context,
      MaterialPageRoute<GearItem>(
        builder: (_) => FormItemScreen(
          initialItem: _currentItem,
          isStandaloneEdit: true,
        ),
      ),
    );

    if (!mounted || updatedItem == null) return;
    setState(() {
      _currentItem = updatedItem;
      _hasChanged = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Perubahan item berhasil disimpan.'),
      ),
    );
  }

  Future<void> _handleDelete() async {
    if (_currentItem.id == null || _isDeleting) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Item'),
          content: Text(
            'Apakah Anda yakin ingin menghapus "${_currentItem.name}" dari katalog?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);
    try {
      await LocalDatabaseService.instance.deleteGearItem(_currentItem.id!);
      if (!mounted) return;
      Navigator.pop<bool>(context, true);
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  Widget _buildHeroImage(ColorScheme colorScheme) {
    final String? path = _currentItem.imagePath;
    if (path != null && path.isNotEmpty) {
      final File file = File(path);
      if (file.existsSync()) {
        return Image.file(
          file,
          width: double.infinity,
          height: 280,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallbackBanner(colorScheme),
        );
      }
    }
    return _buildFallbackBanner(colorScheme);
  }

  Widget _buildFallbackBanner(ColorScheme colorScheme) {
    return Container(
      width: double.infinity,
      height: 280,
      color: colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.photo_camera_back_outlined,
          size: 64,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, bool? result) {
        if (didPop) return;
        Navigator.pop<bool>(context, _hasChanged);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop<bool>(context, _hasChanged),
          ),
          title: const Text('Rincian Item'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeroImage(colorScheme),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentItem.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Chip(
                            label: Text(_currentItem.category),
                          ),
                          Text(
                            _formatRupiah(_currentItem.price),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Deskripsi',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _currentItem.description,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _isDeleting ? null : _handleDelete,
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('Hapus'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: colorScheme.error,
                                side: BorderSide(color: colorScheme.error),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _isDeleting ? null : _handleEdit,
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Ubah'),
                              style: FilledButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}