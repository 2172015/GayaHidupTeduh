import '../models/common/app_settings.dart';
import '../models/counseling/counselor_detail.dart';
import '../models/counseling/counselor_review.dart';
import '../models/user/role_model.dart';
import '../models/user/user_gender.dart';
import '../models/user/user_profile.dart';

abstract class ProfileService {
  Future<UserProfile> getProfile(String userId);
  Future<UserProfile> updateProfile(UserProfile updated);
  Future<void> changePassword({
    required String userId,
    required String oldPassword,
    required String newPassword,
  });
  Future<AppSettings> getSettings(String userId);
  Future<AppSettings> updateSettings({
    required String userId,
    required AppSettings settings,
  });
}

class MockProfileService implements ProfileService {
  static final Map<String, UserProfile> _users = {
    '278392': const UserProfile(
      id: '278392',
      username: 'daveandrew',
      email: 'dave.andrew@teduh.id',
      fullName: 'Dave Andrew',
      phoneNumber: '+62 812-3456-7890',
      gender: UserGender.preferNotToSay,
      avatarAsset: 'assets/images/profilepicture/male_1.jpg',
      role: RoleModel.client,
    ),
    'c1': UserProfile(
      id: 'c1',
      username: 'markskinson',
      email: 'mark.skinson@teduh.id',
      fullName: 'Mark Skinson',
      phoneNumber: '+62 811-2233-4455',
      gender: UserGender.male,
      avatarAsset: 'assets/images/profilepicture/pp1.png',
      role: RoleModel.counselor,
      counselorDetail: CounselorDetail(
        userId: 'c1',
        professionTitle: 'Counselor',
        specialty: 'Spesialis Stress & Kecemasan',
        bio: 'Helping you navigate stress, anxiety, and life transitions through mindful and cognitive behavioral therapy.',
        feePerSession: 152500,
        isVerified: true,
        rating: 4.9,
        reviewCount: 120,
        bookedSlots: const ['15:00 - 17:00'],
        reviews: [
          CounselorReview(
            id: 'r1',
            reviewerName: 'Dave Andrew',
            rating: 5,
            comment: 'Sangat membantu dan menenangkan saat konsultasi. Best Counselor',
            createdAt: DateTime(2026, 11, 10),
          ),
          CounselorReview(
            id: 'r2',
            reviewerName: 'Yanes Manukilej',
            rating: 4,
            comment:
                'Counselor yang baik, sedikit terlambat saat pertemuan pertama',
            createdAt: DateTime(2026, 11, 12),
          ),
        ],
      ),
    ),
    'c2': UserProfile(
      id: 'c2',
      username: 'claraelson',
      email: 'clara.elson@teduh.id',
      fullName: 'Clara Elson, Psikolog',
      phoneNumber: '+62 813-9876-5432',
      gender: UserGender.female,
      avatarAsset: 'assets/images/profilepicture/pp2.png',
      role: RoleModel.counselor,
      counselorDetail: CounselorDetail(
        userId: 'c2',
        professionTitle: 'Psikolog',
        specialty: 'Mindfulness Specialist',
        bio: 'Pendekatan empatik berbasis mindfulness dan regulasi emosi untuk membantumu menemukan kembali keseimbangan diri.',
        feePerSession: 250500,
        isVerified: true,
        rating: 4.7,
        reviewCount: 94,
        bookedSlots: const ['10:00 - 12:00', '15:00 - 17:00'],
        reviews: [
          CounselorReview(
            id: 'r3',
            reviewerName: 'Dave Andrew',
            rating: 5,
            comment: 'Pendengar yang sangat sabar dan memberikan latihan pernapasan yang mudah diterapkan.',
            createdAt: DateTime(2026, 11, 8),
          ),
        ],
      ),
    ),
    'c3': UserProfile(
      id: 'c3',
      username: 'reynaldi',
      email: 'reynaldi@teduh.id',
      fullName: 'Reynaldi',
      phoneNumber: '+62 815-6677-8899',
      gender: UserGender.male,
      avatarAsset: 'assets/images/profilepicture/pp3.png',
      role: RoleModel.counselor,
      counselorDetail: CounselorDetail(
        userId: 'c3',
        professionTitle: 'Therapist',
        specialty: 'Spesialis Keluarga',
        bio: 'Mendampingi pemulihan komunikasi keluarga, relasi interpersonal, dan pengelolaan burnout akademik maupun pekerjaan.',
        feePerSession: 120000,
        isVerified: false,
        rating: 4.9,
        reviewCount: 86,
        bookedSlots: const ['13:00 - 15:00', '15:00 - 17:00'],
        reviews: [
          CounselorReview(
            id: 'r4',
            reviewerName: 'Yanes Manukilej',
            rating: 5,
            comment: 'Sesi terasa hangat, terarah, dan sangat solutif.',
            createdAt: DateTime(2026, 11, 5),
          ),
        ],
      ),
    ),
  };

  static final Map<String, String> _passwordsByUser = {
    '278392': 'password123',
    'c1': 'password123',
    'c2': 'password123',
    'c3': 'password123',
  };

  static final Map<String, AppSettings> _settingsByUser = {};

  /// Helper sinkron untuk diakses bersama oleh [MockCounselingService] & POV Admin.
  static List<UserProfile> getCounselorsSync() {
    return _users.values
        .where((u) => u.isCounselor && u.counselorDetail != null)
        .toList();
  }

  static UserProfile? getUserByIdSync(String userId) => _users[userId];

  static UserProfile saveUserSync(UserProfile updated) {
    _users[updated.id] = updated;
    return updated;
  }

  @override
  Future<UserProfile> getProfile(String userId) async {
    await Future.delayed(const Duration(milliseconds: 180));
    return _users[userId] ?? _users['278392']!;
  }

  @override
  Future<UserProfile> updateProfile(UserProfile updated) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _users[updated.id] = updated;
    return updated;
  }

  @override
  Future<void> changePassword({
    required String userId,
    required String oldPassword,
    required String newPassword,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final current = _passwordsByUser[userId] ?? 'password123';
    if (oldPassword != current) {
      throw Exception('Kata sandi lama tidak sesuai.');
    }
    if (oldPassword == newPassword) {
      throw Exception('Kata sandi baru tidak boleh sama dengan yang lama.');
    }
    _passwordsByUser[userId] = newPassword;
  }

  @override
  Future<AppSettings> getSettings(String userId) async {
    await Future.delayed(const Duration(milliseconds: 150));
    return _settingsByUser[userId] ?? const AppSettings();
  }

  @override
  Future<AppSettings> updateSettings({
    required String userId,
    required AppSettings settings,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _settingsByUser[userId] = settings;
    return settings;
  }
}
