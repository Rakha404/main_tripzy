import 'tripzy_core.dart'; // 👈 Cukup 1 baris ini saja!

void main() {
  runApp(const TripzyApp());
}

class TripzyApp extends StatelessWidget {
  const TripzyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tripzy App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF00647B),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00647B)),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/forgot_password': (context) => const ForgotPasswordPage(),
        '/otp_page': (context) => const OtpPage(),
        '/new_password': (context) => const NewPasswordPage(),
        '/dashboard': (context) => const DashboardPage(),
        '/request_trip_page': (context) => const RequestTripPage(),
        '/notifikasi': (context) => const NotifikasiPage(),
        '/jelajah': (context) => const JelajahPage(),
        '/detail_trip': (context) => const DetailTripPage(),
        '/booking_trip': (context) => const BookingTripPage(),
        '/payment': (context) => const PaymentPage(),
        '/payment_success': (context) => const PaymentSuccessPage(),
        '/my_trip': (context) => const MyTripPage(),
        '/ticket_detail': (context) => const TicketDetailPage(),
        '/lens': (context) => const TripzyLensPage(),
        '/chatbot': (context) => const TripzyChatbotPage(),
        '/profil': (context) => const ProfilPage(),
        '/profile': (context) => const ProfilPage(),
        '/edit_profile': (context) => const EditProfilePage(),
        '/change_password': (context) => const ChangePasswordPage(),
        '/customer_service': (context) => const CustomerServicePage(),
        '/bureau_apply': (context) => const BureauApplyPage(),
        '/bureau_dashboard': (context) => const BureauDashboardPage(),
        '/bureau_create_trip': (context) => const BureauCreateTripPage(),
        '/bureau_offers': (context) => const BureauOffersPage(),
        '/bureau_chat': (context) => const BureauChatPage(),
      },
    );
  }
}
