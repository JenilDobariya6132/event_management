// lib/screens/vendor/vendor_gallery_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/vendor_dashboard_provider.dart';

class VendorGalleryScreen extends StatefulWidget {
  const VendorGalleryScreen({super.key});

  @override
  State<VendorGalleryScreen> createState() => _VendorGalleryScreenState();
}

class _VendorGalleryScreenState extends State<VendorGalleryScreen> {
  final _urlController = TextEditingController();

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VendorDashboardProvider>(context);
    final portfolio = provider.portfolio;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(
          'Portfolio Gallery',
          style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addPhotoDialog(context, provider),
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add_a_photo_rounded, color: Colors.white),
        label: Text(
          'Add Photo',
          style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: portfolio.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_library_outlined, size: 64, color: AppTheme.textMuted),
                  const SizedBox(height: 12),
                  Text(
                    'No portfolio images yet',
                    style: GoogleFonts.poppins(fontSize: 16, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Upload photos of your past wedding events to attract clients',
                    style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.0,
              ),
              itemCount: portfolio.length,
              itemBuilder: (context, index) {
                final imageUrl = portfolio[index];
                return ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.broken_image, color: Colors.grey),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.black54,
                          child: IconButton(
                            icon: const Icon(Icons.delete, size: 14, color: Colors.white),
                            onPressed: () {
                              setState(() {
                                provider.portfolio.removeAt(index);
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  void _addPhotoDialog(BuildContext ctx, VendorDashboardProvider provider) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: Text(
          'Add Portfolio Image',
          style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: _urlController,
          decoration: const InputDecoration(
            labelText: 'Image URL',
            hintText: 'https://example.com/wedding-photo.jpg',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final url = _urlController.text.trim();
              if (url.isNotEmpty) {
                provider.uploadGalleryImage(url);
                _urlController.clear();
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add Image'),
          ),
        ],
      ),
    );
  }
}
