// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:inroduction_to_mobileapp_project/main.dart';
import 'package:inroduction_to_mobileapp_project/create_project_pitch.dart';
import 'package:inroduction_to_mobileapp_project/farmer_project_detail.dart';
import 'package:inroduction_to_mobileapp_project/post_farm_progress_update.dart';
import 'package:inroduction_to_mobileapp_project/farmer_dashboard.dart';
import 'package:inroduction_to_mobileapp_project/project_discovery_feed.dart';
import 'package:inroduction_to_mobileapp_project/project_detail_kyc_pending.dart';
import 'package:inroduction_to_mobileapp_project/investment_selection.dart';
import 'package:inroduction_to_mobileapp_project/payment_checkout.dart';
import 'package:inroduction_to_mobileapp_project/investor_portfolio_dashboard.dart';
import 'package:inroduction_to_mobileapp_project/profile_payout_settings.dart';
import 'package:inroduction_to_mobileapp_project/wallet_transaction_screen.dart';
import 'package:inroduction_to_mobileapp_project/wallet_deposit_screen.dart';
import 'package:inroduction_to_mobileapp_project/wallet_withdrawal_screen.dart';
import 'package:inroduction_to_mobileapp_project/admin/admin_kyc_review_queue.dart';
import 'package:inroduction_to_mobileapp_project/admin/admin_project_approval_queue.dart';
import 'package:inroduction_to_mobileapp_project/admin/admin_harvest_settlement_calculator.dart';
import 'package:inroduction_to_mobileapp_project/admin/admin_payout_distribution_receipts.dart';
import 'package:inroduction_to_mobileapp_project/admin/admin_console_sidebar.dart';
import 'package:inroduction_to_mobileapp_project/welcome.dart';
import 'package:inroduction_to_mobileapp_project/registration.dart';
import 'package:inroduction_to_mobileapp_project/otp_verification.dart';
import 'package:inroduction_to_mobileapp_project/farmer_kyc.dart';
import 'package:inroduction_to_mobileapp_project/kyc_verification_status.dart';
import 'package:inroduction_to_mobileapp_project/notification_permission.dart';

void main() {
  testWidgets('Onboarding opens investor registration and returns', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());

    expect(find.text('Continue as Investor'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('welcome-continue')));
    await tester.tap(find.byKey(const ValueKey('welcome-continue')));
    await tester.pumpAndSettle();

    expect(find.byType(RegistrationScreen), findsOneWidget);
    expect(find.text('Investor Account'), findsOneWidget);
    expect(find.textContaining('investing in verified farms.'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('registration-create-account')),
    );
    await tester.tap(find.byKey(const ValueKey('registration-create-account')));
    await tester.pumpAndSettle();
    expect(find.byType(OtpVerificationScreen), findsOneWidget);
    expect(find.text('Enter verification code'), findsOneWidget);
    expect(find.text('Sent via SMS to +237 6 74 28 91 04'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.byKey(const ValueKey('otp-to-kyc')));
    await tester.tap(find.byKey(const ValueKey('otp-to-kyc')));
    await tester.pumpAndSettle();
    expect(find.byType(FarmerKycScreen), findsOneWidget);
    expect(find.text('Verify your identity'), findsOneWidget);
    expect(find.text('Submit for Review'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('farmer-kyc-submit')));
    await tester.pumpAndSettle();
    expect(find.byType(KycVerificationStatusScreen), findsOneWidget);
    expect(find.text('Verification Pending'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(FarmerKycScreen), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.arrow_back));
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(OtpVerificationScreen), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('otp-back')));
    await tester.tap(find.byKey(const ValueKey('otp-back')));
    await tester.pumpAndSettle();
    expect(find.byType(RegistrationScreen), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.arrow_back));
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('Selecting farmer opens farmer registration and returns', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));

    await tester.tap(find.text('Farmer').first);
    await tester.pump();
    expect(find.text('Continue as Farmer'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('welcome-continue')));
    await tester.tap(find.byKey(const ValueKey('welcome-continue')));
    await tester.pumpAndSettle();

    final registration = tester.widget<RegistrationScreen>(
      find.byType(RegistrationScreen),
    );
    expect(registration.role, RegistrationRole.farmer);
    expect(find.text('Farmer Account'), findsOneWidget);
    expect(
      find.textContaining('raising capital for your farm.'),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('KYC status can skip notifications to reach farmer dashboard', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: KycVerificationStatusScreen()),
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('kyc-status-notifications')),
    );
    await tester.tap(find.byKey(const ValueKey('kyc-status-notifications')));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationPermissionScreen), findsOneWidget);
    expect(find.text('Never miss a harvest update'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('notification-skip')));
    await tester.tap(find.byKey(const ValueKey('notification-skip')));
    await tester.pumpAndSettle();
    expect(find.byType(FarmerDashboardScreen), findsOneWidget);
    expect(find.byType(KycVerificationStatusScreen), findsNothing);
  });

  testWidgets('Enabling notifications continues to farmer dashboard', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: NotificationPermissionScreen()),
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('notification-enable')),
    );
    await tester.tap(find.byKey(const ValueKey('notification-enable')));
    await tester.pumpAndSettle();
    expect(find.byType(FarmerDashboardScreen), findsOneWidget);
    expect(find.byType(NotificationPermissionScreen), findsNothing);
  });

  testWidgets('Farmer dashboard screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: FarmerDashboardScreen()));
    expect(find.text('Samuel Tabi'), findsOneWidget);
    expect(find.text('Total Capital Raised'), findsOneWidget);
    expect(find.text('Mbalmayo Cocoa Expansion'), findsOneWidget);
    expect(find.text('Kribi Plantain Irrigation'), findsOneWidget);
    await tester.tap(find.text('New Project Pitch'));
    await tester.pumpAndSettle();
    expect(find.byType(CreateProjectPitchScreen), findsOneWidget);
    expect(find.text('KYC not yet validated'), findsOneWidget);
    expect(find.text('KYC Pending'), findsOneWidget);
    expect(find.text('Save Draft'), findsOneWidget);
    expect(find.text('Publish'), findsOneWidget);
    expect(
      tester
          .widget<ElevatedButton>(
            find.byKey(const ValueKey('create-pitch-publish')),
          )
          .onPressed,
      isNull,
    );
    expect(find.text('Projected Investor ROI'), findsNothing);
    expect(find.text('Cassava'), findsNothing);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(FarmerDashboardScreen), findsOneWidget);

    await tester.tap(find.text('New Project Pitch'));
    await tester.pumpAndSettle();
    expect(find.byType(CreateProjectPitchScreen), findsOneWidget);
    await tester.tap(find.text('Check KYC Status'));
    await tester.pumpAndSettle();
    expect(find.text('Verification Pending'), findsOneWidget);
  });

  testWidgets('Approved KYC hides warning and enables publish', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: FarmerDashboardScreen(kycPending: false)),
    );
    expect(find.text('KYC Verified'), findsOneWidget);

    await tester.tap(find.text('New Project Pitch'));
    await tester.pumpAndSettle();

    expect(find.byType(CreateProjectPitchScreen), findsOneWidget);
    expect(find.text('KYC not yet validated'), findsNothing);
    expect(find.text('KYC Pending'), findsNothing);
    expect(find.text('Save Draft'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('create-pitch-publish')),
    );
    expect(
      tester
          .widget<ElevatedButton>(
            find.byKey(const ValueKey('create-pitch-publish')),
          )
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.byKey(const ValueKey('create-pitch-publish')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Project publishing is unavailable until the API is connected.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Save Draft opens project discovery feed', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: CreateProjectPitchScreen(kycPending: true)),
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('create-pitch-save-draft')),
    );
    await tester.tap(find.byKey(const ValueKey('create-pitch-save-draft')));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectDiscoveryFeedScreen), findsOneWidget);
    expect(find.text('Discover Farms'), findsOneWidget);
  });

  testWidgets('Farmer project detail opens pitch without KYC warning', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: FarmerDashboardScreen(kycPending: false)),
    );

    await tester.ensureVisible(find.text('Bafoussam Maize & Soy'));
    await tester.tap(find.text('Bafoussam Maize & Soy'));
    await tester.pumpAndSettle();
    expect(find.byType(FarmerProjectDetailScreen), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('farmer-project-new-pitch')),
    );
    await tester.tap(find.byKey(const ValueKey('farmer-project-new-pitch')));
    await tester.pumpAndSettle();
    expect(find.byType(CreateProjectPitchScreen), findsOneWidget);
    expect(find.text('KYC not yet validated'), findsNothing);
    expect(
      tester
          .widget<ElevatedButton>(
            find.byKey(const ValueKey('create-pitch-publish')),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('Admin KYC review queue filters and inspects applications', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1040);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: AdminKycReviewQueueScreen()),
    );

    expect(find.text('Admin KYC Review Queue'), findsOneWidget);
    expect(find.text('Pending (4)'), findsOneWidget);
    expect(find.text('All (12)'), findsOneWidget);
    expect(find.text('Samuel Tabi'), findsWidgets);
    expect(find.text('Automated Checks'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('All (12)'));
    await tester.pump();
    expect(find.text('Emmanuel Nfor'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('admin-kyc-search')));
    await tester.enterText(
      find.byKey(const ValueKey('admin-kyc-search')),
      'CM-2023-41905',
    );
    await tester.pump();
    expect(find.text("Beatrice N'Gozi"), findsOneWidget);

    await tester.tap(find.text("Beatrice N'Gozi").first);
    await tester.pump();
    expect(find.text('+237 675 210 438'), findsOneWidget);

    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    expect(find.text('Pending (3)'), findsOneWidget);
    expect(find.text('Approved'), findsWidgets);

    await tester.tap(find.text('Payouts'));
    await tester.pumpAndSettle();
    expect(find.byType(AdminPayoutDistributionReceiptsScreen), findsOneWidget);
  });

  testWidgets('Admin project approval queue inspects and approves pitches', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1040);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: AdminProjectApprovalQueueScreen()),
    );

    expect(find.text('Admin Project Approval Queue'), findsOneWidget);
    expect(find.text('Pending Review (3)'), findsOneWidget);
    expect(find.text('Approved (18)'), findsOneWidget);
    expect(find.text('Submitted Agricultural Pitches'), findsOneWidget);
    expect(find.text('Mbalmayo Cocoa Expansion'), findsWidgets);
    expect(find.text('Agronomist & Escrow Readiness'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Bafoussam Maize & Soy'));
    await tester.pump();
    expect(find.text('Beatrice Ngozi'), findsOneWidget);

    await tester.tap(find.text('Approve & List'));
    await tester.pumpAndSettle();
    expect(find.text('Pending Review (2)'), findsOneWidget);
    expect(find.text('Approved (19)'), findsOneWidget);

    await tester.tap(find.text('KYC Queue'));
    await tester.pumpAndSettle();
    expect(find.byType(AdminKycReviewQueueScreen), findsOneWidget);
  });

  testWidgets('Admin KYC sidebar opens the project approval queue', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1040);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: AdminKycReviewQueueScreen()),
    );

    await tester.tap(find.text('Project Approvals'));
    await tester.pumpAndSettle();
    expect(find.byType(AdminProjectApprovalQueueScreen), findsOneWidget);
    expect(find.text('Admin Project Approval Queue'), findsOneWidget);
  });

  testWidgets('Admin sidebar routes all sections from every admin page', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final destinations =
        <
          ({
            String label,
            Widget page,
            Type pageType,
            String title,
            AdminConsoleSection section,
          })
        >[
          (
            label: 'KYC Queue',
            page: const AdminKycReviewQueueScreen(),
            pageType: AdminKycReviewQueueScreen,
            title: 'Admin KYC Review Queue',
            section: AdminConsoleSection.kycQueue,
          ),
          (
            label: 'Project Approvals',
            page: const AdminProjectApprovalQueueScreen(),
            pageType: AdminProjectApprovalQueueScreen,
            title: 'Admin Project Approval Queue',
            section: AdminConsoleSection.projectApprovals,
          ),
          (
            label: 'Harvest Settlements',
            page: const AdminHarvestSettlementCalculatorScreen(),
            pageType: AdminHarvestSettlementCalculatorScreen,
            title: 'Harvest Settlement Calculator',
            section: AdminConsoleSection.harvestSettlements,
          ),
          (
            label: 'Payouts',
            page: const AdminPayoutDistributionReceiptsScreen(),
            pageType: AdminPayoutDistributionReceiptsScreen,
            title: 'Payout Distribution & Receipts',
            section: AdminConsoleSection.payouts,
          ),
        ];

    for (final source in destinations) {
      for (final destination in destinations) {
        if (source.section == destination.section) continue;

        await tester.pumpWidget(MaterialApp(home: source.page));
        await tester.tap(find.text(destination.label));
        await tester.pumpAndSettle();

        expect(find.byType(destination.pageType), findsOneWidget);
        expect(find.text(destination.title), findsOneWidget);
      }
    }
  });

  testWidgets('Admin harvest settlement calculator updates distributions', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1093);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: AdminHarvestSettlementCalculatorScreen()),
    );

    expect(find.text('Harvest Settlement Calculator'), findsOneWidget);
    expect(find.text('Revenue & Fee Breakdown'), findsOneWidget);
    expect(find.text('Proportional Profit Share Preview'), findsOneWidget);
    expect(find.text('100.0% Allocated'), findsOneWidget);
    expect(find.textContaining('\$1,920.00'), findsWidgets);
    expect(find.text('19.2% ROI'), findsOneWidget);
    expect(find.text('\$11,920.00'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('revenue-preset-11200')));
    await tester.pump();
    expect(find.textContaining('9.6% ROI'), findsOneWidget);
    expect(find.text('\$10,960.00'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('confirm-harvest-settlement')));
    await tester.pump();
    expect(
      find.text(
        'Settlement confirmation is a demo; no payouts have been initiated.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Project Approvals'));
    await tester.pumpAndSettle();
    expect(find.byType(AdminProjectApprovalQueueScreen), findsOneWidget);
  });

  testWidgets('Admin payout ledger filters and previews receipts', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: AdminPayoutDistributionReceiptsScreen()),
    );

    expect(find.text('Payout Distribution & Receipts'), findsOneWidget);
    expect(find.text('Investor Disbursement Ledger'), findsOneWidget);
    expect(find.text('Batch #STL-2026-041'), findsOneWidget);
    expect(find.text('18 / 24'), findsOneWidget);
    expect(find.text('#RCP-88412'), findsOneWidget);
    expect(find.text('Amara Ndiaye'), findsWidgets);
    expect(find.text('\$1,490.00'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Pending').first);
    await tester.pump();
    expect(find.text('Clarisse Atangana'), findsWidgets);
    expect(find.text('Payout Receipt'), findsOneWidget);
    expect(find.text('#RCP-88414'), findsOneWidget);
    expect(
      find.text('A receipt will be available after this payout is credited.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Credited'));
    await tester.pump();
    await tester.tap(find.text('Receipt').last);
    await tester.pump();
    expect(find.text('Jean-Paul Fotso'), findsWidgets);
    expect(find.text('#RCP-88413'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('download-payout-receipt')));
    await tester.pump();
    expect(
      find.text('Receipt PDF export is not connected yet.'),
      findsOneWidget,
    );
  });

  testWidgets('Bafoussam project opens the detail timeline', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: FarmerDashboardScreen()));
    final project = find.text('Bafoussam Maize & Soy');
    await tester.ensureVisible(project);
    await tester.tap(project);
    await tester.pumpAndSettle();

    expect(find.byType(FarmerProjectDetailScreen), findsOneWidget);
    expect(find.text('Farm progress timeline'), findsOneWidget);
    expect(find.text('Harvest Prep'), findsOneWidget);
    expect(find.text('100% Funded'), findsOneWidget);
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(find.byType(PostFarmProgressUpdateScreen), findsOneWidget);
    expect(find.text('Offline draft saved locally'), findsOneWidget);
    expect(find.text('Publish Update'), findsOneWidget);
  });

  testWidgets('Discovery categories scroll horizontally to more filters', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: ProjectDiscoveryFeedScreen()),
    );
    expect(find.byType(ProjectDiscoveryFeedScreen), findsOneWidget);
    expect(find.text('Discover Farms'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    final categoryViewport = tester.getRect(
      find.byKey(const ValueKey('discovery-categories')),
    );
    expect(
      tester.getRect(find.text('Fisheries')).left,
      greaterThanOrEqualTo(categoryViewport.right),
    );

    await tester.drag(
      find.byKey(const ValueKey('discovery-categories')),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fisheries'), findsOneWidget);
    expect(find.text('Beekeeping'), findsOneWidget);
    expect(
      tester.getRect(find.text('Fisheries')).left,
      lessThan(categoryViewport.right),
    );
  });

  testWidgets('Portfolio tab opens the investor portfolio dashboard', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: ProjectDiscoveryFeedScreen()),
    );

    await tester.tap(find.text('Portfolio'));
    await tester.pumpAndSettle();

    expect(find.byType(InvestorPortfolioDashboardScreen), findsOneWidget);
    expect(find.text('My Portfolio'), findsOneWidget);
    expect(find.text('\$1,850.00'), findsOneWidget);
    expect(find.text('Active farm investments'), findsOneWidget);
    expect(find.text('Bafoussam Maize & Soy'), findsOneWidget);
    expect(find.text('Mbalmayo Cocoa\nExpansion'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfilePayoutSettingsScreen), findsOneWidget);
    expect(find.text('Profile & Payouts'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(InvestorPortfolioDashboardScreen), findsOneWidget);

    await tester.tap(find.text('Wallet'));
    await tester.pumpAndSettle();
    expect(find.byType(WalletTransactionScreen), findsOneWidget);
    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectDiscoveryFeedScreen), findsOneWidget);

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectDiscoveryFeedScreen), findsOneWidget);
  });

  testWidgets('Wallet tab opens the wallet transaction screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: ProjectDiscoveryFeedScreen()),
    );

    await tester.tap(find.text('Wallet'));
    await tester.pumpAndSettle();

    expect(find.byType(WalletTransactionScreen), findsOneWidget);
    expect(find.text('Available Balance'), findsOneWidget);
    expect(find.text('\$1,240.00'), findsOneWidget);
    expect(find.text('Escrow Locked Funds'), findsOneWidget);
    expect(find.text('Transaction history'), findsOneWidget);
    expect(find.text('Profit Payout • Cassava #12'), findsOneWidget);
    expect(find.text('Deposit via MTN MoMo'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfilePayoutSettingsScreen), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(WalletTransactionScreen), findsOneWidget);

    await tester.tap(find.text('Portfolio'));
    await tester.pumpAndSettle();
    expect(find.byType(InvestorPortfolioDashboardScreen), findsOneWidget);

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectDiscoveryFeedScreen), findsOneWidget);
  });

  testWidgets('Profile tab opens profile and payout settings', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: ProjectDiscoveryFeedScreen()),
    );

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfilePayoutSettingsScreen), findsOneWidget);
    expect(find.text('Profile & Payouts'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectDiscoveryFeedScreen), findsOneWidget);
  });

  testWidgets('Wallet deposit screen selects funding source and amount', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: ProjectDiscoveryFeedScreen()),
    );

    await tester.tap(find.text('Wallet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deposit'));
    await tester.pumpAndSettle();

    expect(find.byType(WalletDepositScreen), findsOneWidget);
    expect(find.text('Deposit Funds'), findsOneWidget);
    expect(find.text('Select funding source'), findsOneWidget);
    expect(find.text('MTN MoMo'), findsOneWidget);
    expect(find.text('Orange Money'), findsOneWidget);
    expect(find.text('Debit Card'), findsOneWidget);
    expect(find.text('Deposit \$250.00'), findsOneWidget);

    await tester.tap(find.text('\$100'));
    await tester.pump();
    await tester.tap(find.text('Orange Money'));
    await tester.pump();

    expect(find.text('Deposit \$100.00'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('wallet-deposit-submit')));
    await tester.pump();
    expect(find.text('Enter your 4-digit PIN to continue.'), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.arrow_back));
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(WalletTransactionScreen), findsOneWidget);

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectDiscoveryFeedScreen), findsOneWidget);
  });

  testWidgets('Wallet withdrawal screen updates amount and validates PIN', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: ProjectDiscoveryFeedScreen()),
    );

    await tester.tap(find.text('Wallet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Withdraw'));
    await tester.pumpAndSettle();

    expect(find.byType(WalletWithdrawalScreen), findsOneWidget);
    expect(find.text('Withdraw Funds'), findsOneWidget);
    expect(find.text('Amount to withdraw'), findsOneWidget);
    expect(find.text('Send payout to'), findsOneWidget);
    expect(find.text('UBA Cameroon'), findsOneWidget);
    expect(find.text('Confirm & Withdraw \$400.00'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('wallet-withdraw-max')));
    await tester.pump();
    expect(find.text('Confirm & Withdraw \$1240.00'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('wallet-withdraw-submit')));
    await tester.pump();
    expect(find.text('Enter your 4-digit PIN to continue.'), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.arrow_back));
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(WalletTransactionScreen), findsOneWidget);

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectDiscoveryFeedScreen), findsOneWidget);
  });

  testWidgets('Discovery project opens KYC-pending project details', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: ProjectDiscoveryFeedScreen()),
    );
    final project = find.text('Mbalmayo Cocoa Expansion');
    await tester.ensureVisible(project);
    await tester.tap(project);
    await tester.pumpAndSettle();

    expect(find.byType(ProjectDetailKycPendingScreen), findsOneWidget);
    expect(find.text('KYC verification required to invest'), findsOneWidget);
    expect(
      find.text('Funds Locked in Escrow until 100% funded'),
      findsOneWidget,
    );
    expect(find.text('Invest Now'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('project-detail-invest')),
    );
    await tester.tap(find.byKey(const ValueKey('project-detail-invest')));
    await tester.pumpAndSettle();
    expect(find.byType(InvestmentSelectionScreen), findsOneWidget);
    expect(find.text('Select Investment'), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.arrow_back));
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectDetailKycPendingScreen), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.arrow_back));
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectDiscoveryFeedScreen), findsOneWidget);

    final otherProject = find.text('Douala Free-Range Poultry');
    await tester.ensureVisible(otherProject);
    await tester.tap(otherProject);
    await tester.pumpAndSettle();
    expect(find.byType(ProjectDetailKycPendingScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectDiscoveryFeedScreen), findsOneWidget);
  });

  testWidgets('Investment presets update the payout estimate', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: InvestmentSelectionScreen()),
    );

    expect(find.text('5 shares (\$50/share)'), findsOneWidget);
    expect(find.text('+\$46.25'), findsOneWidget);
    expect(find.text('\$296.25'), findsOneWidget);

    await tester.tap(find.text('\$100'));
    await tester.pump();

    expect(find.text('2 shares (\$50/share)'), findsOneWidget);
    expect(find.text('\$100.00'), findsOneWidget);
    expect(find.text('+\$18.50'), findsOneWidget);
    expect(find.text('\$118.50'), findsOneWidget);

    await tester.tap(find.text('Confirm & Choose Payment'));
    await tester.pumpAndSettle();

    expect(find.byType(PaymentCheckoutScreen), findsOneWidget);
    expect(find.text('Select payment method'), findsOneWidget);
    expect(find.text('Authorize & Pay \$100.00'), findsNothing);

    await tester.tap(find.text('MTN MoMo'));
    await tester.pumpAndSettle();
    expect(find.text('Authorize & Pay \$100.00'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Authorize & Pay \$100.00'), findsNothing);
    expect(find.byType(PaymentCheckoutScreen), findsOneWidget);

    await tester.tap(find.text('Orange Money'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Approve the payment request in your Orange Money'),
      findsOneWidget,
    );
  });
}
