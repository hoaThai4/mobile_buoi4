import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../services/cloudinary_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _image;
  bool _loading = false;

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _image = File(picked.path));
  }

  Future<void> _uploadAvatar() async {
    if (_image == null) return;
    setState(() => _loading = true);
    try {
      final url = await CloudinaryService.uploadImage(_image!);
      if (url != null) {
        final auth = context.read<AuthService>();
        final dataService = context.read<DataService>();
        await dataService.updateUser(auth.currentUser!.uid, {'avatar': url});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Avatar updated successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final dataService = context.read<DataService>();
    final userId = auth.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: StreamBuilder(
        stream: dataService.userStream(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final userData = snapshot.data?.data();
          final avatarUrl = userData?['avatar'];

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundImage: avatarUrl != null
                      ? CachedNetworkImageProvider(avatarUrl)
                      : null,
                  child: avatarUrl == null ? const Icon(Icons.person, size: 50) : null,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.image),
                  label: const Text('Chọn ảnh'),
                ),
                if (_image != null) ...[
                  const SizedBox(height: 10),
                  Image.file(_image!, height: 100),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _loading ? null : _uploadAvatar,
                    child: _loading
                        ? const CircularProgressIndicator()
                        : const Text('Upload Avatar'),
                  ),
                ],
                const SizedBox(height: 20),
                Text('Email: ${userData?['email'] ?? ''}'),
                Text('Name: ${userData?['name'] ?? ''}'),
                Text('Role: ${userData?['role'] ?? ''}'),
              ],
            ),
          );
        },
      ),
    );
  }
}