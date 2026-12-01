import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies_app/core/config/app_config_cubit.dart';
import 'package:movies_app/core/config/app_config_states.dart';
import 'package:movies_app/core/di/service_locator.dart';
import 'package:movies_app/core/routing/routes.dart';
import 'package:movies_app/features/auth/presentation/login/view/login_cubit.dart';
import 'package:movies_app/features/auth/presentation/login/view/login_page.dart';
import 'package:movies_app/features/auth/presentation/login/view/login_states.dart';
import 'package:movies_app/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:movies_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAppConfigCubit extends Mock implements AppConfigCubit {}

class _MockLoginCubit extends Mock implements LoginCubit {}

void main() {
  late _MockAppConfigCubit mockAppConfigCubit;
  late _MockLoginCubit mockLoginCubit;

  setUpAll(() {
    registerFallbackValue(LoadAppConfigAction());
  });

  setUp(() async {
    await sl.reset();
    mockAppConfigCubit = _MockAppConfigCubit();
    mockLoginCubit = _MockLoginCubit();

    when(() => mockAppConfigCubit.state).thenReturn(const AppConfigStates());
    when(
      () => mockAppConfigCubit.stream,
    ).thenAnswer((_) => const Stream<AppConfigStates>.empty());
    when(() => mockAppConfigCubit.doAction(any())).thenAnswer((_) async {});
    when(() => mockAppConfigCubit.close()).thenAnswer((_) async {});

    when(() => mockLoginCubit.state).thenReturn(const LoginState());
    when(
      () => mockLoginCubit.stream,
    ).thenAnswer((_) => const Stream<LoginState>.empty());
    when(
      () => mockLoginCubit.navigation,
    ).thenAnswer((_) => const Stream<LoginNavigationAction>.empty());
    when(() => mockLoginCubit.close()).thenAnswer((_) async {});

    sl.registerSingleton<AppConfigCubit>(mockAppConfigCubit);
    sl.registerFactory<LoginCubit>(() => mockLoginCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('App opens on LoginPage when initialRoute is login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MoviesApp(initialRoute: Routes.login));
    await tester.pump();
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('Onboarding moves forward, backward and finishes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(
        home: const OnboardingPage(),
        routes: {'/search': (_) => const Scaffold(body: Text('Search'))},
      ),
    );

    expect(find.text('Find Your Next\nFavorite Movie Here'), findsOneWidget);
    await tester.tap(find.text('Explore Now'));
    await tester.pumpAndSettle();
    expect(find.text('Discover Movies'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Find Your Next\nFavorite Movie Here'), findsOneWidget);

    await tester.tap(find.text('Explore Now'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Start Watching Now'), findsOneWidget);
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('Search'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('hasSeenOnboarding'), isTrue);
  });
}

