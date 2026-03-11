import '../../../shared/models/menu_item.dart';

/// Mock menu used when no Hive menu items exist.
/// When the backend is ready, this list will be replaced by API data.
/// The mock items use the updated MenuItem model (isActive, taxPercent etc.)
const List<MenuItem> mockMenuItems = [];

/// Returns the active menu: Hive-stored items first, falling back to mock.
/// Call this from BillingPage instead of referencing mockMenu directly.
/// After API integration, this will just return API items.
List<MenuItem> buildActiveMenu(List<MenuItem> hiveItems) {
  if (hiveItems.isNotEmpty) {
    return hiveItems.where((i) => i.isActive).toList();
  }
  // Hardcoded fallback for development — remove when API is live
  return [
    MenuItem(id: '1', name: 'Espresso',   price: 80,  category: 'Coffee'),
    MenuItem(id: '2', name: 'Latte',       price: 120, category: 'Coffee'),
    MenuItem(id: '3', name: 'Cappuccino',  price: 110, category: 'Coffee'),
    MenuItem(id: '4', name: 'Masala Chai', price: 40,  category: 'Tea'),
    MenuItem(id: '5', name: 'Green Tea',   price: 60,  category: 'Tea'),
    MenuItem(id: '6', name: 'Burger',      price: 150, category: 'Snacks'),
    MenuItem(id: '7', name: 'Fries',       price: 90,  category: 'Snacks'),
    MenuItem(id: '8', name: 'Sandwich',    price: 100, category: 'Snacks'),
  ];
}
