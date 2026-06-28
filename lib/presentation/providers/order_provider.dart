import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/order.dart';
import '../../data/mock/mock_data.dart';

class OrderNotifier extends Notifier<List<Order>> {
  @override
  List<Order> build() => mockOrders;

  void addOrder(Order order) {
    state = [order, ...state];
  }
}

final orderProvider = NotifierProvider<OrderNotifier, List<Order>>(OrderNotifier.new);
