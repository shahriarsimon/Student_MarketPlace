import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'supabase_service.dart';

class AddEditProductScreen extends StatefulWidget {
  AddEditProductScreen({
    super.key,
    this.postId,
    this.existingTitle,
    this.existingPrice,
    this.existingDescription,
    this.existingCategory,
    this.existingImageUrl,
    this.onBack,
  });

  final String? postId;
  final String? existingTitle;
  final String? existingPrice;
  final String? existingDescription;
  final String? existingCategory;
  final String? existingImageUrl;
  final VoidCallback? onBack;

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  File? _image;
  final ImagePicker _picker = ImagePicker();
  final _supabaseService = SupabaseService();
  late TextEditingController _categoryController;
  late TextEditingController _titleController;
  late TextEditingController _priceController;
  late TextEditingController _descriptionController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existingTitle);
    _priceController = TextEditingController(
      text: widget.existingPrice?.replaceAll(r'$', ''),
    );
    _descriptionController = TextEditingController(
      text: widget.existingDescription,
    );
    _categoryController = TextEditingController(
      text: widget.existingCategory ?? 'Book',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() => _image = File(pickedFile.path));
    }
  }

  Future<void> _savePost() async {
    if (_titleController.text.isEmpty || _priceController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Please fill in title and price')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? imageUrl = widget.existingImageUrl;
      if (_image != null) {
        imageUrl = await _supabaseService.uploadImage(_image!, 'posts');
        if (imageUrl == null) {
          throw Exception('Failed to upload image. Please try again.');
        }
      }

      if (widget.postId != null) {
        await _supabaseService.updatePost(
          postId: widget.postId!,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          price: double.parse(_priceController.text.trim()),
          category: _categoryController.text.trim(),
          imageUrl: imageUrl,
        );
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Post updated successfully!')));
      } else {
        await _supabaseService.createPost(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          price: double.parse(_priceController.text.trim()),
          category: _categoryController.text.trim(),
          imageUrl: imageUrl,
        );
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Post created successfully!')));
      }
      if (widget.onBack != null) {
        widget.onBack!();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving post: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Color(0xFF151932),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(Icons.photo_library, color: Colors.indigoAccent),
            title: Text('Gallery', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              _pickImage(ImageSource.gallery);
            },
          ),
          ListTile(
            leading: Icon(Icons.camera_alt, color: Colors.indigoAccent),
            title: Text('Camera', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              _pickImage(ImageSource.camera);
            },
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isEditing = widget.existingTitle != null;

    return Container(
      height: double.infinity,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0A0E21), Color(0xFF151932)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(isEditing ? 'EDIT POST' : 'CREATE POST'),
          leading: widget.onBack != null
              ? IconButton(
                  icon: Icon(Icons.arrow_back_ios_new_rounded),
                  onPressed: widget.onBack,
                )
              : null,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('TITLE'),
                    TextField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        hintText: 'What are you selling?',
                      ),
                    ),
                    SizedBox(height: 20),
                    _buildLabel('CATEGORY'),
                    TextField(
                      controller: _categoryController,
                      decoration: InputDecoration(
                        hintText: 'e.g. Book, Notes, Gadget, etc.',
                      ),
                    ),
                    SizedBox(height: 20),
                    _buildLabel('PRICE'),
                    TextField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: '0.00',
                        prefixIcon: Icon(
                          Icons.attach_money_rounded,
                          color: Colors.indigoAccent,
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    _buildLabel('DESCRIPTION'),
                    TextField(
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Tell us more about it...',
                      ),
                    ),
                    SizedBox(height: 30),
                    _buildUploadBox(
                      Icons.add_a_photo_rounded,
                      'UPLOAD IMAGE',
                      _showImageSourceDialog,
                      _image != null || widget.existingImageUrl != null,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 40),
              Container(
                width: double.infinity,
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [Color(0xFF3F51B5), Color(0xFF9C27B0)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.indigo.withOpacity(0.3),
                      blurRadius: 15,
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _savePost,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text(
                          isEditing ? 'UPDATE POST' : 'POST NOW',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            letterSpacing: 1.2,
                          ),
                        ),
                ),
              ),
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.grey[500],
          fontWeight: FontWeight.bold,
          fontSize: 12,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildUploadBox(
    IconData icon,
    String label,
    VoidCallback onTap,
    bool hasFile,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 180,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: hasFile
                ? Colors.indigoAccent
                : Colors.white.withOpacity(0.1),
            style: BorderStyle.solid,
          ),
        ),
        child: (hasFile || widget.existingImageUrl != null)
            ? Stack(
                fit: StackFit.expand,
                children: [
                  if (_image != null)
                    Image.file(_image!, fit: BoxFit.cover)
                  else if (widget.existingImageUrl != null)
                    Image.network(
                      widget.existingImageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Center(
                        child: Icon(
                          Icons.broken_image,
                          color: Colors.redAccent,
                        ),
                      ),
                    ),
                  Container(color: Colors.black.withOpacity(0.3)),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.edit_rounded, color: Colors.white),
                        Text(
                          'CHANGE IMAGE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 32,
                    color: hasFile ? Colors.indigoAccent : Colors.white24,
                  ),
                  SizedBox(height: 8),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: hasFile ? Colors.indigoAccent : Colors.white24,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
