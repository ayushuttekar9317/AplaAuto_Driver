// lib/screens/profile/documents_screen.dart

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../models/document_model.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  final ImagePicker _picker = ImagePicker();

  // Mock documents data
  final List<DocumentModel> _documents = [
    DocumentModel(
      id: 'DOC001',
      driverId: 'DRIVER001',
      documentType: DocumentType.license,
      documentNumber: 'MH0120230001234',
      documentUrl: 'https://example.com/license.jpg',
      expiryDate: DateTime.now().add(const Duration(days: 365)),
      verificationStatus: 'APPROVED',
      uploadedAt: DateTime.now().subtract(const Duration(days: 30)),
      verifiedAt: DateTime.now().subtract(const Duration(days: 25)),
    ),
    DocumentModel(
      id: 'DOC002',
      driverId: 'DRIVER001',
      documentType: DocumentType.rc,
      documentNumber: 'MH01AB1234',
      documentUrl: 'https://example.com/rc.jpg',
      expiryDate: DateTime.now().add(const Duration(days: 180)),
      verificationStatus: 'APPROVED',
      uploadedAt: DateTime.now().subtract(const Duration(days: 30)),
      verifiedAt: DateTime.now().subtract(const Duration(days: 25)),
    ),
    DocumentModel(
      id: 'DOC003',
      driverId: 'DRIVER001',
      documentType: DocumentType.insurance,
      documentNumber: 'INS123456789',
      documentUrl: 'https://example.com/insurance.jpg',
      expiryDate: DateTime.now().add(const Duration(days: 90)),
      verificationStatus: 'APPROVED',
      uploadedAt: DateTime.now().subtract(const Duration(days: 30)),
      verifiedAt: DateTime.now().subtract(const Duration(days: 25)),
    ),
    DocumentModel(
      id: 'DOC004',
      driverId: 'DRIVER001',
      documentType: DocumentType.aadhar,
      documentNumber: 'XXXX-XXXX-1234',
      documentUrl: 'https://example.com/aadhar.jpg',
      verificationStatus: 'APPROVED',
      uploadedAt: DateTime.now().subtract(const Duration(days: 30)),
      verifiedAt: DateTime.now().subtract(const Duration(days: 25)),
    ),
    DocumentModel(
      id: 'DOC005',
      driverId: 'DRIVER001',
      documentType: DocumentType.pan,
      documentNumber: 'ABCDE1234F',
      documentUrl: 'https://example.com/pan.jpg',
      verificationStatus: 'APPROVED',
      uploadedAt: DateTime.now().subtract(const Duration(days: 30)),
      verifiedAt: DateTime.now().subtract(const Duration(days: 25)),
    ),
  ];

  Future<void> _updateDocument(DocumentModel document) async {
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
                'Update ${DocumentType.getDisplayName(document.documentType)}',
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
                    imageQuality: 85,
                  );
                  if (photo != null) {
                    _showUpdateConfirmation(document);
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
                    imageQuality: 85,
                  );
                  if (photo != null) {
                    _showUpdateConfirmation(document);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showUpdateConfirmation(DocumentModel document) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${DocumentType.getDisplayName(document.documentType)} updated successfully'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _viewDocument(DocumentModel document) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(DocumentType.getDisplayName(document.documentType)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Document Number', document.documentNumber),
            if (document.expiryDate != null) ...[
              const SizedBox(height: 12),
              _buildDetailRow(
                'Expiry Date',
                '${document.expiryDate!.day}/${document.expiryDate!.month}/${document.expiryDate!.year}',
              ),
            ],
            const SizedBox(height: 12),
            _buildDetailRow('Status', document.verificationStatus),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Documents', style: AppTextStyles.h3.copyWith(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.primary, AppColors.primaryDark],
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.verified_user,
                      size: 60,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'All Documents Verified',
                    style: AppTextStyles.h2.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your account is fully verified',
                    style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Documents List
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Uploaded Documents', style: AppTextStyles.h3.copyWith(fontSize: 18)),
                  const SizedBox(height: 16),

                  // Document Cards
                  ..._documents.map((doc) => _buildDocumentCard(doc)),

                  const SizedBox(height: 24),

                  // Info Box
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.info.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.info.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: AppColors.info),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Keep your documents up to date to avoid account suspension',
                            style: AppTextStyles.bodySmall.copyWith(color: AppColors.info),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentCard(DocumentModel document) {
    Color statusColor;
    IconData statusIcon;
    String statusText;

    switch (document.verificationStatus) {
      case 'APPROVED':
        statusColor = AppColors.success;
        statusIcon = Icons.check_circle;
        statusText = 'Verified';
        break;
      case 'PENDING':
        statusColor = AppColors.warning;
        statusIcon = Icons.access_time;
        statusText = 'Pending';
        break;
      case 'REJECTED':
        statusColor = AppColors.error;
        statusIcon = Icons.cancel;
        statusText = 'Rejected';
        break;
      default:
        statusColor = AppColors.textSecondary;
        statusIcon = Icons.help_outline;
        statusText = 'Unknown';
    }

    final isExpiringSoon = document.isExpiringSoon;
    final isExpired = document.isExpired;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isExpired
              ? AppColors.error
              : isExpiringSoon
                  ? AppColors.warning
                  : AppColors.border,
          width: isExpired || isExpiringSoon ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getDocumentIcon(document.documentType),
                color: statusColor,
              ),
            ),
            title: Text(
              DocumentType.getDisplayName(document.documentType),
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  document.documentNumber,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (document.expiryDate != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Expires: ${document.expiryDate!.day}/${document.expiryDate!.month}/${document.expiryDate!.year}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: isExpired
                          ? AppColors.error
                          : isExpiringSoon
                              ? AppColors.warning
                              : AppColors.textSecondary,
                      fontWeight: isExpired || isExpiringSoon ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ],
            ),
            trailing: PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (value) {
                if (value == 'view') {
                  _viewDocument(document);
                } else if (value == 'update') {
                  _updateDocument(document);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'view',
                  child: Row(
                    children: [
                      Icon(Icons.visibility, size: 20),
                      SizedBox(width: 12),
                      Text('View Details'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'update',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 20),
                      SizedBox(width: 12),
                      Text('Update'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Status Badge
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(statusIcon, color: statusColor, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      statusText,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                if (isExpired)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'EXPIRED',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else if (isExpiringSoon)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.warning,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'EXPIRING SOON',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getDocumentIcon(String documentType) {
    switch (documentType) {
      case DocumentType.license:
        return Icons.credit_card;
      case DocumentType.rc:
        return Icons.article;
      case DocumentType.insurance:
        return Icons.security;
      case DocumentType.aadhar:
        return Icons.badge;
      case DocumentType.pan:
        return Icons.card_membership;
      default:
        return Icons.description;
    }
  }
}