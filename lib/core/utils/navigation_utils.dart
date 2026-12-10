import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/navigation_provider.dart';

class NavigationUtils {
  static void safePop(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Provider.of<NavigationProvider>(context, listen: false).setIndex(0);
    }
  }
}
