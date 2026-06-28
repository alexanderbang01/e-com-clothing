import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'data/models/order.dart';
import 'presentation/screens/splash/splash_screen.dart';
import 'presentation/screens/onboarding/onboarding_screen.dart';
import 'presentation/screens/main/main_shell.dart';
import 'presentation/screens/categories/category_products_screen.dart';
import 'presentation/screens/product/product_detail_screen.dart';
import 'presentation/screens/cart/cart_screen.dart';
import 'presentation/screens/checkout/checkout_screen.dart';
import 'presentation/screens/checkout/confirmation_screen.dart';
import 'presentation/screens/profile/order_history_screen.dart';
import 'presentation/screens/profile/settings_screen.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (ctx, _) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (ctx, _) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/main',
      builder: (ctx, _) => const MainShell(),
    ),
    GoRoute(
      path: '/category/:name',
      builder: (ctx, state) => CategoryProductsScreen(
        categoryName: state.pathParameters['name'] ?? 'newIn',
      ),
    ),
    GoRoute(
      path: '/product/:id',
      pageBuilder: (ctx, state) => CustomTransitionPage(
        key: state.pageKey,
        child: ProductDetailScreen(productId: state.pathParameters['id'] ?? ''),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          );
        },
      ),
    ),
    GoRoute(
      path: '/cart',
      builder: (ctx, _) => const CartScreen(),
    ),
    GoRoute(
      path: '/checkout',
      builder: (ctx, _) => const CheckoutScreen(),
    ),
    GoRoute(
      path: '/confirmation',
      builder: (ctx, state) {
        final order = state.extra as Order;
        return ConfirmationScreen(order: order);
      },
    ),
    GoRoute(
      path: '/profile/orders',
      builder: (ctx, _) => const OrderHistoryScreen(),
    ),
    GoRoute(
      path: '/profile/settings',
      builder: (ctx, _) => const SettingsScreen(),
    ),
  ],
);
