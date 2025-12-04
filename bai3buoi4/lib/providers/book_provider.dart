import 'package:flutter/foundation.dart';

enum AvailabilityFilter { all, available, unavailable }

class BookProvider extends ChangeNotifier {
  String _search = '';
  String? _category;
  AvailabilityFilter _availability = AvailabilityFilter.all;

  String get search => _search;
  String? get category => _category;
  AvailabilityFilter get availability => _availability;

  void setSearch(String value) {
    if (value == _search) return;
    _search = value.trim();
    notifyListeners();
  }

  void setCategory(String? value) {
    if (value == _category) return;
    _category = value;
    notifyListeners();
  }

  void setAvailability(AvailabilityFilter value) {
    if (value == _availability) return;
    _availability = value;
    notifyListeners();
  }
}
