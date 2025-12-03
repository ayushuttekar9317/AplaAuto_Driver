// lib/models/document_model.dart

class DocumentModel {
  final String id;
  final String driverId;
  final String documentType; // LICENSE, RC, INSURANCE, AADHAR, PAN, PHOTO
  final String documentNumber;
  final String documentUrl; // Firebase Storage URL
  final DateTime? expiryDate;
  final String verificationStatus; // PENDING, APPROVED, REJECTED
  final String? rejectionReason;
  final DateTime uploadedAt;
  final DateTime? verifiedAt;
  final String? verifiedBy; // Admin ID who verified

  DocumentModel({
    required this.id,
    required this.driverId,
    required this.documentType,
    required this.documentNumber,
    required this.documentUrl,
    this.expiryDate,
    this.verificationStatus = 'PENDING',
    this.rejectionReason,
    required this.uploadedAt,
    this.verifiedAt,
    this.verifiedBy,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'driverId': driverId,
      'documentType': documentType,
      'documentNumber': documentNumber,
      'documentUrl': documentUrl,
      'expiryDate': expiryDate?.toIso8601String(),
      'verificationStatus': verificationStatus,
      'rejectionReason': rejectionReason,
      'uploadedAt': uploadedAt.toIso8601String(),
      'verifiedAt': verifiedAt?.toIso8601String(),
      'verifiedBy': verifiedBy,
    };
  }

  // Create from Firestore Map
  factory DocumentModel.fromMap(Map<String, dynamic> map) {
    return DocumentModel(
      id: map['id'] ?? '',
      driverId: map['driverId'] ?? '',
      documentType: map['documentType'] ?? '',
      documentNumber: map['documentNumber'] ?? '',
      documentUrl: map['documentUrl'] ?? '',
      expiryDate: map['expiryDate'] != null 
          ? DateTime.parse(map['expiryDate']) 
          : null,
      verificationStatus: map['verificationStatus'] ?? 'PENDING',
      rejectionReason: map['rejectionReason'],
      uploadedAt: map['uploadedAt'] != null 
          ? DateTime.parse(map['uploadedAt']) 
          : DateTime.now(),
      verifiedAt: map['verifiedAt'] != null 
          ? DateTime.parse(map['verifiedAt']) 
          : null,
      verifiedBy: map['verifiedBy'],
    );
  }

  // CopyWith method
  DocumentModel copyWith({
    String? id,
    String? driverId,
    String? documentType,
    String? documentNumber,
    String? documentUrl,
    DateTime? expiryDate,
    String? verificationStatus,
    String? rejectionReason,
    DateTime? uploadedAt,
    DateTime? verifiedAt,
    String? verifiedBy,
  }) {
    return DocumentModel(
      id: id ?? this.id,
      driverId: driverId ?? this.driverId,
      documentType: documentType ?? this.documentType,
      documentNumber: documentNumber ?? this.documentNumber,
      documentUrl: documentUrl ?? this.documentUrl,
      expiryDate: expiryDate ?? this.expiryDate,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      verifiedBy: verifiedBy ?? this.verifiedBy,
    );
  }

  // Helper method to check if document is approved
  bool get isApproved => verificationStatus == 'APPROVED';

  // Helper method to check if document is pending
  bool get isPending => verificationStatus == 'PENDING';

  // Helper method to check if document is rejected
  bool get isRejected => verificationStatus == 'REJECTED';

  // Helper method to check if document is expired
  bool get isExpired {
    if (expiryDate == null) return false;
    return expiryDate!.isBefore(DateTime.now());
  }

  // Helper method to check if document is expiring soon (within 30 days)
  bool get isExpiringSoon {
    if (expiryDate == null) return false;
    final daysUntilExpiry = expiryDate!.difference(DateTime.now()).inDays;
    return daysUntilExpiry > 0 && daysUntilExpiry <= 30;
  }

  // Get days until expiry
  int? get daysUntilExpiry {
    if (expiryDate == null) return null;
    return expiryDate!.difference(DateTime.now()).inDays;
  }
}

// Document Type Constants Helper Class
class DocumentType {
  static const String license = 'LICENSE';
  static const String rc = 'RC';
  static const String insurance = 'INSURANCE';
  static const String aadhar = 'AADHAR';
  static const String pan = 'PAN';
  static const String photo = 'PHOTO';
  static const String vehiclePhoto = 'VEHICLE_PHOTO';

  // Get display name for document type
  static String getDisplayName(String type) {
    switch (type) {
      case license:
        return 'Driving License';
      case rc:
        return 'Vehicle RC';
      case insurance:
        return 'Insurance Certificate';
      case aadhar:
        return 'Aadhar Card';
      case pan:
        return 'PAN Card';
      case photo:
        return 'Profile Photo';
      case vehiclePhoto:
        return 'Vehicle Photo';
      default:
        return type;
    }
  }

  // Check if document requires expiry date
  static bool requiresExpiryDate(String type) {
    return type == license || type == rc || type == insurance;
  }
}