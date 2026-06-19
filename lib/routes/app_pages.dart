import 'package:get/get.dart';
import '../views/splash_view.dart';
import '../views/auth/login_view.dart';
import '../views/auth/signup_view.dart';
import '../views/home/home_view.dart';
import '../views/questionnaire/questionnaire_view.dart';
import '../views/questionnaire/history_view.dart';
import '../controllers/questionnaire_controller.dart';
import '../controllers/sync_controller.dart';

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const signup = '/signup';
  static const home = '/home';
  static const questionnaire = '/questionnaire';
  static const history = '/history';
}

class AppPages {
  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => LoginView(),
    ),
    GetPage(
      name: AppRoutes.signup,
      page: () => SignupView(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => HomeView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<SyncController>(() => SyncController());
      }),
    ),
    GetPage(
      name: AppRoutes.questionnaire,
      page: () => QuestionnaireView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<QuestionnaireController>(() => QuestionnaireController());
      }),
    ),
    GetPage(
      name: AppRoutes.history,
      page: () => HistoryView(),
    ),
  ];
}
