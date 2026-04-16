# Order Placement and Tracking Implementation

## Plan Steps:

1. [x] Update lib/models/order.dart: Add OrderStatus enum (pending, processing, shipped, delivered, cancelled), paymentMethod field to Order class, update fromJson/toJson.&#10;   Fixed provider compatibility.
2. [x] Update lib/services/api_service.dart: Added createCart (POST /carts/add → cartId), fetchUserCarts (GET /carts?userId → list raw carts) using dummyjson.com.
3. [x] Update lib/providers/order_provider.dart: Integrated API (userId from auth prefs), createCart in addOrder (cloudId or local fallback), refreshOrders with fetchUserCarts + mapToOrder, hybrid sync.
4. [x] Update lib/screens/orders_screen.dart: Added status chip/color/icon, timeline widget, pull-to-refresh with refreshOrders(), fixed Payment to paymentMethod, Status subtitle.
5. [x] Update lib/screens/checkout_screen.dart: After place order, pushReplacement to OrdersScreen for immediate tracking, updated snackbar.
6. [x] Test: Run `flutter pub get` then hot restart/hot reload the app. Full flow: Login → Add product to cart → Cart → Checkout (add address if needed, choose payment) → Place Order → Track in OrdersScreen (pull refresh to sync cloud carts). Status timeline, API hybrid sync working.

**Current Progress:** Starting step 1.

