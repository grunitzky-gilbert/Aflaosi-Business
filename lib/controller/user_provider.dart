// Inside a provider class (e.g., UserProvider or StoreProvider)
import 'package:flutter/material.dart';
import 'package:business/models/user_merchart.dart';


class userProvider with ChangeNotifier {
  merchant_model? _currentUser;
  merchant_model? get currentUser => _currentUser;

  void updateUser(merchant_model newUser) {
    _currentUser = newUser;
    notifyListeners(); // This instantly triggers the HomePage to redraw with the new user data
  }
}