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
import 'package:inroduction_to_mobileapp_project/wallet_transaction_screen.dart';
import 'package:inroduction_to_mobileapp_project/wallet_deposit_screen.dart';
import 'package:inroduction_to_mobileapp_project/wallet_withdrawal_screen.dart';
import 'package:inroduction_to_mobileapp_project/admin/admin_kyc_review_queue.dart';
import 'package:inroduction_to_mobileapp_project/admin/admin_project_approval_queue.dart';
import 'package:inroduction_to_mobileapp_project/admin/admin_harvest_settlement_calculator.dart';
import 'package:inroduction_to_mobileapp_project/admin/admin_payout_distribution_receipts.dart';

void main() {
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
    expect(find.text('Projected Investor ROI'), findsNothing);
    expect(find.text('Cassava'), findsNothing);
    await tester.tap(find.text('Check KYC Status'));
    await tester.pumpAndSettle();
    expect(find.text('Verification Pending'), findsOneWidget);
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
    await tester.pumpWidget(const MyApp());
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
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Portfolio'));
    await tester.pumpAndSettle();

    expect(find.byType(InvestorPortfolioDashboardScreen), findsOneWidget);
    expect(find.text('My Portfolio'), findsOneWidget);
    expect(find.text('\$1,850.00'), findsOneWidget);
    expect(find.text('Active farm investments'), findsOneWidget);
    expect(find.text('Bafoussam Maize & Soy'), findsOneWidget);
    expect(find.text('Mbalmayo Cocoa\nExpansion'), findsOneWidget);
  });

  testWidgets('Wallet tab opens the wallet transaction screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Wallet'));
    await tester.pumpAndSettle();

    expect(find.byType(WalletTransactionScreen), findsOneWidget);
    expect(find.text('Available Balance'), findsOneWidget);
    expect(find.text('\$1,240.00'), findsOneWidget);
    expect(find.text('Escrow Locked Funds'), findsOneWidget);
    expect(find.text('Transaction history'), findsOneWidget);
    expect(find.text('Profit Payout • Cassava #12'), findsOneWidget);
    expect(find.text('Deposit via MTN MoMo'), findsOneWidget);
  });

  testWidgets('Wallet deposit screen selects funding source and amount', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());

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
  });

  testWidgets('Wallet withdrawal screen updates amount and validates PIN', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());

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
  });

  testWidgets('Discovery project opens KYC-pending project details', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());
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
