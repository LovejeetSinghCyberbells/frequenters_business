import 'dart:io';

import 'package:business_app/screens/other/constants.dart';
import 'package:business_app/utils/constants.dart';
import 'package:business_app/widgets/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class BusinessInfoScreen extends StatefulWidget {
  @override
  _BusinessInfoScreenState createState() => _BusinessInfoScreenState();
}

class _BusinessInfoScreenState extends State<BusinessInfoScreen> {
  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _socialMediaController = TextEditingController();
  final TextEditingController _address1Controller = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _zipCodeController = TextEditingController();
  String _latitude = '';
  String _longitude = '';

  // final String baseUrl = 'https://6b3d-182-75-59-122.ngrok-free.app';
  String? _token;
  int? _businessId;
  bool _isLoading = false;

  static const double _headerHeight = 200.0;
  static const double _avatarRadius = 45.0;
  static const double _avatarOverlap = _avatarRadius;

  @override
  void initState() {
    super.initState();
    _loadTokenAndBusinessId().then((_) {
      if (_token != null && _businessId != null) {
        _fetchBusinessDetails();
      }
    });
  }

  Future<void> _loadTokenAndBusinessId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _token = prefs.getString('auth_token');
      _businessId = prefs.getInt('business_id');
    });
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _websiteController.dispose();
    _socialMediaController.dispose();
    _address1Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _zipCodeController.dispose();
    super.dispose();
  }

  Future<void> _fetchBusinessDetails() async {
    if (_token == null || _businessId == null) return;

    setState(() => _isLoading = true);

    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/customer/business-detail/$_businessId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          final business = data['business'] ?? {};
          _businessNameController.text = business['name'] ?? '';
          _emailController.text = business['email'] ?? '';
          _phoneController.text = business['phone']?.toString() ?? '';
          _websiteController.text = business['website']?.toString() ?? '';
          _socialMediaController.text =
              business['social_links']?.toString() ?? '';

          final addressList = data['business_address'] as List<dynamic>?;
          if (addressList != null && addressList.isNotEmpty) {
            final address = addressList[0];
            _address1Controller.text = address['address1']?.toString() ?? '';
            _cityController.text = address['city']?.toString() ?? '';
            _stateController.text = address['state']?.toString() ?? '';
            _countryController.text = address['country']?.toString() ?? '';
            _zipCodeController.text = address['zip_code']?.toString() ?? '';
            _latitude = address['latitude']?.toString() ?? '';
            _longitude = address['longitude']?.toString() ?? '';
          } else {
            _address1Controller.text = '';
            _cityController.text = '';
            _stateController.text = '';
            _countryController.text = '';
            _zipCodeController.text = '';
            _latitude = '';
            _longitude = '';
          }
        });
      } else {
        _showSnack('Failed to fetch business details');
      }
    } catch (e) {
      _showSnack('Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateBusinessProfile() async {
    if (_token == null) {
      _showSnack('Authentication token not found');
      return;
    }

    if (_businessNameController.text.isEmpty) {
      _showSnack('Please enter business name');
      return;
    }

    if (_emailController.text.isEmpty ||
        !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
            .hasMatch(_emailController.text)) {
      _showSnack('Please enter a valid email address');
      return;
    }

    setState(() => _isLoading = true);

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConstants.baseUrl}/business/update-profile'),
      );

      request.headers['Authorization'] = 'Bearer $_token';
      request.fields['name'] = _businessNameController.text;
      request.fields['email'] = _emailController.text;
      request.fields['phone'] = _phoneController.text;
      request.fields['address1'] = _address1Controller.text;
      request.fields['city'] = _cityController.text;
      request.fields['state'] = _stateController.text;
      request.fields['country'] = _countryController.text;
      request.fields['zip_code'] = _zipCodeController.text;
      request.fields['latitude'] = _latitude;
      request.fields['longitude'] = _longitude;
      request.fields['website'] = _websiteController.text;
      request.fields['social_links'] = _socialMediaController.text;

      var response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        _showSnack('Profile updated successfully');
        Navigator.pop(context);
      } else {
        print('Update failed: ${response.statusCode}, Body: $responseBody');
        _showSnack('Failed to update profile');
      }
    } catch (e) {
      _showSnack('Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  File? _pickedImage;

  Future<void> _pickImage(BuildContext ctx) async {
    final picker = ImagePicker();
    showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF0B6A88)),
              title: const Text('Take a photo'),
              onTap: () async {
                Navigator.pop(ctx);
                final XFile? image = await picker.pickImage(
                  source: ImageSource.camera,
                  imageQuality: 80,
                );
                if (image != null) {
                  setState(() => _pickedImage = File(image.path));
                }
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.photo_library, color: Color(0xFF0B6A88)),
              title: const Text('Choose from gallery'),
              onTap: () async {
                Navigator.pop(ctx);
                final XFile? image = await picker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 80,
                );
                if (image != null) {
                  setState(() => _pickedImage = File(image.path));
                }
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: _headerHeight + _avatarOverlap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: _headerHeight,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              child: Image.asset(
                'assets/images/profile_bg.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 4,
            left: 4,
            child: CustomBackButton(size: 35,),
          ),
          Positioned(
            bottom: 0,
            right: 120,
            child: Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: _avatarRadius,
                    backgroundColor: const Color(0xFF0B6A88),
                    backgroundImage:
                        _pickedImage != null ? FileImage(_pickedImage!) : null,
                    child: _pickedImage == null
                        ? Text(
                            _businessNameController.text.isNotEmpty
                                ? _businessNameController.text[0].toUpperCase()
                                : 'B',
                            style: const TextStyle(
                                fontSize: 40, color: Colors.white),
                          )
                        : null,
                  ),
                  GestureDetector(
                    onTap: () => _pickImage(context),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt,
                          size: 18, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Business Name'),
          const SizedBox(height: 8),
          customTextField(
            hintText: 'Business Name',
            controller: _businessNameController,
            validator: (v) => v!.isEmpty ? 'Please enter business name' : null,
          ),
          const SizedBox(height: 16),
          _label('Email Address'),
          const SizedBox(height: 8),
          customTextField(
            hintText: 'Enter Email Address',
            controller: _emailController,
            validator: (v) {
              if (v!.isEmpty) return 'Please enter email address';
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v)) {
                return 'Enter a valid email';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          _label('Phone Number'),
          const SizedBox(height: 8),
          customTextField(
            hintText: '+1 000 000 0000',
            controller: _phoneController,
            validator: (v) => v!.isEmpty ? 'Enter phone number' : null,
          ),
          const SizedBox(height: 16),
          _label('Location'),
          const SizedBox(height: 8),
          customTextField(
            hintText: 'www.abc.com',
            controller: _websiteController,
          ),
          const SizedBox(height: 16),
          _label('Social Media Links'),
          const SizedBox(height: 8),
          TextField(
            controller: _socialMediaController,
            decoration: InputDecoration(
              hintText: 'Paste link',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 24),
          AppConstants.fullWidthButton(
            onPressed: _updateBusinessProfile,
            text: 'Save',
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 16),
                  _buildForm(),
                ],
              ),
            ),
    );
  }
}
