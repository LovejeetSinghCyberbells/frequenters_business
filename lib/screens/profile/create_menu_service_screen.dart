import 'dart:convert';
import 'dart:io';

import 'package:business_app/models/schedule_entry.dart';
import 'package:business_app/utils/constants.dart';
import 'package:business_app/widgets/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color kPrimary = Color(0xFF005B71);
const Color kAccent = Color(0xFF2F6D88);
const Color kTeal = Color(0xFF00796B); // teal.shade700 equivalent
const Color kTealLight = Color(0xFFE0F2F1);
const Color kBorder = Color(0xFFDDDDDD);
const Color kBackground = Color(0xFFF7F9FA);

const List<CategoryItem> kCategories = [
  CategoryItem(197, 'Fitness & Wellness'),
  CategoryItem(198, 'Beauty & Spa'),
  CategoryItem(199, 'Food & Beverages'),
  CategoryItem(200, 'Healthcare'),
];

const List<String> kDays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

class CreateMenuServiceScreen extends StatefulWidget {
  const CreateMenuServiceScreen({Key? key}) : super(key: key);

  @override
  State<CreateMenuServiceScreen> createState() =>
      _CreateMenuServiceScreenState();
}

class _CreateMenuServiceScreenState extends State<CreateMenuServiceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // --- Menu form state
  final _menuFormKey = GlobalKey<FormState>();
  final _menuNameCtrl = TextEditingController();
  final _menuDescCtrl = TextEditingController();
  final _menuPriceCtrl = TextEditingController();
  CategoryItem? _menuCategory;
  bool _menuAvailable = true;

  // --- Service form state
  final _serviceFormKey = GlobalKey<FormState>();
  final _serviceNameCtrl = TextEditingController();
  final _serviceDescCtrl = TextEditingController();
  final _servicePriceCtrl = TextEditingController();
  CategoryItem? _serviceCategory;
  int _durationHours = 1;
  int _durationMinutes = 30;
  final List<ScheduleEntry> _schedule =
      kDays.map((d) => ScheduleEntry(day: d)).toList();

  bool _isSubmitting = false;
  File? _menuPhoto;
  File? _servicePhoto;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _menuNameCtrl.dispose();
    _menuDescCtrl.dispose();
    _menuPriceCtrl.dispose();
    _serviceNameCtrl.dispose();
    _serviceDescCtrl.dispose();
    _servicePriceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime(int scheduleIndex, bool isStart) async {
    final entry = _schedule[scheduleIndex];
    final parts = (isStart ? entry.startTime : entry.endTime).split(':');
    final initial =
        TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: kTeal),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        final formatted =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
        if (isStart) {
          _schedule[scheduleIndex].startTime = formatted;
        } else {
          _schedule[scheduleIndex].endTime = formatted;
        }
      });
    }
  }

  void _submitMenu() async {
    try {
      if (!_menuFormKey.currentState!.validate()) return;
      setState(() => _isSubmitting = true);
      final prefs = await SharedPreferences.getInstance();

      final _token = prefs.getString('auth_token');

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConstants.baseUrl}/business/create-menu'),
      );

      request.headers.addAll({
        'Authorization': 'Bearer $_token',
        'Accept': 'application/json',
      });

      request.fields.addAll({
        'name': _menuNameCtrl.text.trim(),
        // 'grandcategory_id': _menuCategory!.id.toString().trim(),
        'grandcategory': _menuCategory!.label.trim(),
        // 'child_id': ,
        // 'parent_id': ,
        'description': _menuDescCtrl.text.trim(),
        'price': _menuPriceCtrl.text.trim(),
        'availability_status': _menuAvailable == true ? "1" : "0",
      });

      request.files.add(
        await http.MultipartFile.fromPath('photo', _menuPhoto!.path),
      );

      debugPrint('Request fields: ${request.fields}');

      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();

      debugPrint('Response status: ${streamedResponse.statusCode}');
      debugPrint('Response body: $responseBody');

      if (!mounted) return;

      if (streamedResponse.statusCode == 200 ||
          streamedResponse.statusCode == 201) {
        _showSnackBar('Menu created successfully!', isError: false);
        Navigator.pop(context);
      } else {
        final errorData = json.decode(responseBody);
        String errorMessage = errorData['message'] ??
            errorData['error'] ??
            'Failed to create Menu';
        if (errorData['errors'] != null) {
          errorMessage +=
              '\n${(errorData['errors'] as Map<String, dynamic>).values.map((e) => e is List ? e.join(', ') : e.toString()).join('\n')}';
        }
        _isSubmitting = false;
        _showSnackBar(errorMessage);
      }
    } catch (e) {
      debugPrint('Error sending request: $e');
      _isSubmitting = false;
      if (mounted) _showSnackBar('Error: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _submitService() async {
    try {
      if (!_serviceFormKey.currentState!.validate()) return;
      setState(() => _isSubmitting = true);
      final prefs = await SharedPreferences.getInstance();

      final _token = prefs.getString('auth_token');

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConstants.baseUrl}/business/service-post'),
      );

      request.headers.addAll({
        'Authorization': 'Bearer $_token',
        'Accept': 'application/json',
      });

      request.fields.addAll({
        'name': _serviceNameCtrl.text.trim(),
        // 'grandcategory_id': _menuCategory!.id.toString().trim(),
        'grandcategory': _serviceCategory!.label.trim(),
        // 'child_id': ,
        // 'parent_id': ,
        'description': _serviceDescCtrl.text.trim(),
        'duration': '$_durationHours:$_durationMinutes:00',
        'price': _servicePriceCtrl.text.trim(),
        'availability[0][day]': _schedule[0].day,
        'availability[0][start_time]': _schedule[0].startTime,
        'availability[0][end_time]': _schedule[0].endTime,
        'availability[0][is_open]': _schedule[0].isOpen == true ? "1" : "0",
        'availability[1][day]': _schedule[1].day,
        'availability[1][start_time]': _schedule[1].startTime,
        'availability[1][end_time]': _schedule[1].endTime,
        'availability[1][is_open]': _schedule[1].isOpen == true ? "1" : "0",
        'availability[2][day]': _schedule[2].day,
        'availability[2][start_time]': _schedule[2].startTime,
        'availability[2][end_time]': _schedule[2].endTime,
        'availability[2][is_open]': _schedule[2].isOpen == true ? "1" : "0",
        'availability[3][day]': _schedule[3].day,
        'availability[3][start_time]': _schedule[3].startTime,
        'availability[3][end_time]': _schedule[3].endTime,
        'availability[3][is_open]': _schedule[3].isOpen == true ? "1" : "0",
        'availability[4][day]': _schedule[4].day,
        'availability[4][start_time]': _schedule[4].startTime,
        'availability[4][end_time]': _schedule[4].endTime,
        'availability[4][is_open]': _schedule[4].isOpen == true ? "1" : "0",
        'availability[5][day]': _schedule[5].day,
        'availability[5][start_time]': _schedule[5].startTime,
        'availability[5][end_time]': _schedule[5].endTime,
        'availability[5][is_open]': _schedule[5].isOpen == true ? "1" : "0",
        'availability[6][day]': _schedule[6].day,
        'availability[6][start_time]': _schedule[6].startTime,
        'availability[6][end_time]': _schedule[6].endTime,
        'availability[6][is_open]': _schedule[6].isOpen == true ? "1" : "0",
      });

      request.files.add(
        await http.MultipartFile.fromPath('photo', _servicePhoto!.path),
      );

      debugPrint('Request fields: ${request.fields}');

      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();

      debugPrint('Response status: ${streamedResponse.statusCode}');
      debugPrint('Response body: $responseBody');

      if (!mounted) return;

      if (streamedResponse.statusCode == 200 ||
          streamedResponse.statusCode == 201) {
        _showSnackBar('Service created successfully!', isError: false);
        Navigator.pop(context);
      } else {
        final errorData = json.decode(responseBody);
        String errorMessage = errorData['message'] ??
            errorData['error'] ??
            'Failed to create Service';
        if (errorData['errors'] != null) {
          errorMessage +=
              '\n${(errorData['errors'] as Map<String, dynamic>).values.map((e) => e is List ? e.join(', ') : e.toString()).join('\n')}';
        }
        _isSubmitting = false;
        _showSnackBar(errorMessage);
      }
    } catch (e) {
      debugPrint('Error sending request: $e');
      _isSubmitting = false;
      if (mounted) _showSnackBar('Error: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSnackBar(String message, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: Duration(seconds: isError ? 4 : 2),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isError ? const Color(0xFFFFEBEB) : kTealLight,
            border: Border.all(
              color: isError
                  ? Colors.red.withOpacity(0.4)
                  : kTeal.withOpacity(0.4),
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isError
                      ? Colors.red.withOpacity(0.12)
                      : kTeal.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isError ? LucideIcons.xCircle : LucideIcons.checkCircle,
                  color: isError ? Colors.red : kTeal,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),

              // Message
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isError ? 'Something went wrong' : 'Success',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isError ? Colors.red.shade700 : kTeal,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      message,
                      style: TextStyle(
                        fontSize: 12,
                        color: isError
                            ? Colors.red.shade600
                            : const Color(0xFF00695C),
                        height: 1.3,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Dismiss button
              GestureDetector(
                onTap: () => ScaffoldMessenger.of(context).clearSnackBars(),
                child: Icon(
                  LucideIcons.x,
                  size: 16,
                  color: isError ? Colors.red.shade400 : kTeal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: 80,
        backgroundColor: kPrimary,
        elevation: 0,
        leading: CustomBackButton(
          size: 35,
        ),
        title: const Text(
          'Add Menu / Service',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(24),
            ),
            child: TabBar(
              controller: _tabController,
              dividerColor: Colors.transparent,
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              labelColor: kPrimary,
              unselectedLabelColor: Colors.white,
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              unselectedLabelStyle:
                  const TextStyle(fontWeight: FontWeight.w400, fontSize: 13),
              tabs: const [
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(LucideIcons.utensils, size: 15),
                      SizedBox(width: 6),
                      Text('Menu Item'),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(LucideIcons.briefcase, size: 15),
                      SizedBox(width: 6),
                      Text('Service'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMenuForm(),
          _buildServiceForm(),
        ],
      ),
    );
  }

  Widget _buildMenuForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _menuFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader(
                icon: LucideIcons.shoppingBag,
                title: 'Menu Details',
                subtitle: 'Fill in the details for your menu item'),
            const SizedBox(height: 20),

            // Photo upload
            _photoUploadBox(isMenu: true),
            const SizedBox(height: 20),

            // Name
            _fieldLabel('Item Name', required: true),
            _textField(
              controller: _menuNameCtrl,
              hint: 'e.g. Mimosa',
              icon: LucideIcons.tag,
              validator: (v) =>
                  v == null || v.isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),

            // Category + Price row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldLabel('Category', required: true),
                      _categoryDropdown(
                        value: _menuCategory,
                        onChanged: (v) => setState(() => _menuCategory = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldLabel('Price (₹)', required: true),
                      _textField(
                        controller: _menuPriceCtrl,
                        hint: '650',
                        icon: LucideIcons.indianRupee,
                        keyboardType: TextInputType.number,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Required' : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Description
            _fieldLabel('Description'),
            _textArea(
              controller: _menuDescCtrl,
              hint: 'e.g. Delicious & cheesy...',
            ),
            const SizedBox(height: 16),

            // Availability toggle
            _availabilityToggle(),
            const SizedBox(height: 32),

            // Submit
            _submitButton(
              label: 'Create Menu Item',
              icon: LucideIcons.plus,
              onPressed: _submitMenu,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _serviceFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader(
                icon: LucideIcons.sparkles,
                title: 'Service Details',
                subtitle: 'Fill in the details for your bookable service'),
            const SizedBox(height: 20),

            // Photo upload
            _photoUploadBox(isMenu: false),
            const SizedBox(height: 20),

            // Name
            _fieldLabel('Service Name', required: true),
            _textField(
              controller: _serviceNameCtrl,
              hint: 'e.g. Weight Training',
              icon: LucideIcons.tag,
              validator: (v) =>
                  v == null || v.isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),

            // Category + Price row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldLabel('Category', required: true),
                      _categoryDropdown(
                        value: _serviceCategory,
                        onChanged: (v) => setState(() => _serviceCategory = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldLabel('Price (₹)', required: true),
                      _textField(
                        controller: _servicePriceCtrl,
                        hint: '999',
                        icon: LucideIcons.indianRupee,
                        keyboardType: TextInputType.number,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Required' : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Duration
            _fieldLabel('Duration'),
            _durationPicker(),
            const SizedBox(height: 16),

            // Description
            _fieldLabel('Description'),
            _textArea(
              controller: _serviceDescCtrl,
              hint: 'Describe what this service includes...',
              maxLines: 4,
            ),
            const SizedBox(height: 24),

            // Schedule
            _scheduleSection(),
            const SizedBox(height: 32),

            // Submit
            _submitButton(
              label: 'Create Service',
              icon: LucideIcons.plus,
              onPressed: _submitService,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(
      {required IconData icon,
      required String title,
      required String subtitle}) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: kTealLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: kTeal, size: 22),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87)),
            Text(subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ],
    );
  }

// ── Image picker function ────────────────────────────────────────────────────

  Future<void> _pickImage({required bool isMenu}) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Upload Photo',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Choose a source to upload your image',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 20),

              // Camera option
              _sourceOption(
                icon: LucideIcons.camera,
                label: 'Take a Photo',
                subtitle: 'Use your camera',
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? file = await _picker.pickImage(
                    source: ImageSource.camera,
                    imageQuality: 85,
                    maxWidth: 1080,
                  );
                  if (file != null) {
                    setState(() {
                      if (isMenu) {
                        _menuPhoto = File(file.path);
                      } else {
                        _servicePhoto = File(file.path);
                      }
                    });
                  }
                },
              ),

              const SizedBox(height: 10),

              // Gallery option
              _sourceOption(
                icon: LucideIcons.image,
                label: 'Choose from Gallery',
                subtitle: 'Browse your photo library',
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? file = await _picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 85,
                    maxWidth: 1080,
                  );
                  if (file != null) {
                    setState(() {
                      if (isMenu) {
                        _menuPhoto = File(file.path);
                      } else {
                        _servicePhoto = File(file.path);
                      }
                    });
                  }
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

// ── Source option tile (used inside the bottom sheet) ────────────────────────

  Widget _sourceOption({
    required IconData icon,
    required String label,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: kBackground,
          border: Border.all(color: kBorder),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: kTealLight,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: kTeal, size: 20),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const Spacer(),
            const Icon(LucideIcons.chevronRight, color: Colors.grey, size: 18),
          ],
        ),
      ),
    );
  }

// ── Updated photo upload box ─────────────────────────────────────────────────

  Widget _photoUploadBox({required bool isMenu}) {
    final File? photo = isMenu ? _menuPhoto : _servicePhoto;

    return GestureDetector(
      onTap: () => _pickImage(isMenu: isMenu),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: photo != null ? 180 : 110,
        decoration: BoxDecoration(
          color: kBackground,
          border: Border.all(
            color:
                photo != null ? kTeal.withOpacity(0.6) : kTeal.withOpacity(0.4),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: photo != null

            // ── Preview state ──────────────────────────────────────────────────
            ? Stack(
                fit: StackFit.expand,
                children: [
                  // Image preview
                  ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.file(
                      photo,
                      fit: BoxFit.cover,
                    ),
                  ),

                  // Dark overlay at bottom
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(11)),
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.55),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(LucideIcons.pencil,
                              size: 14, color: Colors.white),
                          const SizedBox(width: 6),
                          const Text(
                            'Tap to change photo',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Spacer(),
                          // Remove button
                          GestureDetector(
                            onTap: () => setState(() {
                              if (isMenu) {
                                _menuPhoto = null;
                              } else {
                                _servicePhoto = null;
                              }
                            }),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.85),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(LucideIcons.trash2,
                                  size: 13, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )

            // ── Empty state ────────────────────────────────────────────────────
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: kTealLight,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(LucideIcons.uploadCloud,
                        color: kTeal, size: 20),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap to upload photo',
                    style: TextStyle(
                      color: kTeal,
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'PNG, JPG up to 5MB',
                    style: TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _fieldLabel(String label, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: kAccent,
            letterSpacing: 0.2,
          ),
          children: required
              ? const [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: Colors.red),
                  )
                ]
              : [],
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontSize: 14, color: Colors.black87),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        prefixIcon: Icon(icon, color: kAccent, size: 18),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        filled: true,
        fillColor: kBackground,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: kTeal, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
    );
  }

  Widget _textArea({
    required TextEditingController controller,
    required String hint,
    int maxLines = 3,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 14, color: Colors.black87),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        contentPadding: const EdgeInsets.all(14),
        filled: true,
        fillColor: kBackground,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: kTeal, width: 1.5),
        ),
      ),
    );
  }

  Widget _categoryDropdown({
    required CategoryItem? value,
    required ValueChanged<CategoryItem?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: kBackground,
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<CategoryItem>(
          value: value,
          isExpanded: true,
          hint: const Text('Select',
              style: TextStyle(color: Colors.grey, fontSize: 14)),
          icon:
              const Icon(LucideIcons.chevronsUpDown, color: kAccent, size: 16),
          items: kCategories
              .map((c) => DropdownMenuItem(
                    value: c,
                    child: Text(c.label,
                        style: const TextStyle(
                            fontSize: 13, color: Colors.black87)),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _availabilityToggle() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: kBackground,
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.clock, color: kAccent, size: 18),
          const SizedBox(width: 10),
          const Expanded(
            child: Text('Available for orders',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87)),
          ),
          GestureDetector(
            onTap: () => setState(() => _menuAvailable = !_menuAvailable),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 46,
              height: 26,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                color: _menuAvailable ? kTeal : Colors.grey.shade300,
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                alignment: _menuAvailable
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _menuAvailable ? kTealLight : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(
                  color: _menuAvailable ? kTeal.withOpacity(0.4) : kBorder),
            ),
            child: Text(
              _menuAvailable ? 'Available' : 'Unavailable',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _menuAvailable ? kTeal : Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _durationPicker() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: kBackground,
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.timer, color: kAccent, size: 18),
          const SizedBox(width: 10),
          const Text('Duration',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87)),
          const Spacer(),
          _durationSegment(
            value: _durationHours,
            unit: 'hr',
            max: 12,
            onChanged: (v) => setState(() => _durationHours = v),
          ),
          const SizedBox(width: 8),
          const Text(':',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey)),
          const SizedBox(width: 8),
          _durationSegment(
            value: _durationMinutes,
            unit: 'min',
            max: 11,
            step: 5,
            onChanged: (v) => setState(() => _durationMinutes = v),
          ),
        ],
      ),
    );
  }

  Widget _durationSegment({
    required int value,
    required String unit,
    required int max,
    int step = 1,
    required ValueChanged<int> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              if (value - step >= 0) onChanged(value - step);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: const Icon(Icons.remove, size: 14, color: kAccent),
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              '$value $unit',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87),
            ),
          ),
          GestureDetector(
            onTap: () {
              if (value + step <= max * step) onChanged(value + step);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: const Icon(Icons.add, size: 14, color: kAccent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _scheduleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: kTealLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child:
                  const Icon(LucideIcons.calendarDays, color: kTeal, size: 18),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Weekly Schedule',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87)),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.4,
                  child: Text('Set operating hours for each day',
                      style: TextStyle(fontSize: 11, color: Colors.grey)),
                ),
              ],
            ),
            const Spacer(),
            // Bulk actions
            GestureDetector(
              onTap: () => setState(() {
                for (var e in _schedule) {
                  e.isOpen = true;
                }
              }),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  border: Border.all(color: kTeal),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text('All open',
                    style: TextStyle(
                        fontSize: 11,
                        color: kTeal,
                        fontWeight: FontWeight.w500)),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => setState(() {
                for (var e in _schedule) {
                  e.isOpen = false;
                }
              }),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  border: Border.all(color: kBorder),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text('All closed',
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500)),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Column headers
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            children: const [
              SizedBox(width: 88),
              Expanded(
                child: Text('Start',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4)),
              ),
              Expanded(
                child: Text('End',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4)),
              ),
              SizedBox(width: 52),
            ],
          ),
        ),

        // Day rows
        ...List.generate(_schedule.length, (i) {
          final entry = _schedule[i];
          return _scheduleRow(i, entry);
        }),
      ],
    );
  }

  Widget _scheduleRow(int index, ScheduleEntry entry) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: entry.isOpen ? Colors.white : kBackground,
        border: Border.all(
          color: entry.isOpen ? kTeal.withOpacity(0.25) : kBorder,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          // Day name
          SizedBox(
            width: 80,
            child: Text(
              entry.day.substring(0, 3),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: entry.isOpen ? Colors.black87 : Colors.grey,
              ),
            ),
          ),

          // Start time
          Expanded(
            child: GestureDetector(
              onTap: entry.isOpen ? () => _pickTime(index, true) : null,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  color: entry.isOpen
                      ? kTealLight.withOpacity(0.5)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: entry.isOpen ? kTeal.withOpacity(0.3) : kBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.clock3,
                        size: 12, color: entry.isOpen ? kTeal : Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      entry.startTime,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: entry.isOpen ? kTeal : Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // End time
          Expanded(
            child: GestureDetector(
              onTap: entry.isOpen ? () => _pickTime(index, false) : null,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  color: entry.isOpen
                      ? kTealLight.withOpacity(0.5)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: entry.isOpen ? kTeal.withOpacity(0.3) : kBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.clock3,
                        size: 12, color: entry.isOpen ? kTeal : Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      entry.endTime,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: entry.isOpen ? kTeal : Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Toggle
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () => setState(() => entry.isOpen = !entry.isOpen),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 40,
              height: 22,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                color: entry.isOpen ? kTeal : Colors.grey.shade300,
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                alignment:
                    entry.isOpen ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _submitButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimary,
          disabledBackgroundColor: kPrimary.withOpacity(0.6),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: _isSubmitting
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
