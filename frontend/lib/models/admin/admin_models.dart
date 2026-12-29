/// Kumpulan model data khusus POV Admin (Dashboard, Transaksi, Activity Logs, & Master Data).
library;

import '../common/payment_method_type.dart';
import '../user/user_profile.dart';

class AdminDashboardStats {
  final int totalClients;
  final int totalCounselors;
  final int totalAdmins;
  final int pendingVerifications;
  final int paidTransactionsThisMonth;
  final int pendingTransactionsCount;
  final int revenueThisMonth;
  final int activeSessionsCount;
  final List<UserProfile> pendingCounselors;

  const AdminDashboardStats({
    this.totalClients = 0,
    this.totalCounselors = 0,
    this.totalAdmins = 0,
    this.pendingVerifications = 0,
    this.paidTransactionsThisMonth = 0,
    this.pendingTransactionsCount = 0,
    this.revenueThisMonth = 0,
    this.activeSessionsCount = 0,
    this.pendingCounselors = const [],
  });

  int get totalUsers => totalClients + totalCounselors + totalAdmins;
}

class AdminTransactionDetail {
  final String sessionId;
  final String sessionStatus;
  final int subtotalPrice;
  final String counselorId;
  final String counselorName;
  final String counselorCode;
  final DateTime? scheduleDate;
  final String timeSlot;

  const AdminTransactionDetail({
    required this.sessionId,
    required this.sessionStatus,
    required this.subtotalPrice,
    required this.counselorId,
    required this.counselorName,
    required this.counselorCode,
    this.scheduleDate,
    this.timeSlot = '',
  });
}

class AdminTransaction {
  final String id;
  final String clientId;
  final String clientName;
  final String clientCode;
  final String clientUsername;
  final PaymentMethodType paymentMethod;
  final String rawPaymentMethod;
  final int discountAmount;
  final int totalPayment;
  final String paymentStatus; // pending, paid, failed, cancelled, refunded
  final DateTime? paidAt;
  final DateTime createdAt;
  final List<AdminTransactionDetail> details;
  final List<String> usedVoucherCodes;

  const AdminTransaction({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.clientCode,
    required this.clientUsername,
    required this.paymentMethod,
    required this.rawPaymentMethod,
    required this.discountAmount,
    required this.totalPayment,
    required this.paymentStatus,
    this.paidAt,
    required this.createdAt,
    this.details = const [],
    this.usedVoucherCodes = const [],
  });

  int get subtotal => details.fold<int>(0, (sum, d) => sum + d.subtotalPrice);

  bool involvesCounselor(String counselorId) =>
      details.any((d) => d.counselorId == counselorId);

  bool involvesSession(String sessionId) =>
      details.any((d) => d.sessionId == sessionId);
}

class AdminActivityLog {
  final String id;
  final String userId;
  final String action;
  final String description;
  final DateTime createdAt;

  const AdminActivityLog({
    required this.id,
    required this.userId,
    required this.action,
    required this.description,
    required this.createdAt,
  });

  factory AdminActivityLog.fromJson(Map<String, dynamic> json) {
    return AdminActivityLog(
      id: json['id']?.toString() ?? '',
      userId: json['user_data_id']?.toString() ?? '',
      action: json['action']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
    );
  }
}

class AdminDiaryAspect {
  final String id;
  final String aspectCategory;
  final String question;
  final String description;
  final String iconName;
  final bool isActive;

  const AdminDiaryAspect({
    required this.id,
    required this.aspectCategory,
    required this.question,
    required this.description,
    this.iconName = 'edit_note',
    required this.isActive,
  });

  factory AdminDiaryAspect.fromJson(Map<String, dynamic> json) {
    final rawIcon = json['icon_name']?.toString().trim() ?? '';
    return AdminDiaryAspect(
      id: json['id']?.toString() ?? '',
      aspectCategory: json['aspect_category']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      iconName: rawIcon.isNotEmpty ? rawIcon : 'edit_note',
      isActive: json['is_active'] as bool? ?? true,
    );
  }
}

class AdminMoodDimension {
  final String id;
  final String dimension;
  final String question;
  final String imageUrl;
  final bool isNegative;
  final bool isActive;

  const AdminMoodDimension({
    required this.id,
    required this.dimension,
    required this.question,
    this.imageUrl = '',
    required this.isNegative,
    required this.isActive,
  });

  factory AdminMoodDimension.fromJson(Map<String, dynamic> json) {
    return AdminMoodDimension(
      id: json['id']?.toString() ?? '',
      dimension: json['dimension']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? '',
      isNegative: json['is_negative'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? true,
    );
  }
}

class AdminVoucher {
  final String id;
  final String code;
  final String title;
  final String description;
  final String discountType; // fixed_amount, percentage, free_session
  final int discountValue;
  final int? maxDiscountAmount;
  final bool isActive;
  final int? validityDays;

  const AdminVoucher({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.discountType,
    required this.discountValue,
    this.maxDiscountAmount,
    required this.isActive,
    this.validityDays,
  });

  factory AdminVoucher.fromJson(Map<String, dynamic> json) {
    return AdminVoucher(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      discountType: json['discount_type']?.toString() ?? 'fixed_amount',
      discountValue: (json['discount_value'] as num?)?.toInt() ?? 0,
      maxDiscountAmount: (json['max_discount_amount'] as num?)?.toInt(),
      isActive: json['is_active'] as bool? ?? true,
      validityDays: (json['validity_days'] as num?)?.toInt(),
    );
  }
}
