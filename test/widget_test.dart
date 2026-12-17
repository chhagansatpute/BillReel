import 'dart:io';

import 'package:bill_reel/bill_details/view/bill_details_screen.dart';
import 'package:bill_reel/bill_details/viewmodel/bill_details_viewmodel.dart';
import 'package:bill_reel/bill_upload/view/bill_upload_screen.dart';
import 'package:bill_reel/bill_upload/viewmodel/bill_upload_viewmodel.dart';
import 'package:bill_reel/dashboard/view/dashboard_screen.dart';
import 'package:bill_reel/leaderboard/model/leaderboard_model.dart';
import 'package:bill_reel/leaderboard/view/leaderboard_screen.dart';
import 'package:bill_reel/leaderboard/viewmodel/leaderboard_viewmodel.dart';
import 'package:bill_reel/dashboard/viewmodel/dashboard_viewmodel.dart';
import 'package:bill_reel/login_screen/model/login_model.dart';
import 'package:bill_reel/login_screen/view/login_screen.dart';
import 'package:bill_reel/login_screen/viewmodel/login_viewmodel.dart';
import 'package:bill_reel/main.dart';
import 'package:bill_reel/my_bills/model/my_bills_model.dart';
import 'package:bill_reel/my_bills/view/my_bills_screen.dart';
import 'package:bill_reel/my_bills/viewmodel/my_bills_viewmodel.dart';
import 'package:bill_reel/notification_screen/model/notification_model.dart';
import 'package:bill_reel/notification_screen/view/notification_screen.dart';
import 'package:bill_reel/notification_screen/viewmodel/notification_viewmodel.dart';
import 'package:bill_reel/onboarding_screen/model/onboarding_model.dart';
import 'package:bill_reel/onboarding_screen/view/onboarding_screen.dart';
import 'package:bill_reel/onboarding_screen/viewmodel/onboarding_viewmodel.dart';
import 'package:bill_reel/point_reward/view/point_reward_screen.dart';
import 'package:bill_reel/point_reward/viewmodel/point_reward_viewmodel.dart';
import 'package:bill_reel/profile_screen/view/profile_screen.dart';
import 'package:bill_reel/profile_screen/viewmodel/profile_viewmodel.dart';
import 'package:bill_reel/profile_setup/model/profile_setup_model.dart';
import 'package:bill_reel/profile_setup/view/profile_setup_screen.dart';
import 'package:bill_reel/profile_setup/viewmodel/profile_setup_viewmodel.dart';
import 'package:bill_reel/splash_screen/model/splash_model.dart';
import 'package:bill_reel/splash_screen/view/splash_screen.dart';
import 'package:bill_reel/splash_screen/viewmodel/splash_viewmodel.dart';
import 'package:bill_reel/verify_otp/model/verify_otp_model.dart';
import 'package:bill_reel/verify_otp/view/verify_otp_screen.dart';
import 'package:bill_reel/verify_otp/viewmodel/verify_otp_viewmodel.dart';
import 'package:bill_reel/videos_screen/model/videos_model.dart';
import 'package:bill_reel/videos_screen/view/videos_screen.dart';
import 'package:bill_reel/videos_screen/viewmodel/videos_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  group('LoginViewModel validation', () {
    late LoginViewModel viewModel;

    setUp(() {
      viewModel = LoginViewModel();
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('validates mobile numbers properly', () {
      expect(viewModel.validateMobile(''), isNotNull);
      expect(viewModel.validateMobile('1234567890'), isNotNull);
      expect(viewModel.validateMobile('98765'), isNotNull);
      expect(viewModel.validateMobile('9876543210'), isNull);
    });

    test('validates email addresses properly', () {
      expect(viewModel.validateEmail(''), isNotNull);
      expect(viewModel.validateEmail('invalid-email'), isNotNull);
      expect(viewModel.validateEmail('user@domain'), isNotNull);
      expect(viewModel.validateEmail('user@example.com'), isNull);
    });
  });

  group('LoginScreen UI and responsiveness', () {
    testWidgets('renders all visual elements from the design', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

      expect(find.text('BillReel'), findsOneWidget);
      expect(find.text('+20 pts'), findsOneWidget);
      expect(find.text('Upload bills. Watch\nreels. Earn rewards.'), findsOneWidget);
      expect(find.text('10 bills a month'), findsOneWidget);
      expect(find.text('Earn points'), findsOneWidget);
      expect(find.text('Win gifts'), findsOneWidget);
      expect(find.text('Continue with mobile number'), findsOneWidget);
      expect(find.text('Continue with email'), findsOneWidget);
      expect(find.text('Browse as guest'), findsOneWidget);
      expect(
        find.text('By continuing you accept the Terms and Privacy Policy.'),
        findsOneWidget,
      );
    });

    testWidgets('renders without overflow on small mobile screen (320x568)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Continue with mobile number'), findsOneWidget);
    });

    testWidgets('renders without overflow on large mobile screen (430x932)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Continue with email'), findsOneWidget);
    });

    testWidgets('validates mobile number in auth bottom sheet', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

      final mobileButton = find.byKey(const Key('continue_mobile_button'));
      await tester.ensureVisible(mobileButton);
      await tester.tap(mobileButton);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('auth_sheet_submit_button')));
      await tester.pump();
      expect(find.text('Please enter your mobile number.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('mobile_input_field')),
        '12345',
      );
      await tester.tap(find.byKey(const Key('auth_sheet_submit_button')));
      await tester.pump();
      expect(
        find.text('Enter a valid 10-digit mobile number.'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('mobile_input_field')),
        '9876543210',
      );
      await tester.tap(find.byKey(const Key('auth_sheet_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Verify your number'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is RichText &&
              w.text.toPlainText().contains('+91 98765 43210'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('validates email in auth bottom sheet', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

      final emailButton = find.byKey(const Key('continue_email_button'));
      await tester.ensureVisible(emailButton);
      await tester.tap(emailButton);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('email_input_field')),
        'bad-email',
      );
      await tester.tap(find.byKey(const Key('auth_sheet_submit_button')));
      await tester.pump();
      expect(find.text('Enter a valid email address.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('email_input_field')),
        'user@example.com',
      );
      await tester.tap(find.byKey(const Key('auth_sheet_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Verify your email'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is RichText &&
              w.text.toPlainText().contains(
                'Enter the 6-digit OTP we sent to user@example.com',
              ),
        ),
        findsOneWidget,
      );
      expect(find.text('Use mobile instead'), findsOneWidget);

      await tester.tap(find.byKey(const Key('use_email_instead_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('mobile_input_field')), findsOneWidget);
    });

    test('LoginUiState preserves defaults and updates cleanly', () {
      const state = LoginUiState();
      expect(state.activeMethod, LoginMethod.mobile);
      expect(state.status, LoginSubmissionStatus.idle);
    });
  });

  group('VerifyOtpViewModel validation & lockout', () {
    test('validates 6-digit OTP completeness and format', () {
      final vm = VerifyOtpViewModel(startTimers: false);
      addTearDown(vm.dispose);

      expect(vm.validateOtp(''), isNotNull);
      expect(vm.validateOtp('12345'), isNotNull);
      expect(vm.validateOtp('12a456'), isNotNull);
      expect(vm.validateOtp('123456'), isNull);
    });

    test('locks after 3 wrong OTP attempts and verifies 123456', () async {
      final vm = VerifyOtpViewModel(startTimers: false);
      addTearDown(vm.dispose);

      vm.applyPastedOtp('111111');
      expect(await vm.verifyOtp(), isFalse);
      expect(vm.state.wrongAttempts, 1);
      expect(vm.state.isLocked, isFalse);

      vm.applyPastedOtp('222222');
      expect(await vm.verifyOtp(), isFalse);
      expect(vm.state.wrongAttempts, 2);

      vm.applyPastedOtp('333333');
      expect(await vm.verifyOtp(), isFalse);
      expect(vm.state.wrongAttempts, 3);
      expect(vm.state.isLocked, isTrue);

      final successVm = VerifyOtpViewModel(startTimers: false);
      addTearDown(successVm.dispose);
      successVm.applyPastedOtp('123456');
      expect(await successVm.verifyOtp(), isTrue);
      expect(successVm.state.status, VerifyOtpStatus.verified);

      final emailVm = VerifyOtpViewModel(
        email: 'user@example.com',
        channel: OtpChannel.email,
        startTimers: false,
      );
      addTearDown(emailVm.dispose);
      expect(emailVm.state.formattedDestination, 'user@example.com');
      emailVm.applyPastedOtp('123456');
      expect(await emailVm.verifyOtp(), isTrue);
      expect(emailVm.state.statusMessage, 'Email verified successfully!');
    });
  });

  group('VerifyOtpScreen UI and responsiveness', () {
    testWidgets('renders all elements from the design without overflow', (
      tester,
    ) async {
      final vm = VerifyOtpViewModel(
        phoneNumber: '9876543210',
        startTimers: false,
      );
      addTearDown(vm.dispose);

      await tester.pumpWidget(
        MaterialApp(home: VerifyOtpScreen(viewModel: vm)),
      );

      expect(find.text('Step 2 of 3'), findsOneWidget);
      expect(find.text('Verify your number'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is RichText &&
              w.text.toPlainText().contains('+91 98765 43210'),
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText().contains('00:24'),
        ),
        findsOneWidget,
      );
      expect(find.text('Use email instead'), findsOneWidget);
      expect(
        find.text(
          'After 3 wrong attempts we pause for a few minutes, or you can sign in with an email link.',
        ),
        findsOneWidget,
      );
      expect(find.text('Verify and continue'), findsOneWidget);
      for (var i = 0; i < 6; i++) {
        expect(find.byKey(Key('otp_box_$i')), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders cleanly on small (320x568) and large (430x932) screens', (
      tester,
    ) async {
      for (final size in const [Size(320, 568), Size(430, 932)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final vm = VerifyOtpViewModel(startTimers: false);
        addTearDown(vm.dispose);

        await tester.pumpWidget(
          MaterialApp(home: VerifyOtpScreen(viewModel: vm)),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Verify and continue'), findsOneWidget);
      }
    });

    testWidgets('shows validation error for incomplete OTP and verifies 123456', (
      tester,
    ) async {
      final vm = VerifyOtpViewModel(startTimers: false);
      addTearDown(vm.dispose);

      await tester.pumpWidget(
        MaterialApp(home: VerifyOtpScreen(viewModel: vm)),
      );

      final submit = find.byKey(const Key('verify_otp_submit_button'));
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pump();
      expect(
        find.text('Please enter the complete 6-digit OTP.'),
        findsOneWidget,
      );

      const code = '123456';
      for (var i = 0; i < 6; i++) {
        await tester.enterText(find.byKey(Key('otp_box_$i')), code[i]);
      }
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();

      expect(find.text('Number verified successfully!'), findsOneWidget);
    });

    testWidgets('Use email instead switches back to email auth sheet', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

      final mobileButton = find.byKey(const Key('continue_mobile_button'));
      await tester.ensureVisible(mobileButton);
      await tester.tap(mobileButton);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('mobile_input_field')),
        '9876543210',
      );
      await tester.tap(find.byKey(const Key('auth_sheet_submit_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('use_email_instead_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('email_input_field')), findsOneWidget);
    });
  });

  group('ProfileSetupViewModel validation', () {
    test('validates full name, age group, city, categories, and consent', () {
      final vm = ProfileSetupViewModel();
      addTearDown(vm.dispose);

      expect(vm.validateFullName(''), isNotNull);
      expect(vm.validateFullName('A'), isNotNull);
      expect(vm.validateFullName('Subodh Patil'), isNull);

      expect(vm.validateAgeGroup(null), isNotNull);
      expect(vm.validateAgeGroup('25 - 34'), isNull);

      expect(vm.validateCity(''), isNotNull);
      expect(vm.validateCity('P'), isNotNull);
      expect(vm.validateCity('Pune'), isNull);

      expect(vm.validateCategories(<String>{}), isNotNull);
      expect(vm.validateCategories({'Grocery'}), isNull);

      expect(vm.validateConsent(false), isNotNull);
      expect(vm.validateConsent(true), isNull);
    });

    test('submitProfile enforces all required validations', () async {
      final vm = ProfileSetupViewModel();
      addTearDown(vm.dispose);

      vm.toggleCategory('Grocery');
      vm.toggleCategory('Electronics');
      vm.toggleConsent(false);

      expect(await vm.submitProfile(), isFalse);
      expect(vm.state.fullNameError, isNotNull);
      expect(vm.state.cityError, isNotNull);
      expect(vm.state.categoriesError, isNotNull);
      expect(vm.state.consentError, isNotNull);

      vm.updateFullName('Subodh Patil');
      vm.updateCity('Pune');
      vm.toggleCategory('Grocery');
      vm.toggleConsent(true);

      expect(await vm.submitProfile(), isTrue);
      expect(vm.state.status, ProfileSetupStatus.completed);
    });
  });

  group('ProfileSetupScreen UI and responsiveness', () {
    testWidgets('renders all elements from the design without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: ProfileSetupScreen()),
      );

      expect(find.text('Step 3 of 3'), findsOneWidget);
      expect(find.text('Set up your profile'), findsOneWidget);
      expect(
        find.text('This helps us show offers and videos you will like.'),
        findsOneWidget,
      );
      expect(find.text('Add a profile photo (optional)'), findsOneWidget);
      expect(find.text('Full name'), findsOneWidget);
      expect(find.text('Age group'), findsOneWidget);
      expect(find.text('City'), findsOneWidget);
      expect(find.text('What do you shop for?'), findsOneWidget);
      for (final category in const [
        'Grocery',
        'Electronics',
        'Clothing',
        'Beauty',
        'Home',
        'Kids',
      ]) {
        expect(find.text(category), findsOneWidget);
      }
      expect(find.text('Fingerprint / Face unlock'), findsOneWidget);
      expect(find.text('Start earning'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders cleanly on small (320x568) and large (430x932) screens', (
      tester,
    ) async {
      for (final size in const [Size(320, 568), Size(430, 932)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const MaterialApp(home: ProfileSetupScreen()),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Start earning'), findsOneWidget);
      }
    });

    testWidgets('shows validation errors and submits valid profile', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(home: ProfileSetupScreen()),
      );

      final submit = find.byKey(const Key('profile_submit_button'));
      await tester.dragUntilVisible(
        submit,
        find.byType(CustomScrollView),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pump();

      expect(find.text('Please enter your full name.'), findsOneWidget);
      expect(find.text('Please enter your city.'), findsOneWidget);

      final fullNameField = find.byKey(const Key('profile_full_name_field'));
      await tester.dragUntilVisible(
        fullNameField,
        find.byType(CustomScrollView),
        const Offset(0, 200),
      );
      await tester.enterText(fullNameField, 'Subodh Patil');
      await tester.enterText(
        find.byKey(const Key('profile_city_field')),
        'Pune',
      );
      await tester.dragUntilVisible(
        submit,
        find.byType(CustomScrollView),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();

      expect(
        find.text('Profile setup complete! Welcome, Subodh Patil'),
        findsOneWidget,
      );
    });

    testWidgets('picks photo from camera and gallery, handles error and remove', (
      tester,
    ) async {
      final vm = ProfileSetupViewModel(
        pickImage: (source) async {
          if (source == ImageSource.camera) {
            throw PlatformException(
              code: 'camera_access_denied',
              message: 'Camera permission denied.',
            );
          }
          return '/mock/gallery_photo.jpg';
        },
      );
      addTearDown(vm.dispose);

      await tester.pumpWidget(
        MaterialApp(home: ProfileSetupScreen(viewModel: vm)),
      );

      await tester.tap(find.byKey(const Key('profile_photo_picker')));
      await tester.pumpAndSettle();

      expect(find.text('Take a photo'), findsOneWidget);
      expect(find.text('Choose from gallery'), findsOneWidget);

      await tester.tap(find.byKey(const Key('pick_photo_camera')));
      await tester.pumpAndSettle();
      expect(find.text('Camera permission denied.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('profile_photo_picker')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pick_photo_gallery')));
      await tester.pumpAndSettle();

      expect(vm.state.photoPath, '/mock/gallery_photo.jpg');
      expect(find.text('Change profile photo'), findsOneWidget);

      await tester.tap(find.byKey(const Key('profile_photo_picker')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('remove_photo_button')));
      await tester.pumpAndSettle();

      expect(vm.state.photoPath, isNull);
      expect(find.text('Add a profile photo (optional)'), findsOneWidget);
    });
  });

  group('DashboardViewModel validation & actions', () {
    test('validates demo video URLs and tracks watch rewards once', () {
      final vm = DashboardViewModel();
      addTearDown(vm.dispose);

      expect(vm.validateVideoUrl(''), isNotNull);
      expect(vm.validateVideoUrl('not-a-url'), isNotNull);
      expect(
        vm.validateVideoUrl(vm.state.featuredReel.videoUrl),
        isNull,
      );
      expect(vm.toggleFeaturedPlay(), isTrue);
      expect(vm.state.isFeaturedPlaying, isTrue);

      expect(vm.claimWatchReward(vm.state.featuredReel.id, 5), isTrue);
      expect(vm.state.points, 255);
      expect(vm.claimWatchReward(vm.state.featuredReel.id, 5), isFalse);
      expect(vm.state.points, 255);
    });

    test('validates bill uploads and enforces monthly 10-bill cap', () {
      final vm = DashboardViewModel();
      addTearDown(vm.dispose);

      expect(
        vm.submitBillUpload(storeName: 'A', amountText: '500'),
        isFalse,
      );
      expect(
        vm.submitBillUpload(storeName: 'DMart', amountText: '0'),
        isFalse,
      );

      expect(
        vm.submitBillUpload(storeName: 'DMart', amountText: '1240'),
        isTrue,
      );
      expect(vm.submitBillUpload(storeName: 'Reliance', amountText: '400'), isTrue);
      expect(vm.submitBillUpload(storeName: 'Croma', amountText: '900'), isTrue);
      expect(vm.state.billsUploaded, 10);

      expect(
        vm.submitBillUpload(storeName: 'Extra', amountText: '100'),
        isFalse,
      );
      expect(
        vm.state.billUploadError,
        'Monthly limit of 10 bills reached.',
      );
    });

    test('filters reels by category and prevents duplicate offer claim', () {
      final vm = DashboardViewModel();
      addTearDown(vm.dispose);

      expect(vm.filteredGridReels.length, 2);
      vm.selectCategory('Electronics');
      expect(vm.filteredGridReels.length, 1);
      expect(vm.filteredGridReels.first.category, 'Electronics');

      expect(vm.claimOffer(), isTrue);
      expect(vm.state.offer.isClaimed, isTrue);
      expect(vm.claimOffer(), isFalse);
    });
  });

  group('DashboardScreen UI and responsiveness', () {
    testWidgets('renders all elements from the design without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));

      expect(find.text('BillReel'), findsOneWidget);
      expect(find.text('250 pts'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Grocery'), findsOneWidget);
      expect(find.text('Electronics'), findsOneWidget);
      expect(find.text('Clothing'), findsOneWidget);
      expect(find.text('Bills this month'), findsOneWidget);
      expect(find.text('7 / 10'), findsOneWidget);
      expect(find.text('Upload'), findsOneWidget);
      expect(find.text('Sponsored'), findsOneWidget);
      expect(find.text('Matches your grocery bills'), findsOneWidget);
      expect(find.text('Weekly grocery savers'), findsOneWidget);
      expect(find.text('Flat ₹50 off on groceries'), findsOneWidget);
      expect(find.text('Claim'), findsOneWidget);
      expect(find.text('Top 5 gadgets under ₹2,000'), findsOneWidget);
      expect(find.text('Festive outfit haul review'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Offers'), findsOneWidget);
      expect(find.text('Rewards'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders cleanly on small (320x568) and large (430x932) screens', (
      tester,
    ) async {
      for (final size in const [Size(320, 568), Size(430, 932)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Bills this month'), findsOneWidget);
      }
    });

    testWidgets('opens BillUploadScreen from Dashboard Upload button and updates progress and points', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('dashboard_upload_button')));
      await tester.pumpAndSettle();

      expect(find.byType(BillUploadScreen), findsOneWidget);
      expect(find.text('7 of 10 used'), findsOneWidget);

      await tester.tap(find.byKey(const Key('bill_upload_submit_button')));
      await tester.pumpAndSettle();

      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.text('8 / 10'), findsOneWidget);
      expect(find.text('270 pts'), findsOneWidget);
    });

    testWidgets('claims offer and switches bottom tabs', (tester) async {
      final rewardVm = PointRewardViewModel(
        loadJsonString: () async =>
            File('assets/data/point_rewards_demo.json').readAsStringSync(),
      );
      addTearDown(rewardVm.dispose);

      await tester.pumpWidget(
        MaterialApp(home: DashboardScreen(rewardViewModel: rewardVm)),
      );

      final claimBtn = find.byKey(const Key('offer_claim_button'));
      await tester.ensureVisible(claimBtn);
      await tester.tap(claimBtn);
      await tester.pumpAndSettle();

      expect(find.text('Claimed'), findsOneWidget);

      await tester.tap(find.byKey(const Key('nav_tab_rewards')));
      await tester.pumpAndSettle();
      expect(find.text('Points and rewards'), findsOneWidget);

      await tester.tap(find.byKey(const Key('nav_tab_profile')));
      await tester.pumpAndSettle();
      expect(find.text('Subodh Patil'), findsOneWidget);
      expect(find.text('My bills'), findsOneWidget);
    });
  });

  group('ProfileViewModel validation & actions', () {
    test('validates edit profile fields and updates user', () {
      final vm = ProfileViewModel();
      addTearDown(vm.dispose);

      expect(
        vm.saveProfileEdit(
          fullName: '',
          phoneNumber: '12345',
          city: '',
        ),
        isFalse,
      );
      expect(vm.state.editNameError, isNotNull);
      expect(vm.state.editPhoneError, isNotNull);
      expect(vm.state.editCityError, isNotNull);

      expect(
        vm.saveProfileEdit(
          fullName: 'Aarav Sharma',
          phoneNumber: '9123456789',
          city: 'Mumbai',
        ),
        isTrue,
      );
      expect(vm.state.user.fullName, 'Aarav Sharma');
      expect(vm.state.user.avatarInitial, 'A');
      expect(vm.state.user.formattedPhoneAndCity, '+91 91234 56789 · Mumbai');
    });

    test('validates referral phone, prevents duplicates, and adds +50 pts', () {
      final vm = ProfileViewModel();
      addTearDown(vm.dispose);

      expect(vm.submitReferral('9876543210'), isFalse);
      expect(vm.state.referPhoneError, 'You cannot refer your own number.');

      expect(vm.submitReferral('9988776655'), isTrue);
      expect(vm.state.user.points, 300);

      expect(vm.submitReferral('9988776655'), isFalse);
      expect(vm.state.referPhoneError, 'Invite already sent to this number.');
    });
  });

  group('ProfileScreen UI and responsiveness', () {
    testWidgets('renders all elements from the design without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('S'), findsOneWidget);
      expect(find.text('Subodh Patil'), findsOneWidget);
      expect(find.text('+91 98765 43210 · Pune'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('8/10'), findsOneWidget);
      expect(find.text('Bills uploaded'), findsOneWidget);
      expect(find.text('250'), findsOneWidget);
      expect(find.text('Points'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('Reviews'), findsOneWidget);
      expect(find.text('My bills'), findsOneWidget);
      expect(find.text('8 this month'), findsOneWidget);
      expect(find.text('My reviews'), findsOneWidget);
      expect(find.text('12 reviews'), findsOneWidget);
      expect(find.text('My channel'), findsOneWidget);
      expect(find.text('4 videos'), findsOneWidget);
      expect(find.text('Refer a friend'), findsOneWidget);
      expect(find.text('+50 pts'), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('Show personalised ads'), findsOneWidget);
      expect(find.text('Use my bill categories for offers'), findsOneWidget);
      expect(find.text('Privacy and security settings'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders cleanly on small (320x568) and large (430x932) screens', (
      tester,
    ) async {
      for (final size in const [Size(320, 568), Size(430, 932)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Subodh Patil'), findsOneWidget);
      }
    });

    testWidgets('validates Edit Profile sheet and clears unread notifications', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

      await tester.tap(find.byKey(const Key('profile_edit_button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('edit_profile_name_field')),
        '',
      );
      await tester.tap(find.byKey(const Key('edit_profile_save_button')));
      await tester.pump();
      expect(find.text('Please enter your full name.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('edit_profile_name_field')),
        'Riya Deshmukh',
      );
      await tester.enterText(
        find.byKey(const Key('edit_profile_city_field')),
        'Nagpur',
      );
      await tester.tap(find.byKey(const Key('edit_profile_save_button')));
      await tester.pumpAndSettle();

      expect(find.text('Riya Deshmukh'), findsOneWidget);
      expect(find.text('+91 98765 43210 · Nagpur'), findsOneWidget);

      final notifRow = find.byKey(const Key('profile_menu_notifications'));
      await tester.ensureVisible(notifRow);
      await tester.tap(notifRow);
      await tester.pumpAndSettle();

      expect(find.text('Notifications'), findsOneWidget);
      await tester.tap(find.byKey(const Key('mark_all_read_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('notifications_back_button')));
      await tester.pumpAndSettle();

      expect(find.text('All read'), findsOneWidget);
    });
  });

  group('NotificationViewModel JSON parsing & validation', () {
    test('validates JSON schema, skips malformed items, and handles errors', () async {
      final invalidVm = NotificationViewModel(
        loadJsonString: () async => '{"not": "a list"}',
        autoLoad: false,
      );
      addTearDown(invalidVm.dispose);
      await invalidVm.loadNotifications();
      expect(invalidVm.state.errorMessage, 'Notifications data must be a JSON list.');

      final mixedVm = NotificationViewModel(
        loadJsonString: () async => '''
        [
          {"id": "", "title": "Bad"},
          {
            "id": "n1",
            "title": "You won a reward",
            "message": "Claim now.",
            "timeAgo": "10 min ago",
            "type": "reward",
            "section": "today",
            "isRead": false
          }
        ]
        ''',
        autoLoad: false,
      );
      addTearDown(mixedVm.dispose);
      await mixedVm.loadNotifications();
      expect(mixedVm.state.errorMessage, isNull);
      expect(mixedVm.state.items.length, 1);
      expect(mixedVm.state.unreadCount, 1);

      expect(mixedVm.markAllAsRead(), isTrue);
      expect(mixedVm.state.unreadCount, 0);
      expect(mixedVm.markAllAsRead(), isFalse);
    });

    test('parses valid NotificationItem from JSON', () {
      final item = NotificationItem.tryFromJson({
        'id': 'n_ok',
        'title': 'Bill approved',
        'message': '20 points added.',
        'timeAgo': '2 hours ago',
        'type': 'billApproved',
        'section': 'today',
        'isRead': false,
      });
      expect(item, isNotNull);
      expect(item!.type, NotificationType.billApproved);
      expect(item.section, NotificationSection.today);
    });
  });

  group('NotificationScreen UI and responsiveness', () {
    Future<String> loadRealDemoJson() async {
      return File('assets/data/notifications_demo.json').readAsStringSync();
    }

    testWidgets('loads demo JSON and renders all elements without overflow', (
      tester,
    ) async {
      final vm = NotificationViewModel(loadJsonString: loadRealDemoJson);
      addTearDown(vm.dispose);

      await tester.pumpWidget(
        MaterialApp(home: NotificationScreen(viewModel: vm)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Mark all read'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('You won a reward'), findsOneWidget);
      expect(find.text('Bill approved'), findsOneWidget);
      expect(find.text('Earlier'), findsOneWidget);
      expect(find.text('New offer for you'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Bill slot available'),
        200,
        scrollable: find.byType(Scrollable),
      );
      expect(find.text('Bill slot available'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Priya joined with your link'),
        200,
        scrollable: find.byType(Scrollable),
      );
      expect(find.text('Priya joined with your link'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Your video got 100 likes'),
        200,
        scrollable: find.byType(Scrollable),
      );
      expect(find.text('Your video got 100 likes'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders cleanly on small (320x568) and large (430x932) screens', (
      tester,
    ) async {
      for (final size in const [Size(320, 568), Size(430, 932)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final vm = NotificationViewModel(loadJsonString: loadRealDemoJson);
        addTearDown(vm.dispose);

        await tester.pumpWidget(
          MaterialApp(home: NotificationScreen(viewModel: vm)),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('You won a reward'), findsOneWidget);
      }
    });

    testWidgets('marks single card and all cards read', (tester) async {
      final vm = NotificationViewModel(loadJsonString: loadRealDemoJson);
      addTearDown(vm.dispose);

      await tester.pumpWidget(
        MaterialApp(home: NotificationScreen(viewModel: vm)),
      );
      await tester.pumpAndSettle();

      expect(vm.state.unreadCount, 2);
      await tester.tap(find.byKey(const Key('notification_card_notif_1')));
      await tester.pumpAndSettle();
      expect(vm.state.unreadCount, 1);

      await tester.tap(find.byKey(const Key('mark_all_read_button')));
      await tester.pumpAndSettle();
      expect(vm.state.unreadCount, 0);
      expect(
        find.text('All notifications marked as read.'),
        findsOneWidget,
      );
    });
  });

  group('MyBillsViewModel JSON parsing & validation', () {
    test('validates JSON payload, filters bills, and resubmits rejected bill', () async {
      final badVm = MyBillsViewModel(
        loadJsonString: () async => '{"invalid": true}',
        autoLoad: false,
      );
      addTearDown(badVm.dispose);
      await badVm.loadBills();
      expect(badVm.state.errorMessage, 'Invalid bills JSON format.');

      final realJson = File('assets/data/my_bills_demo.json').readAsStringSync();
      final vm = MyBillsViewModel(
        loadJsonString: () async => realJson,
        autoLoad: false,
      );
      addTearDown(vm.dispose);
      await vm.loadBills();

      expect(vm.state.uploadedThisMonth, 7);
      expect(vm.state.pointsFromBills, 140);
      expect(vm.state.bills.length, 4);

      vm.selectFilter(BillFilter.approved);
      expect(vm.state.filteredBills.length, 2);

      vm.selectFilter(BillFilter.rejected);
      expect(vm.state.filteredBills.length, 1);

      expect(
        vm.resubmitRejectedBill(
          billId: 'bill_4',
          category: 'B',
          amountText: '0',
        ),
        isFalse,
      );
      expect(vm.state.formErrorMessage, isNotNull);

      expect(
        vm.resubmitRejectedBill(
          billId: 'bill_4',
          category: 'Beauty',
          amountText: '560',
        ),
        isTrue,
      );
      vm.selectFilter(BillFilter.pending);
      expect(vm.state.filteredBills.length, 2);
    });
  });

  group('MyBillsScreen UI and responsiveness', () {
    Future<String> loadRealBillsJson() async {
      return File('assets/data/my_bills_demo.json').readAsStringSync();
    }

    testWidgets('loads demo JSON and renders all elements without overflow', (
      tester,
    ) async {
      final vm = MyBillsViewModel(loadJsonString: loadRealBillsJson);
      addTearDown(vm.dispose);

      await tester.pumpWidget(
        MaterialApp(home: MyBillsScreen(viewModel: vm)),
      );
      await tester.pumpAndSettle();

      expect(find.text('My bills'), findsOneWidget);
      expect(find.text('Uploaded this month'), findsOneWidget);
      expect(find.text('7 / 10'), findsOneWidget);
      expect(find.text('Points from bills'), findsOneWidget);
      expect(find.text('140'), findsOneWidget);
      expect(find.text('Grocery · ₹1,240'), findsOneWidget);
      expect(find.text('Electronics · ₹3,999'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Fake or edited bills lead to rejection and account block.'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Clothing · ₹2,150'), findsOneWidget);
      expect(find.text('Beauty · ₹560'), findsOneWidget);
      expect(
        find.text('Fake or edited bills lead to rejection and account block.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders cleanly on small (320x568) and large (430x932) screens', (
      tester,
    ) async {
      for (final size in const [Size(320, 568), Size(430, 932)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final vm = MyBillsViewModel(loadJsonString: loadRealBillsJson);
        addTearDown(vm.dispose);

        await tester.pumpWidget(
          MaterialApp(home: MyBillsScreen(viewModel: vm)),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('7 / 10'), findsOneWidget);
      }
    });

    testWidgets('filters bills and navigates to BillDetailsScreen on bill tap', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final vm = MyBillsViewModel(loadJsonString: loadRealBillsJson);
      addTearDown(vm.dispose);
      final detailsJson =
          File('assets/data/bill_details_demo.json').readAsStringSync();

      await tester.pumpWidget(
        MaterialApp(
          home: MyBillsScreen(
            viewModel: vm,
            billDetailsBuilder: (bill) => BillDetailsScreen(
              bill: bill,
              viewModel: BillDetailsViewModel(
                bill: bill,
                loadJsonString: () async => detailsJson,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final rejectedFilter = find.byKey(const Key('bills_filter_rejected'));
      await tester.drag(find.byType(Scrollable).first, const Offset(-150, 0));
      await tester.pumpAndSettle();
      await tester.tap(rejectedFilter);
      await tester.pumpAndSettle();
      expect(find.text('Beauty · ₹560'), findsOneWidget);
      expect(find.text('Grocery · ₹1,240'), findsNothing);

      await tester.tap(find.byKey(const Key('bill_card_bill_4')));
      await tester.pumpAndSettle();

      expect(find.text('Bills details'), findsOneWidget);
      expect(find.text('Glow Beauty Studio'), findsNWidgets(2));

      final resubmitBtn = find.byKey(const Key('details_resubmit_button'));
      await tester.dragUntilVisible(
        resubmitBtn,
        find.byType(CustomScrollView),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      await tester.tap(resubmitBtn);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('details_resubmit_amount_field')),
        '0',
      );
      await tester.tap(find.byKey(const Key('details_resubmit_submit_button')));
      await tester.pump();
      expect(
        find.text('Enter a valid bill amount greater than 0.'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('details_resubmit_amount_field')),
        '560',
      );
      await tester.tap(find.byKey(const Key('details_resubmit_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Bill resubmitted for review!'), findsOneWidget);
    });
  });

  group('PointRewardViewModel JSON parsing & redemption validation', () {
    test('validates JSON payload, balance, and coupon redemption', () async {
      final badVm = PointRewardViewModel(
        loadJsonString: () async => '{"balancePoints": -5}',
        autoLoad: false,
      );
      addTearDown(badVm.dispose);
      await badVm.loadRewards();
      expect(badVm.state.errorMessage, 'Invalid rewards JSON format.');

      final realJson =
          File('assets/data/point_rewards_demo.json').readAsStringSync();
      final vm = PointRewardViewModel(
        loadJsonString: () async => realJson,
        autoLoad: false,
      );
      addTearDown(vm.dispose);
      await vm.loadRewards();

      expect(vm.state.balancePoints, 250);
      expect(vm.state.rank, 42);
      expect(vm.state.earnWays.length, 6);
      expect(vm.state.visibleCoupons.length, 2);

      expect(vm.redeemCoupon('coupon_250'), isFalse);
      expect(
        vm.state.statusMessage,
        'Need 250 more points to redeem ₹250 shopping coupon.',
      );

      expect(vm.redeemCoupon('coupon_50'), isTrue);
      expect(vm.state.balancePoints, 150);
      expect(vm.state.redeemable50Count, 1);

      vm.toggleSeeAllCoupons();
      expect(vm.state.visibleCoupons.length, 3);
    });
  });

  group('PointRewardScreen UI and responsiveness', () {
    Future<String> loadRealRewardsJson() async {
      return File('assets/data/point_rewards_demo.json').readAsStringSync();
    }

    testWidgets('loads demo JSON and renders all elements without overflow', (
      tester,
    ) async {
      final vm = PointRewardViewModel(loadJsonString: loadRealRewardsJson);
      addTearDown(vm.dispose);

      await tester.pumpWidget(
        MaterialApp(home: PointRewardScreen(viewModel: vm)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Points and rewards'), findsOneWidget);
      expect(find.text('Your balance'), findsOneWidget);
      expect(find.text('Rank #42'), findsOneWidget);
      expect(find.text('250'), findsOneWidget);
      expect(find.text('points'), findsOneWidget);
      expect(find.text('How to earn'), findsOneWidget);
      expect(find.text('Bill upload'), findsOneWidget);
      expect(find.text('Review'), findsOneWidget);
      expect(find.text('Watch reel'), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);
      expect(find.text('Refer a friend'), findsOneWidget);
      expect(find.text('Creator bonus'), findsOneWidget);
      expect(find.text('Redeem coupons'), findsOneWidget);
      expect(find.text('See all'), findsOneWidget);
      expect(find.text('₹50 shopping coupon'), findsOneWidget);
      expect(find.text('Redeem'), findsOneWidget);
      expect(find.text('₹250 shopping coupon'), findsOneWidget);
      expect(find.text('250 more'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders cleanly on small (320x568) and large (430x932) screens', (
      tester,
    ) async {
      for (final size in const [Size(320, 568), Size(430, 932)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final vm = PointRewardViewModel(loadJsonString: loadRealRewardsJson);
        addTearDown(vm.dispose);

        await tester.pumpWidget(
          MaterialApp(home: PointRewardScreen(viewModel: vm)),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Points and rewards'), findsOneWidget);
      }
    });

    testWidgets('redeems ₹50 coupon, validates ₹250, and toggles See all', (
      tester,
    ) async {
      final vm = PointRewardViewModel(loadJsonString: loadRealRewardsJson);
      addTearDown(vm.dispose);

      await tester.pumpWidget(
        MaterialApp(home: PointRewardScreen(viewModel: vm)),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('redeem_coupon_coupon_50')));
      await tester.tap(find.byKey(const Key('redeem_coupon_coupon_50')));
      await tester.pumpAndSettle();

      expect(find.text('150'), findsOneWidget);
      expect(find.text('350 more'), findsOneWidget);

      await tester.tap(find.byKey(const Key('rewards_see_all_button')));
      await tester.pumpAndSettle();
      expect(find.text('₹500 shopping coupon'), findsOneWidget);
      expect(find.text('Show less'), findsOneWidget);
    });
  });

  group('BillDetailsViewModel JSON parsing & validation', () {
    const sampleApprovedBill = BillRecordItem(
      id: 'bill_1',
      category: 'Grocery',
      amount: 1240,
      dateLabel: '28 Nov 2026',
      detailLabel: '12 items',
      status: BillStatus.approved,
      points: 20,
    );

    test('validates JSON payload, issue reporting, and resubmit', () async {
      final badVm = BillDetailsViewModel(
        bill: sampleApprovedBill,
        loadJsonString: () async => '{"bad": true}',
        autoLoad: false,
      );
      addTearDown(badVm.dispose);
      await badVm.loadDetails();
      expect(
        badVm.state.errorMessage,
        'Invalid bill details JSON format.',
      );

      final realJson =
          File('assets/data/bill_details_demo.json').readAsStringSync();
      final vm = BillDetailsViewModel(
        bill: sampleApprovedBill,
        loadJsonString: () async => realJson,
        autoLoad: false,
      );
      addTearDown(vm.dispose);
      await vm.loadDetails();

      expect(vm.state.detail?.storeName, 'FreshMart Superstore');
      expect(vm.state.detail?.billNumber, '#BILL-1024');
      expect(vm.state.detail?.lineItems.length, 3);

      expect(vm.submitIssueReport('hi'), isFalse);
      expect(
        vm.state.formErrorMessage,
        'Please describe the issue (at least 5 characters).',
      );
      expect(vm.submitIssueReport('Wrong store name shown'), isTrue);
      expect(
        vm.state.statusMessage,
        'Issue reported. Our team will review shortly.',
      );
    });
  });

  group('BillDetailsScreen UI and responsiveness', () {
    const approvedBill = BillRecordItem(
      id: 'bill_1',
      category: 'Grocery',
      amount: 1240,
      dateLabel: '28 Nov 2026',
      detailLabel: '12 items',
      status: BillStatus.approved,
      points: 20,
    );

    Future<String> loadRealBillDetailsJson() async {
      return File('assets/data/bill_details_demo.json').readAsStringSync();
    }

    testWidgets('loads demo JSON and renders all elements without overflow', (
      tester,
    ) async {
      final vm = BillDetailsViewModel(
        bill: approvedBill,
        loadJsonString: loadRealBillDetailsJson,
      );
      addTearDown(vm.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: BillDetailsScreen(bill: approvedBill, viewModel: vm),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bills details'), findsOneWidget);
      expect(find.text('FreshMart Superstore'), findsNWidgets(2));
      expect(find.text('₹1,240'), findsOneWidget);
      expect(find.text('+20 pts'), findsOneWidget);
      expect(find.text('Receipt information'), findsOneWidget);
      expect(find.text('Items in this bill'), findsOneWidget);
      expect(find.text('Organic Milk & Dairy'), findsOneWidget);
      expect(find.text('Report an issue'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders cleanly on small (320x568) and large (430x932) screens', (
      tester,
    ) async {
      for (final size in const [Size(320, 568), Size(430, 932)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final vm = BillDetailsViewModel(
          bill: approvedBill,
          loadJsonString: loadRealBillDetailsJson,
        );
        addTearDown(vm.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: BillDetailsScreen(bill: approvedBill, viewModel: vm),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Bills details'), findsOneWidget);
      }
    });
  });

  group('LeaderboardViewModel JSON parsing & validation', () {
    test('validates JSON payload, splits podium & list, and switches tabs', () async {
      final badVm = LeaderboardViewModel(
        loadJsonString: () async => '{"topShoppers": "invalid"}',
        autoLoad: false,
      );
      addTearDown(badVm.dispose);
      await badVm.loadLeaderboard();
      expect(badVm.state.errorMessage, 'Invalid leaderboard JSON format.');

      final realJson =
          File('assets/data/leaderboard_demo.json').readAsStringSync();
      final vm = LeaderboardViewModel(
        loadJsonString: () async => realJson,
        autoLoad: false,
      );
      addTearDown(vm.dispose);
      await vm.loadLeaderboard();

      expect(vm.state.podiumEntries.length, 3);
      expect(vm.state.rankedListEntries.length, 4);
      expect(vm.state.podiumEntries.first.name, 'Sneha M.');
      expect(vm.state.activeBoard?.currentUser.rank, 42);

      vm.selectTab(LeaderboardTab.topReviewers);
      expect(vm.state.podiumEntries.first.name, 'Pooja S.');
      expect(vm.state.activeBoard?.currentUser.rank, 18);
    });
  });

  group('LeaderBoardScreen UI, navigation & responsiveness', () {
    Future<String> loadRealLeaderboardJson() async {
      return File('assets/data/leaderboard_demo.json').readAsStringSync();
    }

    testWidgets('loads demo JSON and renders all elements without overflow', (
      tester,
    ) async {
      final vm = LeaderboardViewModel(loadJsonString: loadRealLeaderboardJson);
      addTearDown(vm.dispose);

      await tester.pumpWidget(
        MaterialApp(home: LeaderBoardScreen(viewModel: vm)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Leaderboard'), findsOneWidget);
      expect(find.text('Top shoppers'), findsOneWidget);
      expect(find.text('Top reviewers'), findsOneWidget);
      expect(find.text('Sneha M.'), findsOneWidget);
      expect(find.text('1,860'), findsOneWidget);
      expect(find.text('Aman K.'), findsOneWidget);
      expect(find.text('1,420'), findsOneWidget);
      expect(find.text('Rohit P.'), findsOneWidget);
      expect(find.text('1,310'), findsOneWidget);
      expect(find.text('Pooja S.'), findsOneWidget);
      expect(find.text('Karan T.'), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
      expect(find.text('You'), findsOneWidget);
      expect(find.text('250'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('leaderboard_tab_reviewers')));
      await tester.pumpAndSettle();
      expect(find.text('940'), findsOneWidget);
      expect(find.text('18'), findsOneWidget);
    });

    testWidgets('renders cleanly on small (320x568) and large (430x932) screens', (
      tester,
    ) async {
      for (final size in const [Size(320, 568), Size(430, 932)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final vm = LeaderboardViewModel(
          loadJsonString: loadRealLeaderboardJson,
        );
        addTearDown(vm.dispose);

        await tester.pumpWidget(
          MaterialApp(home: LeaderBoardScreen(viewModel: vm)),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Leaderboard'), findsOneWidget);
      }
    });

    testWidgets('opens LeaderBoardScreen from ProfileScreen Leaderboard row', (
      tester,
    ) async {
      final vm = LeaderboardViewModel(loadJsonString: loadRealLeaderboardJson);
      addTearDown(vm.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: ProfileScreen(
            leaderBoardBuilder: (_) => LeaderBoardScreen(viewModel: vm),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final row = find.byKey(const Key('profile_menu_leaderboard'));
      await tester.ensureVisible(row);
      await tester.tap(row);
      await tester.pumpAndSettle();

      expect(find.text('Leaderboard'), findsOneWidget);
      expect(find.text('Sneha M.'), findsOneWidget);
    });
  });

  group('VideosViewModel JSON parsing & validation', () {
    test('validates JSON payload, URLs, comments, and reward deduplication', () async {
      final badVm = VideosViewModel(
        loadJsonString: () async => '{"not": "list"}',
        autoLoad: false,
      );
      addTearDown(badVm.dispose);
      await badVm.loadVideos();
      expect(badVm.state.errorMessage, 'Videos data must be a JSON list.');

      final realJson =
          File('assets/data/videos_demo.json').readAsStringSync();
      final vm = VideosViewModel(
        loadJsonString: () async => realJson,
        autoLoad: false,
      );
      addTearDown(vm.dispose);
      await vm.loadVideos();

      expect(vm.state.filteredReels.length, 3);
      expect(vm.state.activeReel?.creatorHandle, '@riya.reviews');
      expect(vm.state.activeReel?.formattedLikes, '1.2k');
      expect(vm.validateVideoUrl('ftp://bad'), isNotNull);
      expect(vm.validateVideoUrl(vm.state.activeReel!.videoUrl), isNull);

      expect(vm.addComment('reel_mixer_1', 'a'), isFalse);
      expect(vm.state.commentError, 'Please enter at least 2 characters.');
      expect(vm.addComment('reel_mixer_1', 'Great mixer!'), isTrue);
      expect(vm.state.activeReel?.commentsCount, 87);

      expect(vm.shareReel('reel_mixer_1'), isTrue);
      expect(vm.state.earnedPoints, 10);
      expect(vm.shareReel('reel_mixer_1'), isFalse);
      expect(vm.state.earnedPoints, 10);

      expect(vm.claimWatchReward('reel_mixer_1'), isTrue);
      expect(vm.state.earnedPoints, 15);
      expect(vm.claimWatchReward('reel_mixer_1'), isFalse);

      vm.selectTab(VideoFeedTab.following);
      expect(vm.state.filteredReels.length, 2);
    });
  });

  group('VideosScreen UI and responsiveness', () {
    Future<String> loadRealVideosJson() async {
      return File('assets/data/videos_demo.json').readAsStringSync();
    }

    testWidgets('loads demo JSON and renders all elements without overflow', (
      tester,
    ) async {
      final vm = VideosViewModel(loadJsonString: loadRealVideosJson);
      addTearDown(vm.dispose);

      await tester.pumpWidget(
        MaterialApp(home: VideosScreen(viewModel: vm)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Following'), findsOneWidget);
      expect(find.text('For you'), findsOneWidget);
      expect(find.text('+5 pts at 30s'), findsOneWidget);
      expect(find.text('1.2k'), findsOneWidget);
      expect(find.text('86'), findsOneWidget);
      expect(find.text('+10 pts'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('@riya.reviews'), findsOneWidget);
      expect(find.text('Follow'), findsOneWidget);
      expect(
        find.text('Honest review: is this mixer grinder worth ₹2,499?'),
        findsOneWidget,
      );
      expect(find.text('#productreview #electronics #kitchen'), findsOneWidget);
      expect(find.text('View related offers'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders cleanly on small (320x568) and large (430x932) screens', (
      tester,
    ) async {
      for (final size in const [Size(320, 568), Size(430, 932)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final vm = VideosViewModel(loadJsonString: loadRealVideosJson);
        addTearDown(vm.dispose);

        await tester.pumpWidget(
          MaterialApp(home: VideosScreen(viewModel: vm)),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('View related offers'), findsOneWidget);
      }
    });

    testWidgets('handles Follow, Share, Comment validation and Related offers', (
      tester,
    ) async {
      final vm = VideosViewModel(loadJsonString: loadRealVideosJson);
      addTearDown(vm.dispose);

      await tester.pumpWidget(
        MaterialApp(home: VideosScreen(viewModel: vm)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('video_follow_button')));
      await tester.pumpAndSettle();
      expect(find.text('Following'), findsNWidgets(2));

      await tester.tap(find.byKey(const Key('video_share_button')));
      await tester.pumpAndSettle();
      expect(vm.state.earnedPoints, 10);

      await tester.tap(find.byKey(const Key('video_comment_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('video_comment_post_button')));
      await tester.pump();
      expect(
        find.text('Please enter at least 2 characters.'),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const Key('video_comment_input_field')),
        'Worth buying!',
      );
      await tester.tap(find.byKey(const Key('video_comment_post_button')));
      await tester.pumpAndSettle();
      expect(find.text('Worth buying!'), findsOneWidget);
    });
  });

  group('SplashViewModel unit tests', () {
    test('starts in loading state and completes after splash duration', () async {
      final vm = SplashViewModel(
        duration: const Duration(milliseconds: 50),
      );
      addTearDown(vm.dispose);

      expect(vm.state.status, SplashStatus.loading);
      expect(vm.state.hasNavigated, isFalse);

      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(vm.state.status, SplashStatus.completed);

      vm.markNavigated();
      expect(vm.state.hasNavigated, isTrue);
    });
  });

  group('SplashScreen UI and responsiveness', () {
    testWidgets('renders BillReel branding and spinner on mobile screens', (
      tester,
    ) async {
      for (final size in const [Size(320, 568), Size(430, 932)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final vm = SplashViewModel(autoStart: false);
        addTearDown(vm.dispose);

        await tester.pumpWidget(
          MaterialApp(home: SplashScreen(viewModel: vm)),
        );
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(find.text('BillReel'), findsOneWidget);
        expect(find.text('Shop • Upload • Watch • Earn'), findsOneWidget);
        expect(find.byKey(const Key('splash_loading_indicator')), findsOneWidget);
      }
    });

    testWidgets('MyApp shows SplashScreen then OnboardingScreen then LoginScreen', (
      tester,
    ) async {
      await tester.pumpWidget(const MyApp());
      await tester.pump();

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.text('BillReel'), findsOneWidget);
      expect(find.text('Shop • Upload • Watch • Earn'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 2200));
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(
        find.text('Earn Rewards\nfrom Your Daily Shopping'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('onboarding_skip_button')));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Continue with mobile number'), findsOneWidget);
    });
  });

  group('OnboardingViewModel unit tests', () {
    test('rejects empty pages list', () {
      expect(
        () => OnboardingViewModel(pages: const <OnboardingPageData>[]),
        throwsArgumentError,
      );
    });

    test('paginates through 4 slides, validates bounds, and supports skip', () {
      final vm = OnboardingViewModel();
      addTearDown(vm.dispose);

      expect(vm.state.totalPages, 4);
      expect(vm.state.currentIndex, 0);
      expect(vm.state.primaryButtonLabel, 'Next');
      expect(vm.state.shouldNavigateToLogin, isFalse);

      vm.onPageChanged(-1);
      vm.onPageChanged(99);
      expect(vm.state.currentIndex, 0);

      vm.nextPage();
      vm.nextPage();
      vm.nextPage();
      expect(vm.state.currentIndex, 3);
      expect(vm.state.isLastPage, isTrue);
      expect(vm.state.primaryButtonLabel, 'Get Started');

      vm.nextPage();
      expect(vm.state.shouldNavigateToLogin, isTrue);

      vm.markNavigated();
      expect(vm.state.hasNavigated, isTrue);

      final skipVm = OnboardingViewModel();
      addTearDown(skipVm.dispose);
      skipVm.skip();
      expect(skipVm.state.shouldNavigateToLogin, isTrue);
    });
  });

  group('OnboardingScreen UI and responsiveness', () {
    testWidgets('renders BillReel onboarding cleanly on small and large screens', (
      tester,
    ) async {
      for (final size in const [Size(320, 568), Size(430, 932)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('BillReel'), findsOneWidget);
        expect(
          find.text('Earn Rewards\nfrom Your Daily Shopping'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('onboarding_dots_indicator')), findsOneWidget);
        expect(find.text('Skip'), findsOneWidget);
        expect(find.text('Next'), findsOneWidget);
      }
    });

    testWidgets('advances via Next button and navigates to LoginScreen on Get Started', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
      await tester.pumpAndSettle();

      for (int step = 0; step < 3; step++) {
        await tester.tap(find.byKey(const Key('onboarding_next_button')));
        await tester.pumpAndSettle();
      }

      expect(find.text('Redeem Coupons\n& Win Top Gifts'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);

      await tester.tap(find.byKey(const Key('onboarding_next_button')));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });

  group('BillUploadViewModel JSON parsing & validation', () {
    Future<String> loadRealBillUploadJson() async =>
        File('assets/data/bill_upload_demo.json').readAsStringSync();

    test('validates JSON schema and enforces category & bill rules', () async {
      final invalidVm = BillUploadViewModel(
        loadJsonString: () async => '{"invalid": true}',
      );
      addTearDown(invalidVm.dispose);
      await Future<void>.delayed(Duration.zero);
      expect(
        invalidVm.state.errorMessage,
        'Missing required bill upload fields.',
      );

      String pickedPath = '/tmp/bill_receipt.jpg';
      final vm = BillUploadViewModel(
        loadJsonString: loadRealBillUploadJson,
        pickImagePath: (source) async =>
            source == ImageSource.gallery ? pickedPath : '/tmp/camera_bill.jpg',
      );
      addTearDown(vm.dispose);
      await Future<void>.delayed(Duration.zero);

      expect(vm.state.quotaUsed, 7);
      expect(vm.state.quotaLimit, 10);
      expect(vm.state.selectedCategory, 'Grocery');
      expect(vm.state.detectedBill.formattedAmount, '₹1,240');

      vm.selectCategory('Clothing');
      expect(
        vm.state.errorMessage,
        contains('Clothing monthly limit (2/2) is full'),
      );
      expect(await vm.submitBill(), isNull);

      vm.selectCategory('Grocery');
      await vm.pickBillFromGallery();
      expect(vm.state.detectedBill.imagePath, '/tmp/bill_receipt.jpg');

      vm.updateDetectedDetails(amount: 0, billDate: '28 Nov 2026', itemsFound: 5);
      expect(vm.validateForSubmission(), 'Detected bill amount must be greater than ₹0.');

      vm.updateDetectedDetails(amount: 1240, billDate: '28 Nov 2026', itemsFound: 12);
      final result = await vm.submitBill();
      expect(result, isNotNull);
      expect(result!.pointsEarned, 20);
      expect(vm.state.quotaUsed, 8);
      expect(vm.state.activeCategoryQuota?.isFull, isTrue);
    });
  });

  group('BillUploadScreen UI, navigation & responsiveness', () {
    Future<String> loadRealBillUploadJson() async =>
        File('assets/data/bill_upload_demo.json').readAsStringSync();

    testWidgets('renders all elements cleanly on small and large screens', (
      tester,
    ) async {
      for (final size in const [Size(320, 568), Size(430, 932)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final vm = BillUploadViewModel(loadJsonString: loadRealBillUploadJson);
        addTearDown(vm.dispose);

        await tester.pumpWidget(MaterialApp(home: BillUploadScreen(viewModel: vm)));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Upload a bill'), findsOneWidget);
        expect(find.text('BillReel'), findsOneWidget);
        expect(find.text('7 of 10 used'), findsOneWidget);
        expect(find.text('Grocery 1/2'), findsOneWidget);
        expect(find.text('Electronics 0/2'), findsOneWidget);
        expect(find.text('Clothing 2/2 full'), findsOneWidget);
        expect(find.text('Scan OK'), findsOneWidget);
        expect(find.text('₹1,240'), findsOneWidget);
        expect(find.text('28 Nov 2026'), findsOneWidget);
        expect(find.text('12'), findsOneWidget);
        expect(find.text('Submit bill'), findsOneWidget);
        expect(find.text('+20 pts'), findsOneWidget);
      }
    });

    testWidgets('validates full category, picks photo, and submits from Dashboard FAB', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav_center_upload_fab')));
      await tester.pumpAndSettle();

      expect(find.byType(BillUploadScreen), findsOneWidget);

      await tester.tap(find.byKey(const Key('bill_upload_category_chip_Clothing')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('bill_upload_error_banner')), findsOneWidget);

      await tester.tap(find.byKey(const Key('bill_upload_category_chip_Electronics')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('bill_upload_error_banner')), findsNothing);

      await tester.tap(find.byKey(const Key('bill_upload_submit_button')));
      await tester.pumpAndSettle();

      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.text('8 / 10'), findsOneWidget);
      expect(find.text('270 pts'), findsOneWidget);
    });

    testWidgets('blocks bill upload option and shows error after 10 bills on Dashboard and BillUploadScreen', (
      tester,
    ) async {
      final dashVm = DashboardViewModel();
      addTearDown(dashVm.dispose);
      for (int i = 0; i < 3; i++) {
        dashVm.submitBillUpload(storeName: 'Store $i', amountText: '500');
      }
      expect(dashVm.state.billsUploaded, 10);

      await tester.pumpWidget(
        MaterialApp(home: DashboardScreen(viewModel: dashVm)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('dashboard_upload_button')), findsNothing);
      expect(find.byKey(const Key('dashboard_bill_limit_error')), findsOneWidget);
      expect(
        find.text(
          'Monthly limit of 10 bills reached. Cannot upload more bills.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('nav_center_upload_fab')));
      await tester.pumpAndSettle();
      expect(find.byType(BillUploadScreen), findsNothing);
      expect(
        find.text(
          'Monthly limit of 10 bills reached. Cannot upload more bills.',
        ),
        findsNWidgets(2),
      );

      final fullUploadVm = BillUploadViewModel(
        loadJsonString: loadRealBillUploadJson,
        initialQuotaUsed: 10,
      );
      addTearDown(fullUploadVm.dispose);

      await tester.pumpWidget(
        MaterialApp(home: BillUploadScreen(viewModel: fullUploadVm)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('bill_upload_error_banner')), findsOneWidget);
      expect(
        find.text(
          'Monthly limit reached (10 of 10 used). You cannot upload more than 10 bills this month.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Monthly limit reached (10/10)'),
        findsOneWidget,
      );
      final submitBtn = tester.widget<ElevatedButton>(
        find.byKey(const Key('bill_upload_submit_button')),
      );
      expect(submitBtn.onPressed, isNull);
    });
  });
}
