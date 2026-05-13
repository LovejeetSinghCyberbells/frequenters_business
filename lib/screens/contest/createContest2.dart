import 'package:business_app/utils/constants.dart';
import 'package:business_app/widgets/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io';

class CreateContest2Screen extends StatefulWidget {
  final Map<String, dynamic> contestData;

  const CreateContest2Screen({Key? key, required this.contestData})
      : super(key: key);

  @override
  _CreateContest2ScreenState createState() => _CreateContest2ScreenState();
}

class _CreateContest2ScreenState extends State<CreateContest2Screen> {
  final TextEditingController _questionController = TextEditingController();
  final List<TextEditingController> _optionControllers = [];
  final TextEditingController _rewardForWinnerController =
      TextEditingController();
  final TextEditingController _rewardForParticipantsController =
      TextEditingController();
  final TextEditingController _rewardForShareController =
      TextEditingController();

  String questionType = 'Multiple Choice Questions';
  String rewardType = 'Points';
  bool isCustomerAnswer = false;
  bool isLoading = false;
  @override
  void initState() {
    super.initState();
    // Initialize with 4 option controllers
    for (int i = 0; i < 4; i++) {
      _optionControllers.add(TextEditingController());
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    for (var controller in _optionControllers) {
      controller.dispose();
    }
    _rewardForWinnerController.dispose();
    _rewardForParticipantsController.dispose();
    _rewardForShareController.dispose();
    super.dispose();
  }

  void _addOption() {
    if (_optionControllers.length < 6) {
      setState(() {
        _optionControllers.add(TextEditingController());
      });
    }
  }

  Widget _buildRewardFields() {
    switch (rewardType) {
      case 'Points':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Points for Winner',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _rewardForWinnerController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Example: 50',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Points for Participants',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _rewardForParticipantsController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Example: 20',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Points for Share',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _rewardForShareController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Example: 5',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
          ],
        );
      case 'Discount':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Discount for Winner',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _rewardForWinnerController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Example: 20%',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Discount for Participants',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _rewardForParticipantsController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Example: 10%',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Discount for Share',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _rewardForShareController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Example: 5%',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
          ],
        );
      case 'Free Item':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Free Item for Winner',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _rewardForWinnerController,
              decoration: InputDecoration(
                hintText: 'Example: Free Coffee',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Free Item for Participants',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _rewardForParticipantsController,
              decoration: InputDecoration(
                hintText: 'Example: Free Coffee',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Free Item for Share',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _rewardForShareController,
              decoration: InputDecoration(
                hintText: 'Example: Free Coffee',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
          ],
        );
      default:
        return Container();
    }
  }

  bool _validateForm() {
    if (_questionController.text.trim().isEmpty) {
      _showError('Please enter a question');
      return false;
    }

    if (!isCustomerAnswer) {
      bool hasEmptyOption = false;
      for (var controller in _optionControllers) {
        if (controller.text.trim().isEmpty) {
          hasEmptyOption = true;
          break;
        }
      }
      if (hasEmptyOption) {
        _showError('Please fill all options');
        return false;
      }
    }

    if (_rewardForWinnerController.text.trim().isEmpty) {
      _showError('Please enter reward for winner');
      return false;
    }

    return true;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showLoading(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(message),
          ],
        ),
      ),
    );
  }

  Future<void> _createContest() async {
    if (!_validateForm()) return;

    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('auth_token');

      if (token == null) {
        _showError('Authentication token not found. Please log in.');
        return;
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConstants.baseUrl}/business/contests'),
      );

      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      debugPrint('Headers: ${request.headers}');

      // Base fields
      final fields = <String, String>{
        'name': widget.contestData['name'] ?? '',
        'description': widget.contestData['description'] ?? '',
        'status': 'open',
        'start_date': widget.contestData['start_date']?.split('T')[0] ?? '',
        'end_date': widget.contestData['end_date']?.split('T')[0] ?? '',
        'start_time': widget.contestData['start_time'] ?? '',
        'end_time': widget.contestData['end_time'] ?? '',
        'max_participants':
            widget.contestData['max_participants']?.toString() ?? '',
        'question_type': isCustomerAnswer ? 'text_answer' : 'multiple_choice',
        'question_field': _questionController.text,
      };

      debugPrint('Initial fields: $fields');

      // Reward fields
      switch (rewardType) {
        case 'Points':
          fields.addAll({
            'reward_type': 'points',
            'winner_points': _rewardForWinnerController.text,
            'participant_points': _rewardForParticipantsController.text,
            'voter_points': _rewardForShareController.text,
          });
          break;
        case 'Discount':
          fields.addAll({
            'reward_type': 'discount',
            'winner_discount': _rewardForWinnerController.text,
            'participant_discount': _rewardForParticipantsController.text,
            'voter_discount': _rewardForShareController.text,
          });
          break;
        case 'Free Item':
          fields.addAll({
            'reward_type': 'free_item',
            'winner_free_item': _rewardForWinnerController.text,
            'participant_free_item': _rewardForParticipantsController.text,
            'voter_free_item': _rewardForShareController.text,
          });
          break;
      }

      debugPrint('Fields after reward: $fields');

      // ✅ Add all base fields first
      request.fields.addAll(fields);

      // ✅ Add options as indexed array fields (Laravel-compatible)
      if (!isCustomerAnswer) {
        final options = _optionControllers
            .where((controller) => controller.text.isNotEmpty)
            .map((controller) => controller.text)
            .toList();

        if (options.isEmpty) {
          _showError('Please add at least one option');
          return;
        }

        for (int i = 0; i < options.length; i++) {
          request.fields['options[$i]'] = options[i];
          debugPrint('Added option[$i]: ${options[i]}');
        }
      }

      // Add banner image
      if (widget.contestData['banner_image'] != null) {
        debugPrint(
            'Adding banner image: ${widget.contestData['banner_image']}');
        request.files.add(
          await http.MultipartFile.fromPath(
            'banner_image',
            widget.contestData['banner_image']!,
          ),
        );
      }

      debugPrint('Final request fields: ${request.fields}');

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: $responseBody');

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/dashboard1',
          (route) => false, // removes all previous routes
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contest created successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        final errorData = json.decode(responseBody);
        String errorMessage = errorData['message'] ??
            errorData['error'] ??
            'Failed to create contest';
        if (errorData['errors'] != null) {
          errorMessage +=
              '\n${(errorData['errors'] as Map<String, dynamic>).values.map((e) => e is List ? e.join(', ') : e.toString()).join('\n')}';
        }
        _showError(errorMessage);
      }
    } catch (e, stackTrace) {
      debugPrint('Error creating contest: $e');
      debugPrint('Stack trace: $stackTrace');
      if (mounted) _showError('Error creating contest: ${e.toString()}');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF005B71),
        elevation: 0,
        leading: CustomBackButton(
          size: 35,
        ),
        centerTitle: true,
        title: const Text(
          'Contest Question',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 30,
                  width: 30,
                  child: CircularProgressIndicator(
                    value: 1.0,
                    strokeWidth: 3,
                    backgroundColor: Color(0xFF005B71),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                const Text(
                  "2/2",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Business Information',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Question Type',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Radio<bool>(
                  value: false,
                  groupValue: isCustomerAnswer,
                  onChanged: (value) {
                    setState(() {
                      isCustomerAnswer = value!;
                    });
                  },
                  activeColor: const Color(0xFF0D5C6C),
                ),
                const Flexible(
                  child: Text(
                    'Multiple Choice Questions',
                    overflow: TextOverflow.visible,
                  ),
                ),
                const SizedBox(width: 16),
                Radio<bool>(
                  value: true,
                  groupValue: isCustomerAnswer,
                  onChanged: (value) {
                    setState(() {
                      isCustomerAnswer = value!;
                    });
                  },
                  activeColor: const Color(0xFF0D5C6C),
                ),
                const Flexible(
                  child: Text(
                    'Customer can write their own answers',
                    overflow: TextOverflow.visible,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Question Field',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _questionController,
              decoration: InputDecoration(
                hintText: 'Example: "What\'s our best-selling coffee?"',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
            if (!isCustomerAnswer) ...[
              const SizedBox(height: 16),
              const Text(
                'Answer Options',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              ...List.generate(
                _optionControllers.length,
                (index) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TextField(
                    controller: _optionControllers[index],
                    decoration: InputDecoration(
                      hintText: 'Option ${index + 1}',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                  ),
                ),
              ),
              if (_optionControllers.length < 6)
                TextButton(
                  onPressed: _addOption,
                  child: const Text(
                    'Add More Option',
                    style: TextStyle(
                      color: Color(0xFF0D5C6C),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 16),
            const Text(
              'Reward Type',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: rewardType,
                  isExpanded: true,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  items: ['Points', 'Discount', 'Free Item']
                      .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(e),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      rewardType = value!;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildRewardFields(),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Preview Contest',
                      style: TextStyle(
                        color: Color(0xFF0D5C6C),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      if (_validateForm()) {
                        _createContest();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D5C6C),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: isLoading
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(),
                          )
                        : const Text(
                            'Create Contest',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
