import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'login_screen.dart';
import 'supabase_service.dart';

class ProfileScreen extends StatefulWidget {
  ProfileScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _image;
  final ImagePicker _picker = ImagePicker();
  final _supabaseService = SupabaseService();

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      final file = File(pickedFile.path);
      setState(() => _image = file);

      final imageUrl = await _supabaseService.uploadImage(file, 'profiles');
      if (imageUrl != null) {
        await _supabaseService.updateProfileImage(imageUrl);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Profile image updated!')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _supabaseService.currentUser;
    final userEmail = user?.email ?? 'student@university.edu';

    return FutureBuilder<Map<String, dynamic>?>(
      future: _supabaseService.supabase
          .from('profiles')
          .select()
          .eq('id', user?.id ?? '')
          .maybeSingle(),
      builder: (context, snapshot) {
        final profile = snapshot.data;
        final fullName = profile?['full_name'] ?? 'Student Name';
        final profileImageUrl = profile?['profile_image_url'];

        return Column(
          children: [
            AppBar(
              title: Text('PROFILE', style: TextStyle(letterSpacing: 2)),
              leading: widget.onBack != null
                  ? IconButton(
                      icon: Icon(Icons.arrow_back_ios_new_rounded),
                      onPressed: widget.onBack,
                    )
                  : null,
            ),
            SizedBox(height: 40),
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFF3F51B5), Color(0xFF9C27B0)],
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 64,
                    backgroundColor: Color(0xFF0A0E21),
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: Color(0xFF151932),
                        backgroundImage: _image != null
                            ? FileImage(_image!)
                            : (profileImageUrl != null
                                      ? NetworkImage(profileImageUrl)
                                      : null)
                                  as ImageProvider?,
                        child: (_image == null && profileImageUrl == null)
                            ? Icon(
                                Icons.person_rounded,
                                size: 70,
                                color: Colors.white24,
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Color(0xFF3F51B5), Color(0xFF00BCD4)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.indigo.withOpacity(0.3),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.camera_alt_rounded,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
            Text(
              fullName,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            Text(
              userEmail,
              style: TextStyle(color: Colors.grey[500], fontSize: 16),
            ),
            SizedBox(height: 40),
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: ListView(
                  children: [
                    _buildOption(
                      Icons.history_toggle_off_rounded,
                      'Posting History',
                    ),
                    _buildOption(
                      Icons.cloud_download_rounded,
                      'Downloaded Notes',
                    ),
                    _buildOption(
                      Icons.verified_user_rounded,
                      'KYC Verification',
                    ),
                    _buildOption(Icons.settings_suggest_rounded, 'Preferences'),
                    SizedBox(height: 32),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: OutlinedButton(
                        onPressed: () async {
                          await _supabaseService.signOut();
                          if (context.mounted) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => LoginScreen(),
                              ),
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: Colors.redAccent.withOpacity(0.5),
                          ),
                          foregroundColor: Colors.redAccent,
                          padding: EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'SIGN OUT',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildOption(IconData icon, String title) {
    return ListTile(
      leading: ShaderMask(
        shaderCallback: (bounds) => LinearGradient(
          colors: [Color(0xFF3F51B5), Color(0xFF00BCD4)],
        ).createShader(bounds),
        child: Icon(icon, color: Colors.white),
      ),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600)),
      trailing: Icon(Icons.chevron_right_rounded, color: Colors.grey[800]),
      onTap: () {},
    );
  }
}
