// lib/screens/onboarding/driver_details_screen.dart

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';

class DriverDetailsScreen extends StatefulWidget {
  final String name;
  final String phone;
  final String email;

  const DriverDetailsScreen({
    super.key,
    required this.name,
    required this.phone,
    this.email = '',
  });

  @override
  State<DriverDetailsScreen> createState() => _DriverDetailsScreenState();
}

class _DriverDetailsScreenState extends State<DriverDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _licenseController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();

  File? _profileImage;
  final bool _isLoading = false;
  DateTime? _licenseExpiryDate;

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _licenseController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Choose Profile Photo',
                style: AppTextStyles.h3,
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: AppColors.primary),
                title: Text('Take Photo', style: AppTextStyles.bodyMedium),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? photo = await _picker.pickImage(
                    source: ImageSource.camera,
                    maxWidth: 800,
                    maxHeight: 800,
                    imageQuality: 80,
                  );
                  if (photo != null) {
                    setState(() => _profileImage = File(photo.path));
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: AppColors.primary),
                title: Text('Choose from Gallery', style: AppTextStyles.bodyMedium),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? photo = await _picker.pickImage(
                    source: ImageSource.gallery,
                    maxWidth: 800,
                    maxHeight: 800,
                    imageQuality: 80,
                  );
                  if (photo != null) {
                    setState(() => _profileImage = File(photo.path));
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _selectExpiryDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _licenseExpiryDate = picked);
    }
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;

    if (_profileImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload your profile photo'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_licenseExpiryDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select license expiry date'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Navigate to vehicle details
    Navigator.pushNamed(
      context,
      '/vehicle-details',
      arguments: {
        'name': widget.name,
        'phone': widget.phone,
        'email': widget.email,
        'licenseNumber': _licenseController.text,
        'licenseExpiry': _licenseExpiryDate,
        'address': _addressController.text,
        'city': _cityController.text,
        'state': _stateController.text,
        'pincode': _pincodeController.text,
        'profileImage': _profileImage?.path,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Step 1 of 3',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress Bar
            const LinearProgressIndicator(
              value: 0.33,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        'Driver Details',
                        style: AppTextStyles.h1.copyWith(fontSize: 28),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Please provide your personal information',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Profile Photo
                      Center(
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: _pickImage,
                              child: Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.primary,
                                    width: 3,
                                  ),
                                  image: _profileImage != null
                                      ? DecorationImage(
                                          image: FileImage(_profileImage!),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: _profileImage == null
                                    ? const Icon(
                                        Icons.add_a_photo,
                                        size: 40,
                                        color: AppColors.textSecondary,
                                      )
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Upload Profile Photo',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      // License Number
                      Text('Driving License Number', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _licenseController,
                        style: AppTextStyles.bodyLarge,
                        decoration: _buildInputDecoration(
                          hint: 'Enter license number',
                          icon: Icons.credit_card,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'License number is required';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // License Expiry Date
                      Text('License Expiry Date', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _selectExpiryDate,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today, color: AppColors.textSecondary),
                              const SizedBox(width: 12),
                              Text(
                                _licenseExpiryDate != null
                                    ? '${_licenseExpiryDate!.day}/${_licenseExpiryDate!.month}/${_licenseExpiryDate!.year}'
                                    : 'Select expiry date',
                                style: AppTextStyles.bodyLarge.copyWith(
                                  color: _licenseExpiryDate != null
                                      ? AppColors.textPrimary
                                      : AppColors.textHint,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Address
                      Text('Address', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _addressController,
                        style: AppTextStyles.bodyLarge,
                        maxLines: 2,
                        decoration: _buildInputDecoration(
                          hint: 'Enter your address',
                          icon: Icons.home_outlined,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Address is required';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // City and State
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('City', style: AppTextStyles.label),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _cityController,
                                  style: AppTextStyles.bodyLarge,
                                  decoration: _buildInputDecoration(
                                    hint: 'City',
                                    icon: Icons.location_city,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('State', style: AppTextStyles.label),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _stateController,
                                  style: AppTextStyles.bodyLarge,
                                  decoration: _buildInputDecoration(
                                    hint: 'State',
                                    icon: Icons.map_outlined,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Pincode
                      Text('Pincode', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _pincodeController,
                        style: AppTextStyles.bodyLarge,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: _buildInputDecoration(
                          hint: 'Enter pincode',
                          icon: Icons.pin_drop_outlined,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Pincode is required';
                          }
                          if (value.length != 6) {
                            return 'Enter valid 6-digit pincode';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Button
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _continue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text('Continue', style: AppTextStyles.button),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint),
      filled: true,
      fillColor: Colors.white,
      prefixIcon: Icon(icon, color: AppColors.textSecondary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      counterText: '',
    );
  }
}