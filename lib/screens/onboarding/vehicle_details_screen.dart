// lib/screens/onboarding/vehicle_details_screen.dart

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';

class VehicleDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> driverData;

  const VehicleDetailsScreen({
    super.key,
    required this.driverData,
  });

  @override
  State<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _vehicleNumberController = TextEditingController();
  final TextEditingController _vehicleBrandController = TextEditingController();
  final TextEditingController _vehicleModelController = TextEditingController();
  final TextEditingController _rcNumberController = TextEditingController();
  final TextEditingController _insuranceNumberController = TextEditingController();

  String _selectedVehicleType = AppConstants.vehicleAuto;
  String _selectedVehicleColor = 'Black';
  File? _vehicleImage;
  DateTime? _rcExpiryDate;
  DateTime? _insuranceExpiryDate;
  final bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();

  final List<String> _vehicleTypes = [
    AppConstants.vehicleAuto,
    AppConstants.vehicleBike,
    AppConstants.vehicleCar,
  ];

  final List<String> _vehicleColors = [
    'Black',
    'White',
    'Yellow',
    'Red',
    'Blue',
    'Green',
    'Silver',
    'Other',
  ];

  @override
  void dispose() {
    _vehicleNumberController.dispose();
    _vehicleBrandController.dispose();
    _vehicleModelController.dispose();
    _rcNumberController.dispose();
    _insuranceNumberController.dispose();
    super.dispose();
  }

  Future<void> _pickVehicleImage() async {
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
              Text('Choose Vehicle Photo', style: AppTextStyles.h3),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: AppColors.primary),
                title: Text('Take Photo', style: AppTextStyles.bodyMedium),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? photo = await _picker.pickImage(
                    source: ImageSource.camera,
                    maxWidth: 1200,
                    maxHeight: 1200,
                    imageQuality: 85,
                  );
                  if (photo != null) {
                    setState(() => _vehicleImage = File(photo.path));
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
                    maxWidth: 1200,
                    maxHeight: 1200,
                    imageQuality: 85,
                  );
                  if (photo != null) {
                    setState(() => _vehicleImage = File(photo.path));
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _selectDate(bool isRcDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isRcDate) {
          _rcExpiryDate = picked;
        } else {
          _insuranceExpiryDate = picked;
        }
      });
    }
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;

    if (_vehicleImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload vehicle photo'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_rcExpiryDate == null || _insuranceExpiryDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select all expiry dates'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Navigate to document upload
    Navigator.pushNamed(
      context,
      '/document-upload',
      arguments: {
        ...widget.driverData,
        'vehicleType': _selectedVehicleType,
        'vehicleNumber': _vehicleNumberController.text,
        'vehicleBrand': _vehicleBrandController.text,
        'vehicleModel': _vehicleModelController.text,
        'vehicleColor': _selectedVehicleColor,
        'rcNumber': _rcNumberController.text,
        'rcExpiry': _rcExpiryDate,
        'insuranceNumber': _insuranceNumberController.text,
        'insuranceExpiry': _insuranceExpiryDate,
        'vehicleImage': _vehicleImage?.path,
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
          'Step 2 of 3',
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress Bar
            const LinearProgressIndicator(
              value: 0.66,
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
                      Text('Vehicle Details', style: AppTextStyles.h1.copyWith(fontSize: 28)),
                      const SizedBox(height: 10),
                      Text(
                        'Add your vehicle information',
                        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                      ),

                      const SizedBox(height: 30),

                      // Vehicle Photo
                      Center(
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: _pickVehicleImage,
                              child: Container(
                                width: double.infinity,
                                height: 180,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.border, width: 2),
                                  image: _vehicleImage != null
                                      ? DecorationImage(
                                          image: FileImage(_vehicleImage!),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: _vehicleImage == null
                                    ? Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(Icons.directions_car, size: 60, color: AppColors.textHint),
                                          const SizedBox(height: 10),
                                          Text('Upload Vehicle Photo', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                                        ],
                                      )
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Vehicle Type Selection
                      Text('Vehicle Type', style: AppTextStyles.label),
                      const SizedBox(height: 12),
                      Row(
                        children: _vehicleTypes.map((type) {
                          final isSelected = _selectedVehicleType == type;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedVehicleType = type),
                              child: Container(
                                margin: const EdgeInsets.only(right: 12),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.primary : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected ? AppColors.primary : AppColors.border,
                                    width: 2,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      type == AppConstants.vehicleAuto
                                          ? Icons.electric_rickshaw
                                          : type == AppConstants.vehicleBike
                                              ? Icons.two_wheeler
                                              : Icons.directions_car,
                                      color: isSelected ? Colors.white : AppColors.textSecondary,
                                      size: 32,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      type,
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: isSelected ? Colors.white : AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 24),

                      // Vehicle Number
                      Text('Vehicle Registration Number', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _vehicleNumberController,
                        style: AppTextStyles.bodyLarge,
                        textCapitalization: TextCapitalization.characters,
                        decoration: _buildInputDecoration(hint: 'MH01AB1234', icon: Icons.confirmation_number),
                        validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                      ),

                      const SizedBox(height: 20),

                      // Brand and Model
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Brand', style: AppTextStyles.label),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _vehicleBrandController,
                                  decoration: _buildInputDecoration(hint: 'e.g., Bajaj', icon: Icons.business),
                                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Model', style: AppTextStyles.label),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _vehicleModelController,
                                  decoration: _buildInputDecoration(hint: 'e.g., RE', icon: Icons.category),
                                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Vehicle Color Dropdown
                      Text('Vehicle Color', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedVehicleColor,
                        decoration: _buildInputDecoration(hint: 'Select color', icon: Icons.palette),
                        items: _vehicleColors.map((color) {
                          return DropdownMenuItem(value: color, child: Text(color));
                        }).toList(),
                        onChanged: (value) => setState(() => _selectedVehicleColor = value!),
                      ),

                      const SizedBox(height: 24),

                      // RC Details
                      Text('RC Number', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _rcNumberController,
                        decoration: _buildInputDecoration(hint: 'Enter RC number', icon: Icons.article),
                        validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                      ),

                      const SizedBox(height: 20),

                      Text('RC Expiry Date', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      _buildDatePicker(_rcExpiryDate, true),

                      const SizedBox(height: 24),

                      // Insurance Details
                      Text('Insurance Number', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _insuranceNumberController,
                        decoration: _buildInputDecoration(hint: 'Enter insurance number', icon: Icons.security),
                        validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                      ),

                      const SizedBox(height: 20),

                      Text('Insurance Expiry Date', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      _buildDatePicker(_insuranceExpiryDate, false),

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
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  Widget _buildDatePicker(DateTime? date, bool isRcDate) {
    return InkWell(
      onTap: () => _selectDate(isRcDate),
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
              date != null ? '${date.day}/${date.month}/${date.year}' : 'Select expiry date',
              style: AppTextStyles.bodyLarge.copyWith(
                color: date != null ? AppColors.textPrimary : AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration({required String hint, required IconData icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint),
      filled: true,
      fillColor: Colors.white,
      prefixIcon: Icon(icon, color: AppColors.textSecondary),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.error)),
    );
  }
}