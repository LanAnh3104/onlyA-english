// ignore_for_file: prefer_const_constructors

import 'package:get/get.dart';
import 'package:onlya_english/app/modules/Search/views/search_view.dart';
import 'package:onlya_english/app/modules/account/bindings/account_binding.dart';
import 'package:onlya_english/app/modules/account/views/change-pass-view.dart';
import 'package:onlya_english/app/modules/classrooms/bindings/classroom_binding.dart';
import 'package:onlya_english/app/modules/classrooms/view/classroom_view.dart';
import 'package:onlya_english/app/modules/edit_infomation/bindings/editInfomation_binding.dart';
import 'package:onlya_english/app/modules/edit_infomation/views/edit_infomation_view.dart';
import 'package:onlya_english/app/modules/essay/bindings/essay_binding.dart';
import 'package:onlya_english/app/modules/essay/views/essay_view.dart';
import 'package:onlya_english/app/modules/flashcard/views/flashcard_view.dart';
import 'package:onlya_english/app/modules/flashcard/views/flashcard_preview_view.dart';
import 'package:onlya_english/app/modules/flashcard/views/flashcard_quiz_view.dart';
import 'package:onlya_english/app/modules/flashcard/views/flashcard_summary_view.dart';
import 'package:onlya_english/app/modules/game/bindings/fish_game_binding.dart';
import 'package:onlya_english/app/modules/game/views/fish_game_view.dart';
import 'package:onlya_english/app/modules/listening/bindings/listening_binding.dart';
import 'package:onlya_english/app/modules/listening/views/listening_view.dart';
import 'package:onlya_english/app/modules/listening/views/listening_preview_view.dart';
import 'package:onlya_english/app/modules/listening/views/listening_practice_view.dart';
import 'package:onlya_english/app/modules/listening/views/listening_quiz_view.dart';
import 'package:onlya_english/app/modules/listening/views/listening_summary_view.dart';
import 'package:onlya_english/app/modules/reading/bindings/reading_binding.dart';
import 'package:onlya_english/app/modules/reading/views/reading_view.dart';
import 'package:onlya_english/app/modules/reading/views/reading_preview_view.dart';
import 'package:onlya_english/app/modules/reading/views/reading_content_view.dart';
import 'package:onlya_english/app/modules/reading/views/reading_vocab_view.dart';
import 'package:onlya_english/app/modules/reading/views/reading_quiz_view.dart';
import 'package:onlya_english/app/modules/reading/views/reading_summary_view.dart';
import 'package:onlya_english/app/modules/gamification/bindings/gamification_binding.dart';
import 'package:onlya_english/app/modules/gamification/views/leaderboard_view.dart';
import 'package:onlya_english/app/modules/gamification/views/achievements_view.dart';
import 'package:onlya_english/app/modules/admin/bindings/admin_binding.dart';
import 'package:onlya_english/app/modules/admin/views/admin_dashboard_view.dart';
import 'package:onlya_english/app/modules/admin/views/user_manage_view.dart';
import 'package:onlya_english/app/modules/admin/views/lesson_category_view.dart';
import 'package:onlya_english/app/modules/admin/views/flashcard_manage_view.dart';
import 'package:onlya_english/app/modules/admin/views/listening_manage_view.dart';
import 'package:onlya_english/app/modules/admin/views/reading_manage_view.dart';
import 'package:onlya_english/app/modules/admin/views/speaking_manage_view.dart';
import 'package:onlya_english/app/modules/admin/views/essay_manage_view.dart';
import 'package:onlya_english/app/modules/admin/views/community_manage_view.dart';
import 'package:onlya_english/app/modules/admin/views/notification_manage_view.dart';
import 'package:onlya_english/app/modules/admin/views/ai_settings_view.dart';
import 'package:onlya_english/app/modules/admin/views/vip_manage_view.dart';
import '../modules/course/bindings/course_bindings.dart';
import '../modules/course/views/first.dart';
import '../modules/course/views/lessondetail.dart';
import '../modules/course/views/speaking_practice.dart';
import '../modules/flashcard/bindings/flashcard_binding.dart';
import 'package:onlya_english/app/middleware/auth/views/otp_auth_View.dart';
import 'package:onlya_english/app/modules/home/bindings/home_bindings.dart';
import '../modules/Search/bindings/search_binding.dart';
import '../modules/account/views/account_view.dart';
import '../middleware/auth/bindings/auth_binding.dart';
import '../middleware/auth/views/auth_checker_view.dart';
import '../modules/home/views/home_view.dart';
import '../modules/login/views/reset_password_view.dart';
import '../modules/login/views/login_view.dart';
import '../modules/register/views/register_view.dart';
import 'package:onlya_english/app/modules/progress/bindings/progress_binding.dart';
import 'package:onlya_english/app/modules/progress/views/progress_view.dart';
import 'package:onlya_english/app/modules/notifications/bindings/notification_binding.dart';
import 'package:onlya_english/app/modules/notifications/views/notification_view.dart';
import 'package:onlya_english/app/modules/community/bindings/community_binding.dart';
import 'package:onlya_english/app/modules/community/views/community_view.dart';
import 'package:onlya_english/app/modules/ai_chatbot/bindings/ai_chat_binding.dart';
import 'package:onlya_english/app/modules/ai_chatbot/views/ai_chat_view.dart';
import 'package:onlya_english/app/modules/payment/bindings/payment_binding.dart';
import 'package:onlya_english/app/modules/payment/views/checkout_view.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.AUTH_CHECKER,
      page: () => AuthCheckerView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.HOME,
      page: () => HomeView(),
      binding: HomeBindings(),
    ),
    GetPage(
      name: AppRoutes.LOGIN,
      page: () => LoginView(),
    ),
    GetPage(
      name: AppRoutes.REGISTER,
      page: () => RegisterView(),
    ),
    GetPage(
      name: AppRoutes.ACCOUNT,
      page: () => AccountView(),
      binding: AccountBinding(),
    ),
    GetPage(
      name: AppRoutes.OTP_VERIFY,
      page: () => OTPVerificationView(),
    ),
    GetPage(
      name: AppRoutes.FORGOT_PASSWORD,
      page: () => ForgotPasswordView(),
    ),
    GetPage(
      name: AppRoutes.SEARCH,
      page: () => SearchView(),
      binding: SearchBinding(),
    ),
    GetPage(
      name: AppRoutes.EDIT_INFOMATION,
      page: () => EditInfomationView(),
      binding: EditinfomationBinding(),
    ),
    GetPage(
      name: AppRoutes.FLASHCARD,
      page: () => FlashcardView(),
      binding: FlashcardBinding(),
    ),
    GetPage(
      name: AppRoutes.FLASHCARD_PREVIEW,
      page: () => FlashcardPreviewView(),
      binding: FlashcardBinding(),
    ),
    GetPage(
      name: AppRoutes.FLASHCARD_QUIZ,
      page: () => FlashcardQuizView(),
      binding: FlashcardBinding(),
    ),
    GetPage(
      name: AppRoutes.FLASHCARD_SUMMARY,
      page: () => FlashcardSummaryView(),
      binding: FlashcardBinding(),
    ),
    GetPage(
      name: AppRoutes.LISTENING,
      page: () => ListeningPage(),
      binding: ListeningBinding(),
    ),
    GetPage(
      name: AppRoutes.LISTENING_PREVIEW,
      page: () => const ListeningPreviewView(),
      binding: ListeningBinding(),
    ),
    GetPage(
      name: AppRoutes.LISTENING_PRACTICE,
      page: () => const ListeningPracticeView(),
      binding: ListeningBinding(),
    ),
    GetPage(
      name: AppRoutes.LISTENING_QUIZ,
      page: () => const ListeningQuizView(),
      binding: ListeningBinding(),
    ),
    GetPage(
      name: AppRoutes.LISTENING_SUMMARY,
      page: () => const ListeningSummaryView(),
      binding: ListeningBinding(),
    ),
    GetPage(
      name: AppRoutes.CHANGE_PASS,
      page: () => ChangePassView(),
    ),
    GetPage(
      name: AppRoutes.CLASSROOM,
      page: () => ClassroomView(),
      binding: ClassroomBinding(),
    ),
    GetPage(
      name: AppRoutes.ESSAY,
      page: () => EssayView(),
      binding: EssayBinding(),
    ),
    GetPage(
      name: AppRoutes.GAME,
      page: () => FishGameView(),
      binding: FishGameBinding (),
    ),
    GetPage(
      name: AppRoutes.READING,
      page: () => ReadingView(),
      binding: ReadingBinding(),
    ),
    GetPage(
      name: AppRoutes.READING_PREVIEW,
      page: () => const ReadingPreviewView(),
      binding: ReadingBinding(),
    ),
    GetPage(
      name: AppRoutes.READING_CONTENT,
      page: () => const ReadingContentView(),
      binding: ReadingBinding(),
    ),
    GetPage(
      name: AppRoutes.READING_VOCAB,
      page: () => const ReadingVocabView(),
      binding: ReadingBinding(),
    ),
    GetPage(
      name: AppRoutes.READING_QUIZ,
      page: () => const ReadingQuizView(),
      binding: ReadingBinding(),
    ),
    GetPage(
      name: AppRoutes.READING_SUMMARY,
      page: () => const ReadingSummaryView(),
      binding: ReadingBinding(),
    ),
    GetPage(
      name: AppRoutes.LEADERBOARD,
      page: () => const LeaderboardView(),
      binding: GamificationBinding(),
    ),
    GetPage(
      name: AppRoutes.ACHIEVEMENTS,
      page: () => const AchievementsView(),
      binding: GamificationBinding(),
    ),
    GetPage(
      name: AppRoutes.ADMIN_DASHBOARD,
      page: () => const AdminDashboardView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.ADMIN_USER_MANAGE,
      page: () => const AdminUserManageView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.ADMIN_LESSON_CATEGORY,
      page: () => const AdminLessonCategoryView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.ADMIN_FLASHCARD_MANAGE,
      page: () => const AdminFlashcardListView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.ADMIN_LISTENING_MANAGE,
      page: () => const AdminListeningListView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.ADMIN_READING_MANAGE,
      page: () => const AdminReadingListView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.ADMIN_SPEAKING_MANAGE,
      page: () => const AdminSpeakingManageView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.ADMIN_ESSAY_MANAGE,
      page: () => const AdminEssayManageView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.ADMIN_COMMUNITY_MANAGE,
      page: () => const AdminCommunityManageView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.ADMIN_NOTIFICATION_MANAGE,
      page: () => const AdminNotificationManageView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.ADMIN_AI_SETTINGS,
      page: () => const AdminAISettingsView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.ADMIN_VIP_MANAGE,
      page: () => const AdminVipManageView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.COURSES,
      page: () => CourseView(),
      binding: CourseBinding(),
    ),
    GetPage(
      name: AppRoutes.LESSON_DETAIL,
      page: () => LessonDetailView(),
    ),
    GetPage(
      name: AppRoutes.SPEAKING_PRACTICE,
      page: () => SpeakingPracticeView(),
      binding: CourseBinding(),
    ),
    GetPage(
      name: AppRoutes.PROGRESS,
      page: () => const ProgressView(),
      binding: ProgressBinding(),
    ),
    GetPage(
      name: AppRoutes.NOTIFICATIONS,
      page: () => const NotificationView(),
      binding: NotificationBinding(),
    ),
    GetPage(
      name: AppRoutes.COMMUNITY,
      page: () => const CommunityView(),
      binding: CommunityBinding(),
    ),
    GetPage(
      name: AppRoutes.AI_CHATBOT,
      page: () => const AIChatView(),
      binding: AIChatBinding(),
    ),
    GetPage(
      name: AppRoutes.CHECKOUT,
      page: () => const CheckoutView(),
      binding: PaymentBinding(),
    ),
  ];
}
