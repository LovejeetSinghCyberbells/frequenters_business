import 'package:business_app/screens/settings/AboutUs.dart';
import 'package:business_app/screens/profile/HelpCentre.dart';
import 'package:business_app/screens/profile/OpeningHoursScreen.dart';
import 'package:business_app/screens/offers/addOffer.dart';
import 'package:business_app/screens/auth/application-submit.dart';
import 'package:business_app/screens/auth/business_details.dart';
import 'package:business_app/screens/profile/business_insight_screen.dart';
import 'package:business_app/screens/profile/business_profile.dart';
import 'package:business_app/screens/settings/change_password_screen.dart';
import 'package:business_app/screens/chat/chat_detail_screen.dart';
import 'package:business_app/screens/checkin/check_in_points_screen.dart';
import 'package:business_app/screens/collaboration/collaboration.dart';
import 'package:business_app/screens/collaboration/collab_detail_screen.dart';
import 'package:business_app/screens/complaints/complaint_screen.dart';
import 'package:business_app/screens/contest/createContest.dart';
import 'package:business_app/screens/contest/createContest2.dart';
import 'package:business_app/screens/profile/create_menu_service_screen.dart';
import 'package:business_app/screens/home/dashboard.dart';
import 'package:business_app/screens/auth/login.dart';
import 'package:business_app/screens/home/login_dashboard.dart';
import 'package:business_app/screens/notifications/notifications_screen.dart';
import 'package:business_app/screens/offers/offer_list_screen.dart';
import 'package:business_app/screens/profile/owner_profile.dart';
import 'package:business_app/screens/profile/owners_details.dart';
import 'package:business_app/screens/settings/privacy_policy_screen.dart';
import 'package:business_app/screens/auth/select_business_type_screen.dart';
import 'package:business_app/screens/settings/settings.dart';
import 'package:business_app/screens/onboarding/splash_screen.dart';
import 'package:business_app/screens/other/business_logo.dart';
import 'package:business_app/screens/profile/staff.dart';
import 'package:business_app/screens/settings/terms_conditions_screen.dart';
import 'package:business_app/services/business_registration_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:business_app/screens/events/eventsList.dart';
import 'package:business_app/screens/events/createEvent.dart';
import 'screens/auth/registration_success_screen.dart';
import 'screens/auth/track_application_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(ChangeNotifierProvider(
    create: (_) => BusinessRegistrationProvider(),
    child: BusinessApp(),
  ));
}

class BusinessApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: MaterialApp(
        title: 'Business App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        home: SplashScreen(),
        routes: {
          '/createContest': (context) => const CreateContestScreen(),
          '/createContest2': (context) => CreateContest2Screen(
                contestData: ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>,
              ),
          '/login-screen': (context) => LoginScreen(),
          '/notifications-screen': (context) => NotificationsScreen(
                businessId: ModalRoute.of(context)!.settings.arguments != null
                    ? (ModalRoute.of(context)!.settings.arguments
                        as Map<String, dynamic>)['businessId']
                    : null,
              ),
          '/select-business-type': (context) => SelectBusinessTypeScreen(),
          '/business-details': (context) => BusinessDetailsScreen(),
          '/change-password': (context) => const ChangePasswordScreen(),
          '/terms-condition': (context) => const TermsConditionsScreen(),
          '/privacy-policy': (context) => const PrivacyPolicyScreen(),
          '/business-insight': (context) => const BusinessInsightsScreen(),
          '/owner-details': (context) => const OwnerDetailsScreen(),
          '/business-logo': (context) => BrandingScreen(),
          '/dashboard': (context) => BusinessHomeScreen(),
          '/dashboard1': (context) => const Dashboard(),
          '/submitted': (context) => const ApplicationSubmittedScreen(),
          '/createOffer': (context) => AddOfferScreen(),
          '/editBusinessProfile': (context) => BusinessInfoScreen(),
          '/manageStaff': (context) => const ManageStaffComponent(),
          '/editOwnerDetails': (context) => const UpdateOwnerDetailsScreen(),
          '/settings': (context) => const SettingsScreen(),
          '/openingHours': (context) => const OpeningHoursScreen(),
          '/events': (context) => const EventsListScreen(),
          '/createEvent': (context) => const CreateEventScreen(),
          '/checkInPoints': (context) => const CheckInPointsScreen(),
          '/setup-collab': (context) => const Collaboration(),
          '/registration-success': (context) =>
              const RegistrationSuccessScreen(),
          '/track-application': (context) => const TrackApplicationScreen(),
          '/about-us': (context) => const AboutUsScreen(),
          '/help-centre': (context) => const HelpCenterScreen(),
          '/chat-details': (context) => const ChatDetailScreen(
                title: '',
                recipientName: '',
                receiverId: 0,
              ),
          '/offer-list': (context) => const OffersListScreen(),
          '/create-menu-service': (context) => const CreateMenuServiceScreen(),
          '/complaint-screen': (context) => const ComplaintsScreen(),
          '/collab-details': (context) => const CollabDetailsScreen(
                collabData: {
                  "creator_business_id": 42,
                  "partner_business_id": 4,
                  "target_business_type": "Cafe",
                  "description":
                      "We are looking for a local coffee shop to collaborate for a co-event.",
                  "start_date": "2026-05-15",
                  "end_date": "2026-05-16",
                  "is_active": 1,
                  "contact_name": "John Doe",
                  "contact_email": "john@cafe.com",
                  "contact_phone": "9999999999",
                  "social_links":
                      "https://instagram.com/ourcafe, https://instagram.com/ourcafe2, https://instagram.com/ourcafe3",
                },
              )
        },
      ),
    );
  }
}
// email  : starbucks@gmail.com    
// password : Test@123