import 'package:flutter/material.dart';
import 'main.dart'; // To access AppColors
import 'database_helper.dart';
import 'dart:convert';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // Local state
  String _aboutMe = "";
  List<Map<String, String>> _experiences = [];
  List<Map<String, String>> _educations = [];
  List<String> _skills = [];
  List<String> _languages = [];
  List<Map<String, String>> _appreciations = [];
  bool _hasResume = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final data = await DatabaseHelper.instance.getProfile();
    if (data.isNotEmpty) {
      setState(() {
        _aboutMe = data['about_me'] ?? "";
        _hasResume = data['has_resume'] == 1;
        _experiences = List<Map<String, String>>.from(json.decode(data['experiences'] ?? '[]').map((x) => Map<String, String>.from(x)));
        _educations = List<Map<String, String>>.from(json.decode(data['educations'] ?? '[]').map((x) => Map<String, String>.from(x)));
        _skills = List<String>.from(json.decode(data['skills'] ?? '[]'));
        _languages = List<String>.from(json.decode(data['languages'] ?? '[]'));
        _appreciations = List<Map<String, String>>.from(json.decode(data['appreciations'] ?? '[]').map((x) => Map<String, String>.from(x)));
      });
    }
  }

  Future<void> _saveToDatabase() async {
    await DatabaseHelper.instance.updateProfile({
      'about_me': _aboutMe,
      'has_resume': _hasResume ? 1 : 0,
      'experiences': json.encode(_experiences),
      'educations': json.encode(_educations),
      'skills': json.encode(_skills),
      'languages': json.encode(_languages),
      'appreciations': json.encode(_appreciations),
    });
  }

  // --- Input Dialogs ---
  void _editAboutMe() {
    TextEditingController controller = TextEditingController(text: _aboutMe);
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppColors.profileBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'About me',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: TextField(
                  controller: controller,
                  maxLines: null,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Tell me about you.',
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() => _aboutMe = controller.text);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.profileHeaderDark,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('SAVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.profileHeaderDark),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('CLOSE', style: TextStyle(color: AppColors.profileHeaderDark, fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showChipDialog(String title, List<String> currentItems, Function(List<String>) onSave) {
    List<String> tempItems = List.from(currentItems);
    TextEditingController controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: AppColors.profileBackground,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...tempItems.map((item) {
                          bool isLast = item == tempItems.last;
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isLast ? AppColors.profileIconOrange : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  item,
                                  style: TextStyle(
                                    color: isLast ? Colors.white : AppColors.textPrimary,
                                    fontSize: 11,
                                    fontWeight: isLast ? FontWeight.w500 : FontWeight.normal,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () {
                                    setDialogState(() {
                                      tempItems.remove(item);
                                    });
                                  },
                                  child: Icon(
                                    Icons.close,
                                    size: 14,
                                    color: isLast ? Colors.white : AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        Container(
                          width: 120,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: controller,
                                  style: const TextStyle(fontSize: 12),
                                  decoration: const InputDecoration(
                                    hintText: 'Type...',
                                    hintStyle: TextStyle(fontSize: 12),
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                                  ),
                                  onSubmitted: (val) {
                                    if (val.trim().isNotEmpty) {
                                      setDialogState(() {
                                        tempItems.add(val.trim());
                                        controller.clear();
                                      });
                                    }
                                  },
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  if (controller.text.trim().isNotEmpty) {
                                    setDialogState(() {
                                      tempItems.add(controller.text.trim());
                                      controller.clear();
                                    });
                                  }
                                },
                                child: const Icon(Icons.add, size: 18, color: AppColors.profileIconOrange),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              onSave(tempItems);
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.profileHeaderDark,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text('SAVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.profileHeaderDark),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text('CLOSE', style: TextStyle(color: AppColors.profileHeaderDark, fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _addMultiFieldDialog(String title, List<String> fieldNames, Function(Map<String, String>) onSave) {
    List<TextEditingController> controllers = List.generate(fieldNames.length, (_) => TextEditingController());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(fieldNames.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: TextField(
                  controller: controllers[index],
                  decoration: InputDecoration(labelText: fieldNames[index]),
                ),
              );
            }),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Map<String, String> data = {};
              for (int i = 0; i < fieldNames.length; i++) {
                data[fieldNames[i]] = controllers[i].text;
              }
              onSave(data);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5E5E5), // Light grey background
      body: SafeArea(
        child: Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.profileBackground, // #F9F9F9
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.only(top: 24, left: 16, right: 16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          'Profile',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48), // Balance the back button for centering
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Profile Info
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  image: DecorationImage(
                    image: AssetImage('assets/logo.png'), 
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Nguyễn Văn A',
                style: TextStyle(
                  fontSize: 16, 
                  fontWeight: FontWeight.bold, 
                  color: AppColors.textPrimary
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                '62xxxxxx@st.utc2.edu.vn',
                style: TextStyle(
                  fontSize: 13, 
                  color: AppColors.textPrimary
                ),
              ),
              const SizedBox(height: 24),
              // List of options
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildEditCard(
                      icon: Icons.person_outline, 
                      title: 'About me', 
                      onTap: _editAboutMe,
                    ),
                    const SizedBox(height: 12),
                    _buildEditCard(
                      icon: Icons.business_center_outlined, 
                      title: 'Work experience',
                      onTap: () {
                        _addMultiFieldDialog('Add Work Experience', ['Position', 'Company', 'Duration'], (data) {
                          setState(() => _experiences.add(data));
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildEditCard(
                      icon: Icons.school_outlined, 
                      title: 'Education',
                      onTap: () {
                        _addMultiFieldDialog('Add Education', ['Major', 'School', 'Duration'], (data) {
                          setState(() => _educations.add(data));
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildEditCard(
                      icon: Icons.star_outline, 
                      title: 'Skill',
                      onTap: () {
                        _showChipDialog('Add Skill', _skills, (data) {
                          setState(() => _skills = data);
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildEditCard(
                      icon: Icons.g_translate_outlined, 
                      title: 'Language',
                      onTap: () {
                        _showChipDialog('Add Language', _languages, (data) {
                          setState(() => _languages = data);
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildEditCard(
                      icon: Icons.emoji_events_outlined, 
                      title: 'Appreciation',
                      onTap: () {
                        _addMultiFieldDialog('Add Appreciation', ['Award Name', 'Organization', 'Year'], (data) {
                          setState(() => _appreciations.add(data));
                        });
                      },
                    ),
                    const SizedBox(height: 32),
                    // Update Button
                    ElevatedButton(
                      onPressed: () async {
                        await _saveToDatabase();
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.profileHeaderDark,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'UPDATE', 
                        style: TextStyle(
                          color: Colors.white, 
                          fontWeight: FontWeight.bold, 
                          fontSize: 14,
                          letterSpacing: 1.2,
                        )
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditCard({required IconData icon, required String title, VoidCallback? onTap}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.profileIconOrange, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.profileIconOrange.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add,
                color: AppColors.profileIconOrange,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
