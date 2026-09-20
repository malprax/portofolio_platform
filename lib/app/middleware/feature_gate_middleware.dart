import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FeatureGateMiddleware extends GetMiddleware {
  final bool isProRequired;
  FeatureGateMiddleware({this.isProRequired = true});

  @override
  RouteSettings? redirect(String? route) {
    bool isProUser = false;
    if (isProRequired && !isProUser) {
      return const RouteSettings(name: '/payment');
    }
    return null;
  }
}
