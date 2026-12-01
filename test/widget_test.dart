import 'package:assest_test/core/data/demo_seed.dart';
import 'package:assest_test/core/data/synthetic_asset_generator.dart';
import 'package:assest_test/core/permissions/role_permissions.dart';
import 'package:assest_test/features/work_orders/domain/work_order_entity.dart';
import 'package:assest_test/features/work_orders/domain/work_order_rules.dart';
import 'package:assest_test/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Hospital Asset Lifecycle Demo renders dashboard & navigates modules', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const ProviderScope(child: AssetStressTestApp()));
    await tester.pumpAndSettle();

    expect(find.text('Hospital Asset Lifecycle • Demo'), findsOneWidget);
    expect(find.text('Clinical Engineering & Asset Command'), findsOneWidget);
    expect(find.text('Managed Assets'), findsOneWidget);

    // Navigate to Asset Register
    await tester.tap(find.text('Asset Register'));
    await tester.pumpAndSettle();
    expect(find.text('Hospital Asset Register'), findsOneWidget);
    expect(find.text('MED-0001'), findsOneWidget);

    // Activate 1,500+ synthetic fleet
    await tester.tap(find.text('Load 1,500+ Fleet'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1515 matching records'), findsOneWidget);

    // Navigate to Work Orders
    await tester.tap(find.text('Work Orders'));
    await tester.pumpAndSettle();
    expect(find.text('Maintenance Work Orders'), findsOneWidget);
    expect(find.text('WO-1042'), findsOneWidget);

    // Navigate to Inspections
    await tester.tap(find.text('Inspections'));
    await tester.pumpAndSettle();
    expect(find.text('Dynamic Safety & PM Inspections'), findsOneWidget);

    // Navigate to Calibration & PM
    await tester.tap(find.text('Calibration & PM'));
    await tester.pumpAndSettle();
    expect(find.text('Metrology Calibration & PM Compliance'), findsOneWidget);

    // Navigate to Spare Parts
    await tester.tap(find.text('Spare Parts'));
    await tester.pumpAndSettle();
    expect(find.text('Critical Spare Parts & Consumables'), findsOneWidget);

    // Navigate to Evidence Vault
    await tester.tap(find.text('Evidence Vault'));
    await tester.pumpAndSettle();
    expect(find.text('Evidence & Compliance Document Vault'), findsOneWidget);

    // Navigate to Risk & Reports
    await tester.tap(find.text('Risk & Reports'));
    await tester.pumpAndSettle();
    expect(find.text('Clinical Risk Matrix & Compliance Reports'), findsOneWidget);

    // Navigate to Stress Test Lab
    await tester.tap(find.text('Stress Test Lab'));
    await tester.pumpAndSettle();
    expect(find.text('Prototype Stress Test & Verification Lab'), findsOneWidget);
  });

  test('WorkOrderRules enforces legal transitions and RBAC policies', () {
    final orders = DemoSeed.buildWorkOrders();
    final reportedOrder =
        orders.firstWhere((w) => w.status == WorkOrderStatus.reported);
    final completedOrder =
        orders.firstWhere((w) => w.status == WorkOrderStatus.completed);

    // Invalid jump Reported -> Completed must be denied
    final invalidJump = WorkOrderRules.validateTransition(
      order: reportedOrder,
      target: WorkOrderStatus.completed,
      actorRole: UserRole.clinicalEngineer,
    );
    expect(invalidJump.allowed, isFalse);

    // Assigning without assignee must be denied
    final missingAssignee = WorkOrderRules.validateTransition(
      order: reportedOrder,
      target: WorkOrderStatus.assigned,
      actorRole: UserRole.clinicalEngineer,
    );
    expect(missingAssignee.allowed, isFalse);

    // Assigning with assignee as Clinical Engineer succeeds
    final validAssign = WorkOrderRules.validateTransition(
      order: reportedOrder.copyWith(assignedTo: 'S. Nair (CBET)'),
      target: WorkOrderStatus.assigned,
      actorRole: UserRole.clinicalEngineer,
    );
    expect(validAssign.allowed, isTrue);

    // Verification by Biomed Technician is denied (requires CE)
    final techVerify = WorkOrderRules.validateTransition(
      order: completedOrder,
      target: WorkOrderStatus.verified,
      actorRole: UserRole.biomedTech,
    );
    expect(techVerify.allowed, isFalse);

    // Verification by Clinical Engineer succeeds
    final ceVerify = WorkOrderRules.validateTransition(
      order: completedOrder,
      target: WorkOrderStatus.verified,
      actorRole: UserRole.clinicalEngineer,
    );
    expect(ceVerify.allowed, isTrue);
  });

  test('SyntheticAssetGenerator creates expected 1,500 deterministic records', () {
    final generated = SyntheticAssetGenerator.generate(count: 1500);
    expect(generated.length, 1500);
    expect(generated.first.assetTag, 'MED-0100');
  });

  testWidgets('Mobile viewport renders cleanly and opens drawer', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const ProviderScope(child: AssetStressTestApp()));
    await tester.pumpAndSettle();

    expect(find.text('Clinical Engineering & Asset Command'), findsOneWidget);

    // Open mobile navigation drawer
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.text('LIFECYCLE MODULES'), findsOneWidget);
  });

  testWidgets('Guided scenario launches Defibrillator check & conditional question', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const ProviderScope(child: AssetStressTestApp()));
    await tester.pumpAndSettle();

    // Launch Scenario 2 from Dashboard
    await tester.tap(find.text('Failed Check → Auto Work Order'));
    await tester.pumpAndSettle();

    expect(find.text('Dynamic Safety & PM Inspections'), findsOneWidget);
    expect(find.textContaining('Scenario 2 Active'), findsOneWidget);

    // Conditional question d4 is initially hidden until d2 fails
    expect(
      find.textContaining('Crash cart tagged OUT OF SERVICE'),
      findsNothing,
    );

    // Fail the second Pass/Fail question (d2)
    final failChips = find.widgetWithText(ChoiceChip, 'Fail');
    await tester.tap(failChips.at(1));
    await tester.pumpAndSettle();

    // Conditional follow-up d4 now appears
    expect(
      find.textContaining('Crash cart tagged OUT OF SERVICE'),
      findsOneWidget,
    );
  });
}
