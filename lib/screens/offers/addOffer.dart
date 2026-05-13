import 'dart:convert';
import 'package:business_app/utils/constants.dart';
import 'package:business_app/widgets/custom_back_button.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';

class AddOfferScreen extends StatefulWidget {
  @override
  _AddOfferScreenState createState() => _AddOfferScreenState();
}

class _AddOfferScreenState extends State<AddOfferScreen> {
  // ──────────────────── STATE ────────────────────
  double _discount = 40;

  final List<String> _capOptions = [
    'No MAX CAP',
    r'$120',
    r'$100',
    r'$80',
    r'$60',
    r'$40',
  ];
  String _selectedCap = r'$100';

  final List<String> _applicableOptions = [
    'New Users',
    'Regular Users',
    'Daily Users',
  ];
  String _selectedApplicable = 'New Users';

  String _selectedSlot = 'All Day';
  String _selectedRunRange = 'Entire Week';

  DateTime? _startDate;
  DateTime? _endDate;
  String _startDateLabel = 'Start Date';
  String _endDateLabel = 'End Date';

  bool _agree = false;
  bool isLoading = false;

  final TextEditingController _taglineController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  File? _bannerImage;
  String? _token;

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  @override
  void dispose() {
    _taglineController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // ──────────────────── INIT ────────────────────

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _token = prefs.getString('auth_token');
    });
    if (_token == null && mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  // ──────────────────── IMAGE PICKER ────────────────────

  Future<void> _pickBannerImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _bannerImage = File(pickedFile.path);
        });
      } else {
        if (mounted) {
          _showSnackBar('No image selected');
        }
      }
    } catch (e) {
      if (mounted) _showSnackBar('Error picking image: $e');
    }
  }

  // ──────────────────── MAPPERS ────────────────────

  String _mapApplicableUsers(String displayValue) {
    switch (displayValue) {
      case 'New Users':
        return 'new';
      case 'Regular Users':
        return 'regular';
      case 'Daily Users':
        return 'daily';
      default:
        return 'new';
    }
  }

  String _mapOfferTime(String displayValue) {
    switch (displayValue) {
      case 'All Day':
        return 'all_day';
      case 'Morning Only':
        return 'morning_only';
      case 'Evening Only':
        return 'evening_only';
      default:
        return 'all_day';
    }
  }

  String _mapApplicableDays(String displayValue) {
    switch (displayValue) {
      case 'Entire Week':
        return 'Entire Week';
      case 'Mon–Thu':
        return 'Mon-Thu'; // ✅ API uses hyphen not en-dash
      case 'Fri–Sun':
        return 'Fri-Sun'; // ✅ API uses hyphen not en-dash
      default:
        return 'Entire Week';
    }
  }

  // ──────────────────── SUBMIT ────────────────────

  Future<void> _submitOffer() async {
    if (!mounted) return;
    setState(() => isLoading = true);

    if (_token == null) {
      _showSnackBar('Please log in to continue');
      setState(() => isLoading = false);
      return;
    }
    if (_startDate == null || _endDate == null) {
      _showSnackBar('Please select start and end dates');
      setState(() => isLoading = false);
      return;
    }
    if (_bannerImage == null) {
      _showSnackBar('Please upload a banner image');
      setState(() => isLoading = false);
      return;
    }
    if (_descriptionController.text.trim().isEmpty) {
      _showSnackBar('Please enter a description');
      setState(() => isLoading = false);
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    // ✅ Safe business_id read (handles both int and string stored types)
    int? businessId;
    try {
      businessId = prefs.getInt('business_id');
    } catch (_) {
      final raw = prefs.getString('business_id');
      businessId = int.tryParse(raw ?? '');
    }

    if (businessId == null) {
      _showSnackBar('Error fetching your details, please try again.');
      setState(() => isLoading = false);
      return;
    }

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(
            '${ApiConstants.baseUrl}/business/offers'),
      );

      request.headers.addAll({
        'Authorization': 'Bearer $_token',
        'Accept': 'application/json',
      });

      final capValue = _selectedCap == 'No MAX CAP'
          ? '120'
          : _selectedCap.replaceAll(r'$', '');

      final title =
          '${_discount.round()}% OFF up to ${_selectedCap == 'No MAX CAP' ? '\$80' : _selectedCap}';

      final applicableUsers = _mapApplicableUsers(_selectedApplicable);
      final offerTime = _mapOfferTime(_selectedSlot);
      final applicableDays = _mapApplicableDays(_selectedRunRange);

      debugPrint('applicable_users: $applicableUsers');
      debugPrint('offer_time: $offerTime');
      debugPrint('applicable_days: $applicableDays');

      request.fields.addAll({
        'business_id': businessId.toString(),
        'title': title,
        'discount_percentage': _discount.round().toString(),
        'discount_cap': capValue,
        'applicable_users': applicableUsers,
        'offer_time': offerTime,
        'campaign_start_date': DateFormat('yyyy-MM-dd').format(_startDate!),
        'campaign_start_time': '10:00:00',
        'campaign_end_date': DateFormat('yyyy-MM-dd').format(_endDate!),
        'campaign_end_time': '20:00:00',
        'applicable_days': applicableDays,
        'min_order_value': '100',
        'terms_and_conditions': 'Offer applicable to all menu items.',
        'description': _descriptionController.text.trim(),
        'status': 'published',
      });

      // ✅ Attach banner as actual file (not base64)
      request.files.add(
        await http.MultipartFile.fromPath('banner', _bannerImage!.path),
      );

      debugPrint('Request fields: ${request.fields}');

      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();

      debugPrint('Response status: ${streamedResponse.statusCode}');
      debugPrint('Response body: $responseBody');

      if (!mounted) return;

      if (streamedResponse.statusCode == 200 ||
          streamedResponse.statusCode == 201) {
        _showSnackBar('Offer created successfully!', isError: false);
        Navigator.pop(context);
      } else {
        final errorData = json.decode(responseBody);
        String errorMessage = errorData['message'] ??
            errorData['error'] ??
            'Failed to create offer';
        if (errorData['errors'] != null) {
          errorMessage += '\n' +
              (errorData['errors'] as Map<String, dynamic>)
                  .values
                  .map((e) => e is List ? e.join(', ') : e.toString())
                  .join('\n');
        }
        _showSnackBar(errorMessage);
      }
    } catch (e) {
      debugPrint('Error sending request: $e');
      if (mounted) _showSnackBar('Error: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showSnackBar(String message, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  // ──────────────────── DATE PICKERS ────────────────────

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        _startDateLabel = DateFormat('d MMM yyyy').format(picked);
        // Reset end date if it's before new start date
        if (_endDate != null && _endDate!.isBefore(picked)) {
          _endDate = null;
          _endDateLabel = 'End Date';
        }
      });
    }
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? (_startDate ?? DateTime.now()),
      firstDate: _startDate ?? DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _endDate = picked;
        _endDateLabel = DateFormat('d MMM yyyy').format(picked);
      });
    }
  }

  // ──────────────────── BUILD ────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF005B71),
        elevation: 0,
        leading: CustomBackButton(size: 35,),
        centerTitle: true,
        title: const Text(
          'Create New Offer',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Select Your Discount'),
            Center(
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '${_discount.round()}% OFF',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    TextSpan(
                      text: _selectedCap == 'No MAX CAP'
                          ? '  (No Max Cap)'
                          : '  up to $_selectedCap',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.normal,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Slider(
              value: _discount,
              min: 0,
              max: 100,
              divisions: 100,
              label: '${_discount.round()}%',
              activeColor: Colors.teal,
              onChanged: (v) => setState(() => _discount = v),
            ),
            _chipRow(
              items: _capOptions,
              selected: _selectedCap,
              onSelected: (v) => setState(() => _selectedCap = v),
              borderRadius: 12,
            ),
            const SizedBox(height: 16),
            _sectionTitle('Discount Applicable'),
            _chipRow(
              items: _applicableOptions,
              selected: _selectedApplicable,
              onSelected: (v) => setState(() => _selectedApplicable = v),
            ),
            const SizedBox(height: 16),
            _sectionTitle('Select Time'),
            _chipRowTimeSlots(
              items: [
                {'label': 'All Day', 'subtext': '24 Hours'},
                {'label': 'Morning Only', 'subtext': '7–11 AM'},
                {'label': 'Evening Only', 'subtext': '5–10 PM'},
              ],
              selectedLabel: _selectedSlot,
              onSelected: (v) => setState(() => _selectedSlot = v),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _datePickerWithLabel(
                    label: 'Start Date',
                    date: _startDateLabel,
                    onTap: _pickStartDate,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _datePickerWithLabel(
                    label: 'End Date',
                    date: _endDateLabel,
                    onTap: _pickEndDate,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _sectionTitle('Run This Offer'),
            _chipRow(
              items: ['Entire Week', 'Mon–Thu', 'Fri–Sun'],
              selected: _selectedRunRange,
              onSelected: (v) => setState(() => _selectedRunRange = v),
            ),
            const SizedBox(height: 16),
            _sectionTitle('Tagline'),
            _customTextField(
              controller: _taglineController,
              hintText: 'Sip & Save! Limited-Time Offer!',
            ),
            const SizedBox(height: 16),
            _sectionTitle('Description'),
            _customTextField(
              controller: _descriptionController,
              hintText: 'Write a Description',
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            _sectionTitle('Upload Banner'),
            _bannerUploadArea(),
            const SizedBox(height: 16),
            _sectionTitle('Offer Details'),
            _offerDetail(
                '• Offer Applicable for: All users in all menu items, excluding MRP items'),
            _offerDetail('• Minimum order value: \$100'),
            Row(
              children: [
                Checkbox(
                  value: _agree,
                  onChanged: (v) => setState(() => _agree = v!),
                ),
                Flexible(
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(color: Colors.black),
                      children: [
                        TextSpan(text: "I've read and agree with the "),
                        TextSpan(
                          text: 'Terms and Conditions',
                          style: TextStyle(
                              color: Colors.teal,
                              fontWeight: FontWeight.bold),
                        ),
                        TextSpan(text: ' and the '),
                        TextSpan(
                          text: 'Privacy Policy',
                          style: TextStyle(
                              color: Colors.teal,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _agree && !isLoading ? _submitOffer : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF316A82),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Activate Offer',
                        style: TextStyle(color: Colors.white),
                      ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ──────────────────── WIDGET HELPERS ────────────────────

  Widget _sectionTitle(String title) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          title,
          style: TextStyle(
              color: Colors.grey.shade700, fontWeight: FontWeight.w600),
        ),
      );

  Widget _chipRow({
    required List<String> items,
    required String selected,
    required Function(String) onSelected,
    double borderRadius = 8,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: items.map((item) {
          final isSelected = item == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(item),
              selected: isSelected,
              onSelected: (_) => onSelected(item),
              selectedColor: Colors.teal.shade700,
              backgroundColor: const Color.fromRGBO(227, 239, 243, 1),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: FontWeight.w500,
              ),
              visualDensity:
                  const VisualDensity(horizontal: -1, vertical: -2),
              side:
                  const BorderSide(color: Color.fromRGBO(227, 239, 243, 1)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(borderRadius)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _chipRowTimeSlots({
    required List<Map<String, String>> items,
    required String selectedLabel,
    required Function(String) onSelected,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(227, 239, 243, 1),
        borderRadius: BorderRadius.circular(18),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: items.map((item) {
            final isSelected = item['label'] == selectedLabel;
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: GestureDetector(
                onTap: () => onSelected(item['label']!),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            )
                          ]
                        : [],
                  ),
                  child: Column(
                    children: [
                      Text(
                        item['label']!,
                        style: const TextStyle(
                          color: Color(0xFF115D77),
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item['subtext']!,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _bannerUploadArea() {
    return GestureDetector(
      onTap: _pickBannerImage,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: _bannerImage == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.upload_file,
                        size: 40, color: Colors.grey.shade400),
                    const SizedBox(height: 8),
                    const Text('Upload Banner',
                        style: TextStyle(color: Colors.grey)),
                  ],
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    _bannerImage!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: 120,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _offerDetail(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(text,
            style: const TextStyle(fontSize: 13, color: Colors.black)),
      );

  Widget _datePickerWithLabel({
    required String label,
    required String date,
    required VoidCallback onTap,
  }) {
    return Column(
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
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(
                  color: const Color.fromRGBO(197, 198, 204, 1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  date,
                  style: TextStyle(
                    color: date.contains('Date')
                        ? const Color.fromRGBO(143, 144, 152, 1)
                        : Colors.black,
                    fontSize: 14,
                  ),
                ),
                Icon(Icons.calendar_today_outlined,
                    size: 18, color: Colors.grey.shade500),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _customTextField({
    TextEditingController? controller,
    required String hintText,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hintText,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade400),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade400),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF005B71)),
        ),
      ),
    );
  }
}