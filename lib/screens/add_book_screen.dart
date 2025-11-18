import 'dart:convert';
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/book.dart';
import '../constants/theme_colors.dart';

class AddBookScreen extends StatefulWidget {
  final Book? book;
  const AddBookScreen({super.key, this.book});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _authService = AuthService();
  final _firestoreService = FirestoreService();
  final _imageUrlController = TextEditingController();
  bool _isLoading = false;
  String _imageBase64 = '';
  String _imageUrl = '';

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    
    // Show options for camera, gallery, or URL
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Image Source'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, 'camera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, 'gallery'),
            ),
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('Image URL'),
              onTap: () => Navigator.pop(context, 'url'),
            ),
          ],
        ),
      ),
    );
    
    if (choice == null) return;
    
    if (choice == 'url') {
      _showUrlDialog();
      return;
    }
    
    final source = choice == 'camera' ? ImageSource.camera : ImageSource.gallery;
    final picked = await picker.pickImage(source: source);
    if (picked == null) return;

    try {
      String base64Image;

      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        base64Image = base64Encode(bytes);
      } else {
        final file = File(picked.path);
        final compressed = await FlutterImageCompress.compressAndGetFile(
          file.path,
          '${file.path}_compressed.jpg',
          quality: 70,
          minWidth: 800,
          minHeight: 800,
        );
        base64Image = base64Encode(await compressed!.readAsBytes());
      }

      setState(() {
        _imageBase64 = base64Image;
        _imageUrl = '';
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Image upload failed: ${e.toString()}')),
        );
      }
    }
  }

  void _showUrlDialog() {
    final sampleUrls = [
      'https://picsum.photos/400/600?random=1',
      'https://picsum.photos/400/600?random=2',
      'https://picsum.photos/400/600?random=3',
      'https://via.placeholder.com/400x600/FF6B6B/FFFFFF?text=Book+Cover',
      'https://via.placeholder.com/400x600/4ECDC4/FFFFFF?text=Sample+Book',
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Image'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _imageUrlController,
                decoration: const InputDecoration(
                  labelText: 'Custom URL',
                  hintText: 'https://example.com/image.jpg',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Or choose a sample:'),
              const SizedBox(height: 8),
              ...sampleUrls.map((url) => ListTile(
                leading: Image.network(
                  url,
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => 
                    const Icon(Icons.image),
                ),
                title: Text('Sample ${sampleUrls.indexOf(url) + 1}'),
                onTap: () {
                  setState(() {
                    _imageUrl = url;
                    _imageBase64 = '';
                  });
                  Navigator.pop(context);
                },
              )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _imageUrl = _imageUrlController.text.trim();
                _imageBase64 = '';
              });
              Navigator.pop(context);
            },
            child: const Text('Use Custom URL'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveBook() async {
    if (_titleController.text.trim().isEmpty ||
        _authorController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in title and author')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = _authService.currentUser!;
      
      final book = Book(
        id: widget.book?.id ?? '',
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        description: _descriptionController.text.trim(),
        imageBase64: _imageUrl.isNotEmpty ? _imageUrl : _imageBase64,
        ownerId: user.uid,
        ownerName: user.email?.split('@')[0] ?? 'Unknown',
        isAvailable: widget.book?.isAvailable ?? true,
        createdAt: widget.book?.createdAt ?? DateTime.now(),
        condition: _selectedCondition,
      );

      if (widget.book != null) {
        await _firestoreService.updateBook(book);
      } else {
        await _firestoreService.addBook(book);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving book: $e')),
        );
      }
    }

    setState(() => _isLoading = false);
  }

  String _selectedCondition = 'Like New';
  final List<String> _conditions = ['New', 'Like New', 'Good', 'Used'];

  @override
  void initState() {
    super.initState();
    if (widget.book != null) {
      _titleController.text = widget.book!.title;
      _authorController.text = widget.book!.author;
      _descriptionController.text = widget.book!.description;
      _selectedCondition = widget.book!.condition;
      if (widget.book!.imageBase64.isNotEmpty) {
        if (widget.book!.imageBase64.startsWith('http')) {
          _imageUrl = widget.book!.imageBase64;
        } else {
          _imageBase64 = widget.book!.imageBase64;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book != null ? 'Edit Book' : 'Post a Book'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Book Title',
                prefixIcon: Icon(Icons.menu_book_outlined),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _authorController,
              decoration: const InputDecoration(
                labelText: 'Author',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: BookSwapColors.secondaryLight.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: BookSwapColors.secondaryLight),
                ),
                child: _buildImagePreview(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Condition',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _conditions.map((condition) {
                final isSelected = condition == _selectedCondition;
                return ChoiceChip(
                  label: Text(condition),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedCondition = condition),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : BookSwapColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveBook,
                      child: Text(widget.book != null ? 'Update Book' : 'Post Book'),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    if (_imageUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.network(
          _imageUrl,
          fit: BoxFit.cover,
          headers: const {'User-Agent': 'BookSwap/1.0'},
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const Center(child: CircularProgressIndicator());
          },
          errorBuilder: (context, error, stackTrace) {
            return const _ImagePlaceholder(
              title: 'Image failed to load',
              subtitle: 'Tap to choose a different source',
            );
          },
        ),
      );
    }

    if (_imageBase64.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: _imageBase64.startsWith('http')
            ? Image.network(
                _imageBase64,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const _ImagePlaceholder(),
              )
            : Image.memory(
                base64Decode(_imageBase64),
                fit: BoxFit.cover,
              ),
      );
    }

    return const _ImagePlaceholder(
      title: 'Add a book cover',
      subtitle: 'Tap to upload or paste a URL',
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  final String title;
  final String? subtitle;

  const _ImagePlaceholder({
    this.title = 'Image preview',
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.add_photo_alternate_outlined,
            size: 48,
            color: BookSwapColors.muted,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: BookSwapColors.textPrimary,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: const TextStyle(
                color: BookSwapColors.textSecondary,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}