import 'package:flutter/material.dart';
import 'edit_profile_screen.dart';
import 'database_helper.dart';
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class AppColors {
  static const Color profileHeaderDark = Color(0xFF130160);
  static const Color profileIconOrange = Color(0xFFFF9228);
  static const Color profileBackground = Color(0xFFF9F9F9);
  static const Color profileCardWhite = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF130160);
  static const Color textSecondary = Color(0xFF524B6B);
  static const Color textLight = Color(0xFFAAA6B9);
  static const Color navIconUnselected = Color(0xFFAAA6B9);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Job Finder Profile UI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.profileBackground,
        fontFamily: 'Roboto',
      ),
      home: const ProfileScreen(),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // State Variables
  int _selectedIndex = 0;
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

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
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
                        _saveToDatabase();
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
                              _saveToDatabase();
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

  void _addMultiFieldDialog(
      String title, List<String> fieldNames, Function(Map<String, String>) onSave) {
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
              _saveToDatabase();
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // --- Rendering Content ---
  Widget _buildListItems(List<Map<String, String>> items, List<String> keys) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: Column(
        children: items.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item[keys[0]] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary)),
                      const SizedBox(height: 4),
                      Text(item[keys[1]] ?? '', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text(item[keys[2]] ?? '', style: const TextStyle(fontSize: 13, color: AppColors.textLight)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                  onPressed: () {
                    setState(() {
                      items.remove(item);
                    });
                    _saveToDatabase();
                  },
                )
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildChips(List<String> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: items.map((item) {
          return Chip(
            label: Text(item, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            backgroundColor: AppColors.profileBackground,
            deleteIcon: const Icon(Icons.close, size: 16, color: AppColors.textLight),
            onDeleted: () {
              setState(() {
                items.remove(item);
              });
              _saveToDatabase();
            },
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide.none),
          );
        }).toList(),
      ),
    );
  }

  // --- Main Build ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          physics: const BouncingScrollPhysics(),
          children: [
            _buildHeaderCard(),
            const SizedBox(height: 20),
            _buildSectionCard(
              icon: Icons.person_outline,
              title: 'About me',
              actionIcon: Icons.edit_outlined,
              onTapAction: _editAboutMe,
              child: _aboutMe.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(top: 12.0),
                      child: Text(_aboutMe, style: const TextStyle(color: AppColors.textSecondary, height: 1.5, fontSize: 14)),
                    )
                  : null,
            ),
            const SizedBox(height: 16),
            _buildSectionCard(
              icon: Icons.business_center_outlined,
              title: 'Work experience',
              actionIcon: Icons.add,
              isAddAction: true,
              onTapAction: () {
                _addMultiFieldDialog('Add Work Experience', ['Position', 'Company', 'Duration'], (data) {
                  setState(() => _experiences.add(data));
                });
              },
              child: _buildListItems(_experiences, ['Position', 'Company', 'Duration']),
            ),
            const SizedBox(height: 16),
            _buildSectionCard(
              icon: Icons.school_outlined,
              title: 'Education',
              actionIcon: Icons.add,
              isAddAction: true,
              onTapAction: () {
                _addMultiFieldDialog('Add Education', ['Major', 'School', 'Duration'], (data) {
                  setState(() => _educations.add(data));
                });
              },
              child: _buildListItems(_educations, ['Major', 'School', 'Duration']),
            ),
            const SizedBox(height: 16),
            _buildSectionCard(
              icon: Icons.star_outline,
              title: 'Skill',
              actionIcon: Icons.edit_outlined,
              onTapAction: () {
                _showChipDialog('Add Skill', _skills, (data) {
                  setState(() => _skills = data);
                });
              },
              child: _buildChips(_skills),
            ),
            const SizedBox(height: 16),
            _buildSectionCard(
              icon: Icons.people_outline,
              title: 'Language',
              actionIcon: Icons.edit_outlined,
              onTapAction: () {
                _showChipDialog('Add Language', _languages, (data) {
                  setState(() => _languages = data);
                });
              },
              child: _buildChips(_languages),
            ),
            const SizedBox(height: 16),
            _buildSectionCard(
              icon: Icons.emoji_events_outlined,
              title: 'Appreciation',
              actionIcon: Icons.add,
              isAddAction: true,
              onTapAction: () {
                _addMultiFieldDialog('Add Appreciation', ['Award Name', 'Organization', 'Year'], (data) {
                  setState(() => _appreciations.add(data));
                });
              },
              child: _buildListItems(_appreciations, ['Award Name', 'Organization', 'Year']),
            ),
            const SizedBox(height: 16),
            _buildSectionCard(
              icon: Icons.description_outlined,
              title: 'Resume',
              actionIcon: Icons.add,
              isAddAction: true,
              onTapAction: () {
                setState(() => _hasResume = true);
                _saveToDatabase();
                _showSnackBar('Resume uploaded successfully!');
              },
              child: _hasResume
                  ? Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: Row(
                        children: [
                          const Icon(Icons.picture_as_pdf, color: Colors.redAccent, size: 32),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('My_Resume.pdf', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                                SizedBox(height: 2),
                                Text('867 Kb · Just now', style: TextStyle(fontSize: 13, color: AppColors.textLight)),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                            onPressed: () {
                              setState(() => _hasResume = false);
                              _saveToDatabase();
                            },
                          ),
                        ],
                      ),
                    )
                  : null,
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSnackBar('FAB Clicked'),
        backgroundColor: AppColors.profileHeaderDark,
        elevation: 0,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        elevation: 10,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home_outlined, 0),
              _buildNavItem(Icons.grid_view_outlined, 1),
              const SizedBox(width: 48), // Space for FAB
              _buildNavItem(Icons.chat_bubble_outline, 2),
              _buildNavItem(Icons.bookmark_outline, 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, int index) {
    final isSelected = _selectedIndex == index;
    return IconButton(
      icon: Icon(
        icon,
        color: isSelected ? AppColors.profileIconOrange : AppColors.navIconUnselected,
      ),
      onPressed: () {
        setState(() {
          _selectedIndex = index;
        });
      },
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.profileHeaderDark,
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF130160),
            Color(0xFF1A0970),
            Color(0xFF221180),
          ],
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.share_outlined, color: Colors.white, size: 20),
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.only(right: 16),
                onPressed: () => _showSnackBar('Share clicked'),
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined, color: Colors.white, size: 20),
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
                onPressed: () => _showSnackBar('Settings clicked'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white,
            backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=orlando'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Orlando Diggs',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'California, USA',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text(
                    '120k',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Follower',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    '23k',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Following',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                  );
                  _loadProfile(); // Reload data after returning from edit screen
                },
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Edit profile',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.edit_outlined, color: Colors.white, size: 14),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required IconData actionIcon,
    bool isAddAction = false,
    VoidCallback? onTapAction,
    Widget? child,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.profileCardWhite,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.profileIconOrange, size: 24),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              InkWell(
                onTap: onTapAction,
                borderRadius: BorderRadius.circular(20),
                child: isAddAction
                    ? Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.profileIconOrange.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          actionIcon,
                          color: AppColors.profileIconOrange,
                          size: 18,
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Icon(
                          actionIcon,
                          color: AppColors.profileIconOrange,
                          size: 20,
                        ),
                      ),
              ),
            ],
          ),
          if (child != null) child,
        ],
      ),
    );
  }
}
