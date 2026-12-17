import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:styva_app/core/router/app_router.dart';
import 'package:styva_app/models/user_model.dart';
import 'package:styva_app/providers/auth_provider.dart';

void main() {
  final user = UserModel(
    id: 1,
    fullName: 'Jane Doe',
    email: 'jane@example.com',
    createdAt: DateTime(2026, 1, 1),
  );

  const unauthenticated = AuthState.unauthenticated();
  final authenticated = AuthState.authenticated(user);
  const loading = AuthState.loading();

  group('resolveAuthRedirect - unauthenticated', () {
    for (final location in [
      AppRoutes.wishlist,
      AppRoutes.cart,
      AppRoutes.checkout,
      AppRoutes.profile,
    ]) {
      test('redirects $location to /login and remembers destination', () {
        final redirect = resolveAuthRedirect(
          authState: unauthenticated,
          location: location,
        );
        expect(
          redirect,
          '${AppRoutes.login}?from=${Uri.encodeComponent(location)}',
        );
      });
    }

    for (final location in [
      AppRoutes.splash,
      AppRoutes.home,
      AppRoutes.discover,
      '/product/1',
    ]) {
      test('allows public $location', () {
        final redirect = resolveAuthRedirect(
          authState: unauthenticated,
          location: location,
        );
        expect(redirect, location == AppRoutes.splash ? AppRoutes.home : null);
      });
    }

    test('allows /login', () {
      final redirect = resolveAuthRedirect(
        authState: unauthenticated,
        location: AppRoutes.login,
      );
      expect(redirect, isNull);
    });

    test('allows /register', () {
      final redirect = resolveAuthRedirect(
        authState: unauthenticated,
        location: AppRoutes.register,
      );
      expect(redirect, isNull);
    });

    test('returns to a protected page after sign in', () {
      final redirect = resolveAuthRedirect(
        authState: authenticated,
        location: AppRoutes.login,
        from: AppRoutes.cart,
      );
      expect(redirect, AppRoutes.cart);
    });

    test('rejects an external return destination', () {
      final redirect = resolveAuthRedirect(
        authState: authenticated,
        location: AppRoutes.login,
        from: '//outside.example',
      );
      expect(redirect, AppRoutes.home);
    });
  });

  group('resolveAuthRedirect - authenticated', () {
    test('redirects splash to /home', () {
      final redirect = resolveAuthRedirect(
        authState: authenticated,
        location: AppRoutes.splash,
      );
      expect(redirect, AppRoutes.home);
    });

    test('redirects /login to /home', () {
      final redirect = resolveAuthRedirect(
        authState: authenticated,
        location: AppRoutes.login,
      );
      expect(redirect, AppRoutes.home);
    });

    test('redirects /register to /home', () {
      final redirect = resolveAuthRedirect(
        authState: authenticated,
        location: AppRoutes.register,
      );
      expect(redirect, AppRoutes.home);
    });

    for (final location in [
      AppRoutes.home,
      AppRoutes.discover,
      AppRoutes.wishlist,
      AppRoutes.cart,
      AppRoutes.checkout,
      AppRoutes.profile,
    ]) {
      test('allows $location', () {
        final redirect = resolveAuthRedirect(
          authState: authenticated,
          location: location,
        );
        expect(redirect, isNull);
      });
    }

    test('allows a resolved product detail path', () {
      final redirect = resolveAuthRedirect(
        authState: authenticated,
        location: '/product/1',
      );
      expect(redirect, isNull);
    });
  });

  group('resolveAuthRedirect - loading', () {
    test(
      'does not redirect away from splash while the auth check is in flight',
      () {
        final redirect = resolveAuthRedirect(
          authState: loading,
          location: AppRoutes.splash,
        );
        expect(redirect, isNull);
      },
    );

    test(
      'does not redirect a protected route while the auth check is in flight',
      () {
        final redirect = resolveAuthRedirect(
          authState: loading,
          location: AppRoutes.home,
        );
        expect(redirect, isNull);
      },
    );
  });

  group('resolveAuthRedirect - no redirect loops', () {
    test('every redirect target resolves to null on the next evaluation', () {
      // Guests can remain on the login page.
      final loginRedirect = resolveAuthRedirect(
        authState: unauthenticated,
        location: AppRoutes.login,
      );
      expect(loginRedirect, isNull);

      // Authenticated always converges on /home.
      final homeRedirect = resolveAuthRedirect(
        authState: authenticated,
        location: AppRoutes.home,
      );
      expect(homeRedirect, isNull);
    });

    test(
      'logging out from a protected route redirects to /login, which itself is stable',
      () {
        final afterLogout = resolveAuthRedirect(
          authState: unauthenticated,
          location: AppRoutes.profile,
        );
        expect(
          afterLogout,
          '${AppRoutes.login}?from=${Uri.encodeComponent(AppRoutes.profile)}',
        );

        final stable = resolveAuthRedirect(
          authState: unauthenticated,
          location: AppRoutes.login,
        );
        expect(stable, isNull);
      },
    );
  });

  group('authStatusChanges', () {
    test('emits only when the kind of auth state changes', () async {
      final updatedUser = user.copyWith(
        fullName: 'Jane Updated',
        phone: '0123456789',
      );
      final states = Stream<AuthState>.fromIterable([
        loading,
        authenticated,
        AuthState.authenticated(updatedUser), // profile update: same status
        unauthenticated,
      ]);

      expect(await authStatusChanges(states).toList(), [
        loading.runtimeType,
        authenticated.runtimeType,
        unauthenticated.runtimeType,
      ]);
    });

    testWidgets('a profile update does not undo a pop on a pushed page', (
      tester,
    ) async {
      final controller = StreamController<AuthState>();
      addTearDown(controller.close);
      final router = GoRouter(
        initialLocation: '/profile',
        refreshListenable: GoRouterRefreshStream(
          authStatusChanges(controller.stream),
        ),
        routes: [
          GoRoute(path: '/profile', builder: (_, __) => const Text('account')),
          GoRoute(
            path: '/profile/edit',
            builder:
                (context, __) => TextButton(
                  onPressed: () {
                    // What EditProfileNotifier does on success: update the user,
                    // then the page pops itself.
                    controller.add(
                      AuthState.authenticated(
                        user.copyWith(fullName: 'Jane Updated'),
                      ),
                    );
                    context.pop();
                  },
                  child: const Text('save'),
                ),
          ),
        ],
      );
      controller.add(authenticated);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      router.push('/profile/edit');
      await tester.pumpAndSettle();

      await tester.tap(find.text('save'));
      await tester.pumpAndSettle();

      expect(find.text('account'), findsOneWidget);
      expect(find.text('save'), findsNothing);
    });
  });
}
