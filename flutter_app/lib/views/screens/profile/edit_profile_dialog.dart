import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../config/theme.dart';
import '../../../providers/auth_provider.dart';

ImageProvider? getProfileImageProvider(String? pathOrUrl) {
  if (pathOrUrl == null || pathOrUrl.trim().isEmpty) return null;
  final clean = pathOrUrl.trim();
  if (clean.startsWith('http://') || clean.startsWith('https://')) {
    return NetworkImage(clean);
  }
  if (!kIsWeb) {
    try {
      final file = File(clean);
      if (file.existsSync()) {
        return FileImage(file);
      }
    } catch (_) {}
  }
  return null;
}

class EditProfileDialog extends StatefulWidget {
  const EditProfileDialog({super.key});

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _photoUrlController;

  final List<String> _presetPhotoAvatars = [
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
    'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200',
    'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=200',
    'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200',
  ];

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '+91 98248 84683');
    _photoUrlController = TextEditingController(text: user?.photoUrl ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  Future<void> _pickImageFromGallery() async {
    String? chosenPath;

    // 1. Try FilePicker (works across Windows, Desktop, Web, Android, iOS)
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );
      if (result != null && result.files.isNotEmpty) {
        chosenPath = result.files.first.path;
      }
    } catch (_) {}

    // 2. Try ImagePicker if FilePicker produced no path
    if (chosenPath == null || chosenPath.isEmpty) {
      try {
        final picker = ImagePicker();
        final pickedFile = await picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 800,
          maxHeight: 800,
          imageQuality: 85,
        );
        if (pickedFile != null) {
          chosenPath = pickedFile.path;
        }
      } catch (_) {}
    }

    if (chosenPath != null && chosenPath.isNotEmpty) {
      setState(() {
        _photoUrlController.text = chosenPath!;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('📸 Photo selected from gallery!'),
            backgroundColor: AppTheme.primaryPaanGreen,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } else if (mounted) {
      // Fallback message encouraging preset selection or URL input
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gallery photo selection canceled or unavailable. Select an avatar badge below.'),
          backgroundColor: AppTheme.primaryDarkGreen,
        ),
      );
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final success = await auth.updateProfile(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      photoUrl: _photoUrlController.text.trim(),
    );

    if (mounted) {
      if (success) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('Profile photo & details updated successfully!'),
              ],
            ),
            backgroundColor: AppTheme.primaryPaanGreen,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(auth.errorMessage ?? 'Failed to update profile'),
            backgroundColor: AppTheme.offerDiscountRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentPhoto = _photoUrlController.text.trim();
    final imgProvider = getProfileImageProvider(currentPhoto);

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryPaanGreen.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.edit_note, color: AppTheme.primaryPaanGreen, size: 22),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Edit Buyer Profile',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.mainText,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 16),

              // Avatar Photo Display & Phone Gallery Uploader
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickImageFromGallery,
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 46,
                            backgroundColor: AppTheme.premiumGold,
                            child: CircleAvatar(
                              radius: 43,
                              backgroundColor: const Color(0xFF0C3B1E),
                              backgroundImage: imgProvider,
                              child: imgProvider == null
                                  ? Text(
                                      _nameController.text.isNotEmpty ? _nameController.text.substring(0, 1).toUpperCase() : 'P',
                                      style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: AppTheme.premiumGold),
                                    )
                                  : null,
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: AppTheme.premiumGold,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: const Icon(Icons.camera_alt, color: AppTheme.primaryDarkGreen, size: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Phone Gallery Upload Button
                    ElevatedButton.icon(
                      onPressed: _pickImageFromGallery,
                      icon: const Icon(Icons.photo_library, size: 16),
                      label: const Text('Choose Photo from Phone Gallery', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryPaanGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                    ),
                    const SizedBox(height: 14),

                    const Text(
                      'Or choose an Avatar Badge:',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.secondaryText),
                    ),
                    const SizedBox(height: 8),

                    // Preset Photo Gallery
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: _presetPhotoAvatars.map((url) {
                        final isSelected = currentPhoto == url;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _photoUrlController.text = url;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? AppTheme.primaryPaanGreen : Colors.grey.shade300,
                                width: isSelected ? 2.5 : 1,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 18,
                              backgroundImage: NetworkImage(url),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Custom Photo URL Input
              TextFormField(
                controller: _photoUrlController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Profile Photo Path / URL',
                  hintText: 'Selected photo path or https://...',
                  prefixIcon: Icon(Icons.image_outlined, color: AppTheme.primaryPaanGreen),
                ),
              ),
              const SizedBox(height: 14),

              // Name Field
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'Enter your full name',
                  prefixIcon: Icon(Icons.person_outline, color: AppTheme.primaryPaanGreen),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Mobile Number Field
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number',
                  hintText: '+91 98248 84683',
                  prefixIcon: Icon(Icons.phone_iphone, color: AppTheme.primaryPaanGreen),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter mobile number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Email Field
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'buyer@example.com',
                  prefixIcon: Icon(Icons.email_outlined, color: AppTheme.primaryPaanGreen),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter email address';
                  }
                  if (!val.contains('@')) {
                    return 'Enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _handleSave,
                  icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                  label: const Text('Save Profile & Photo Changes'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryPaanGreen,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
