import 'package:go_router/go_router.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/contact_form_screen.dart';

final router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
    GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/contact/new', builder: (_, __) => const ContactFormScreen()),
    GoRoute(
      path: '/contact/edit/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'];

        return ContactFormScreen(contactId: id);
      },
    ),
  ],
);
