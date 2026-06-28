import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/haptic_util.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../../data/models/order.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  int _step = 0; // 0=shipping, 1=payment, 2=review
  bool _processing = false;

  // Shipping fields
  final _name = TextEditingController(text: 'Alex Eriksen');
  final _email = TextEditingController(text: 'alex@example.com');
  final _phone = TextEditingController(text: '+1 555 012 3456');
  final _address = TextEditingController(text: '14 Elm Street');
  final _city = TextEditingController(text: 'Brooklyn');
  final _state = TextEditingController(text: 'NY');
  final _zip = TextEditingController(text: '11201');

  // Payment fields
  final _cardNumber = TextEditingController(text: '4242 4242 4242 4242');
  final _cardName = TextEditingController(text: 'Alex Eriksen');
  final _expiry = TextEditingController(text: '12/27');
  final _cvv = TextEditingController(text: '123');

  String _shippingMethod = 'standard';

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _address, _city, _state, _zip, _cardNumber, _cardName, _expiry, _cvv]) {
      c.dispose();
    }
    super.dispose();
  }

  void _placeOrder() async {
    HapticUtil.medium();
    setState(() => _processing = true);
    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;

    final cartItems = ref.read(cartProvider);
    final total = ref.read(cartTotalProvider);
    final shipping = _shippingMethod == 'express' ? 14.90 : (total >= 150 ? 0.0 : 9.90);

    final order = Order(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      items: cartItems,
      subtotal: total,
      shipping: shipping,
      total: total + shipping,
      status: OrderStatus.confirmed,
      placedAt: DateTime.now(),
      shippingAddress: '${_address.text}, ${_city.text}, ${_state.text} ${_zip.text}',
    );

    ref.read(orderProvider.notifier).addOrder(order);
    ref.read(cartProvider.notifier).clear();

    if (mounted) {
      setState(() => _processing = false);
      context.go('/confirmation', extra: order);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);
    final shipping = _shippingMethod == 'express' ? 14.90 : (total >= 150 ? 0.0 : 9.90);
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Step indicator
            _StepIndicator(currentStep: _step),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.pagePadding),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _step == 0
                      ? _ShippingStep(
                          key: const ValueKey('shipping'),
                          name: _name,
                          email: _email,
                          phone: _phone,
                          address: _address,
                          city: _city,
                          state: _state,
                          zip: _zip,
                          shippingMethod: _shippingMethod,
                          onShippingChanged: (v) => setState(() => _shippingMethod = v),
                        )
                      : _step == 1
                          ? _PaymentStep(
                              key: const ValueKey('payment'),
                              cardNumber: _cardNumber,
                              cardName: _cardName,
                              expiry: _expiry,
                              cvv: _cvv,
                            )
                          : _ReviewStep(
                              key: const ValueKey('review'),
                              name: _name.text,
                              address: '${_address.text}, ${_city.text}, ${_state.text} ${_zip.text}',
                              items: cartItems,
                              subtotal: total,
                              shipping: shipping,
                              total: total + shipping,
                              shippingMethod: _shippingMethod,
                            ),
                ),
              ),
            ),
            // Bottom action
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(top: BorderSide(color: colors.outlineVariant)),
              ),
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pagePadding,
                AppSpacing.md,
                AppSpacing.pagePadding,
                MediaQuery.of(context).padding.bottom + AppSpacing.md,
              ),
              child: Column(
                children: [
                  if (_step == 2) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total', style: context.textTheme.bodyMedium),
                        Text(
                          (total + shipping).priceFormatted,
                          style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  ElevatedButton(
                    onPressed: _processing
                        ? null
                        : () {
                            if (_step < 2) {
                              HapticUtil.light();
                              setState(() => _step++);
                            } else {
                              _placeOrder();
                            }
                          },
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
                    child: _processing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(_step == 2 ? 'Place Order' : 'Continue'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step Indicator
// ---------------------------------------------------------------------------

class _StepIndicator extends StatelessWidget {
  final int currentStep;

  const _StepIndicator({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const steps = ['Shipping', 'Payment', 'Review'];

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pagePadding,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (i) {
          if (i.isOdd) {
            return Expanded(
              child: Container(
                height: 1,
                color: i ~/ 2 < currentStep ? colors.primary : colors.outlineVariant,
              ),
            );
          }
          final stepIndex = i ~/ 2;
          final done = stepIndex < currentStep;
          final active = stepIndex == currentStep;
          return Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done || active ? colors.primary : Colors.transparent,
                  border: Border.all(
                    color: done || active ? colors.primary : colors.outline,
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: done
                      ? Icon(Icons.check_rounded, size: 14, color: colors.onPrimary)
                      : Text(
                          '${stepIndex + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: active ? colors.onPrimary : colors.onSurfaceVariant,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                steps[stepIndex],
                style: context.textTheme.labelSmall?.copyWith(
                  color: active || done ? colors.primary : colors.onSurfaceVariant,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shipping Step
// ---------------------------------------------------------------------------

class _ShippingStep extends StatelessWidget {
  final TextEditingController name, email, phone, address, city, state, zip;
  final String shippingMethod;
  final ValueChanged<String> onShippingChanged;

  const _ShippingStep({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    required this.state,
    required this.zip,
    required this.shippingMethod,
    required this.onShippingChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Contact information', style: context.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.md),
        _Field(controller: name, label: 'Full name', keyboardType: TextInputType.name),
        const SizedBox(height: AppSpacing.md),
        _Field(controller: email, label: 'Email', keyboardType: TextInputType.emailAddress),
        const SizedBox(height: AppSpacing.md),
        _Field(controller: phone, label: 'Phone (optional)', keyboardType: TextInputType.phone),
        const SizedBox(height: AppSpacing.xxl),
        Text('Delivery address', style: context.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.md),
        _Field(controller: address, label: 'Street address'),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(flex: 3, child: _Field(controller: city, label: 'City')),
            const SizedBox(width: AppSpacing.md),
            Expanded(flex: 2, child: _Field(controller: state, label: 'State')),
            const SizedBox(width: AppSpacing.md),
            Expanded(flex: 2, child: _Field(controller: zip, label: 'ZIP', keyboardType: TextInputType.number)),
          ],
        ),
        const SizedBox(height: AppSpacing.xxl),
        Text('Shipping method', style: context.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.md),
        _ShippingOption(
          label: 'Standard shipping',
          sublabel: '5-7 business days',
          price: 'Free over \$150',
          value: 'standard',
          groupValue: shippingMethod,
          onChanged: onShippingChanged,
        ),
        const SizedBox(height: AppSpacing.sm),
        _ShippingOption(
          label: 'Express shipping',
          sublabel: '1-2 business days',
          price: '\$14.90',
          value: 'express',
          groupValue: shippingMethod,
          onChanged: onShippingChanged,
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

class _ShippingOption extends StatelessWidget {
  final String label, sublabel, price, value, groupValue;
  final ValueChanged<String> onChanged;

  const _ShippingOption({
    required this.label,
    required this.sublabel,
    required this.price,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    final colors = context.colors;

    return GestureDetector(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? colors.primary : colors.outline,
            width: selected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              size: 20,
              color: selected ? colors.primary : colors.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
                  Text(sublabel, style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                ],
              ),
            ),
            Text(price, style: context.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Payment Step
// ---------------------------------------------------------------------------

class _PaymentStep extends StatelessWidget {
  final TextEditingController cardNumber, cardName, expiry, cvv;

  const _PaymentStep({
    super.key,
    required this.cardNumber,
    required this.cardName,
    required this.expiry,
    required this.cvv,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Card preview
        Container(
          height: 180,
          width: double.infinity,
          decoration: BoxDecoration(
            color: context.colors.primary,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'AURA',
                    style: TextStyle(
                      color: context.colors.onPrimary.withValues(alpha: 0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 4,
                    ),
                  ),
                  Icon(Icons.credit_card_rounded, color: context.colors.onPrimary, size: 28),
                ],
              ),
              const Spacer(),
              Text(
                cardNumber.text.isEmpty ? '•••• •••• •••• ••••' : cardNumber.text,
                style: TextStyle(
                  color: context.colors.onPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Text(
                    cardName.text.isEmpty ? 'CARDHOLDER NAME' : cardName.text.toUpperCase(),
                    style: TextStyle(
                      color: context.colors.onPrimary.withValues(alpha: 0.8),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    expiry.text.isEmpty ? 'MM/YY' : expiry.text,
                    style: TextStyle(
                      color: context.colors.onPrimary.withValues(alpha: 0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        Text('Card details', style: context.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.md),
        _Field(
          controller: cardNumber,
          label: 'Card number',
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, _CardNumberFormatter()],
        ),
        const SizedBox(height: AppSpacing.md),
        _Field(controller: cardName, label: 'Name on card', keyboardType: TextInputType.name),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _Field(
                controller: expiry,
                label: 'Expiry (MM/YY)',
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _Field(
                controller: cvv,
                label: 'CVV',
                keyboardType: TextInputType.number,
                obscureText: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            Icon(Icons.lock_outline_rounded, size: 14, color: context.colors.onSurfaceVariant),
            const SizedBox(width: 6),
            Text(
              'This is a demo app. No real payment is processed.',
              style: context.textTheme.labelSmall?.copyWith(color: context.colors.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue next) {
    final text = next.text.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (var i = 0; i < text.length && i < 16; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(text[i]);
    }
    final string = buffer.toString();
    return next.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}

// ---------------------------------------------------------------------------
// Review Step
// ---------------------------------------------------------------------------

class _ReviewStep extends StatelessWidget {
  final String name, address;
  final List items;
  final double subtotal, shipping, total;
  final String shippingMethod;

  const _ReviewStep({
    super.key,
    required this.name,
    required this.address,
    required this.items,
    required this.subtotal,
    required this.shipping,
    required this.total,
    required this.shippingMethod,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ReviewSection(
          title: 'Deliver to',
          content: '$name\n$address',
        ),
        const SizedBox(height: AppSpacing.base),
        _ReviewSection(
          title: 'Shipping method',
          content: shippingMethod == 'express' ? 'Express (1-2 days)' : 'Standard (5-7 days)',
        ),
        const SizedBox(height: AppSpacing.base),
        _ReviewSection(
          title: 'Payment',
          content: 'Visa ending in 4242',
        ),
        const SizedBox(height: AppSpacing.xl),
        Text('Order summary', style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Subtotal (${items.length} items)', style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
                  Text(subtotal.priceFormatted, style: textTheme.bodyMedium),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Shipping', style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
                  Text(shipping == 0 ? 'Free' : shipping.priceFormatted, style: textTheme.bodyMedium),
                ],
              ),
              Divider(color: colors.outline, height: AppSpacing.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total', style: textTheme.titleSmall),
                  Text(total.priceFormatted, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

class _ReviewSection extends StatelessWidget {
  final String title, content;

  const _ReviewSection({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                Text(content, style: context.textTheme.bodyMedium),
              ],
            ),
          ),
          Icon(Icons.check_circle_outline_rounded, size: 18, color: const Color(0xFF2D6A4F)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared field
// ---------------------------------------------------------------------------

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;

  const _Field({
    required this.controller,
    required this.label,
    this.keyboardType,
    this.inputFormatters,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      obscureText: obscureText,
      style: context.textTheme.bodyMedium,
      decoration: InputDecoration(labelText: label),
    );
  }
}
