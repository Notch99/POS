import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(const Locale('en'));

  bool get isArabic => state.languageCode == 'ar';

  void toggleLanguage() {
    emit(isArabic ? const Locale('en') : const Locale('ar'));
  }
}

class AppStrings {
  final bool isAr;
  const AppStrings(this.isAr);

  static AppStrings of(BuildContext context) {
    return AppStrings(context.watch<LocaleCubit>().isArabic);
  }

  // Navigation & Menu
  String get goodMorning => isAr ? 'صباح الخير،' : 'Good morning,';
  String get searchHint => isAr
      ? 'ابحث عن القهوة، المشروبات، المخبوزات...'
      : 'Search roasts, blends, pastries...';
  String get menu => isAr ? 'القائمة' : 'Menu';
  String get cart => isAr ? 'السلة' : 'Cart';
  String get orders => isAr ? 'الطلبات' : 'Orders';
  String get staffPos => isAr ? 'لوحة الموظفين' : 'Staff POS';

  // Item Customizer
  String get itemCustomizer => isAr ? 'تخصيص الطلب' : 'Item Customizer';
  String get houseFavorite => isAr ? 'الأكثر طلباً' : 'House Favorite';
  String get requiredLabel => isAr ? 'مطلوب' : 'Required';
  String get optionalLabel => isAr ? 'اختياري' : 'Optional';
  String get specialInstructions =>
      isAr ? 'ملاحظات خاصة للباريستا' : 'Special Barista Instructions';
  String get instructionsHint => isAr
      ? 'مثال: رغوة إضافية، كوب مزدوج...'
      : 'e.g. Extra hot microfoam, double-cup...';
  String get addToCart => isAr ? 'أضف للسلة' : 'Add to Cart';

  // Cart
  String get yourCart => isAr ? 'سلة المشتريات' : 'Your Cart';
  String get itemsSelected => isAr ? 'عناصر مختارة' : 'items selected';
  String get clearAll => isAr ? 'مسح الكل' : 'Clear all';
  String get emptyCart => isAr ? 'السلة فارغة' : 'Your cart is empty';
  String get emptyCartSub => isAr
      ? 'اضغط على أي منتج من القائمة لتخصيصه وإضافته.'
      : 'Tap any item from the menu to customize & add it.';
  String get subtotal => isAr ? 'المجموع الفرعي' : 'Subtotal';
  String get tax5 => isAr ? 'الضريبة (5%)' : 'Tax (5%)';
  String get total => isAr ? 'الإجمالي' : 'Total';
  String get proceedCheckout => isAr ? 'إتمام الطلب' : 'Proceed to Checkout';

  // Checkout Payment
  String get checkoutPayment => isAr ? 'إتمام الدفع' : 'Checkout Payment';
  String get payment => isAr ? 'الدفع' : 'Payment';
  String get ready => isAr ? 'جاهز' : 'Ready';
  String get details => isAr ? 'التفاصيل' : 'Details';
  String get pickupContact => isAr ? 'بيانات الاستلام' : 'Pickup Contact';
  String get edit => isAr ? 'تعديل' : 'Edit';
  String get name => isAr ? 'الاسم' : 'Name';
  String get phone => isAr ? 'الهاتف' : 'Phone';
  String get receiptTo => isAr ? 'الإيصال إلى' : 'Receipt to';
  String get paymentMethod => isAr ? 'طريقة الدفع' : 'Payment Method';
  String get encrypted => isAr ? 'مشفر وآمن' : 'Encrypted';
  String get creditCard =>
      isAr ? 'بطاقة ائتمان / خصم' : 'Credit / Debit Card';
  String get cashAtCounter => isAr ? 'الدفع عند الكاشير' : 'Cash at Counter';
  String get cashDesc => isAr
      ? 'ادفع نقداً للباريستا عند الاستلام.'
      : 'Pay cash to the barista upon pickup. Please have exact change if possible.';
  String get promoCode => isAr ? 'كود الخصم' : 'Gift or Promo Code';
  String get apply => isAr ? 'تطبيق' : 'Apply';
  String get paymentBreakdown => isAr ? 'تفاصيل الفاتورة' : 'Payment Breakdown';
  String get totalDue => isAr ? 'المطلوب دفعه' : 'Total Due';
  String get confirmAndPay => isAr ? 'تأكيد ودفع' : 'Confirm Order & Pay';

  // Orders Screen
  String get noActiveOrders =>
      isAr ? 'لا توجد طلبات نشطة' : 'No active orders';
  String get noActiveOrdersSub => isAr
      ? 'اطلب من القائمة لمتابعة التحضير لحظياً.'
      : 'Place an order from your cart to track live preparation.';
  String get orderConfirmed => isAr ? 'تم تأكيد الطلب!' : 'Order Confirmed!';
  String get pickupCode => isAr ? 'كود الاستلام' : 'PICKUP CODE';
  String get scanAtCashier =>
      isAr ? 'اعرض هذا الـ QR للكاشير للمسح' : 'Show QR to cashier to scan';
  String get readyInMins =>
      isAr ? 'جاهز خلال 8–10 دقائق تقريباً' : 'Ready in approx. 8–10 mins';
  String get livePreparation => isAr ? 'متابعة التحضير' : 'Live Preparation';
  String get inProgress => isAr ? 'قيد التحضير' : 'In Progress';
  String get orderReceived => isAr ? 'تم استلام الطلب' : 'Order Received';
  String get preparingBrew =>
      isAr ? 'جاري تحضير الطلب' : 'Preparing Brew & Warm Pastry';
  String get readyForPickup => isAr ? 'جاهز للاستلام' : 'Ready for Pickup';
  String get orderSummary => isAr ? 'ملخص الطلب' : 'Order Summary';
  String get directions => isAr ? 'الاتجاهات' : 'Directions';
  String get addPass => isAr ? 'إضافة بطاقة' : 'Add Pass';
  String get cancelOrder =>
      isAr ? 'تحتاج لتعديل؟ إلغاء الطلب' : 'Need to modify? Cancel order';

  // Staff Passkey & POS
  String get baristaPasskey => isAr ? 'دخول الموظفين' : 'Barista Passkey';
  String get rosteredStaff =>
      isAr ? 'طاقم العمل اليوم' : 'ROSTERED STAFF TODAY';
  String get onDuty => isAr ? 'في الخدمة' : 'On Duty';
  String get enterPin => isAr ? 'أدخل الرقم السري (4 أرقام)' : 'Enter 4-Digit PIN';
  String get clockIn => isAr ? 'تسجيل حضور للوردية' : 'Clock-in for active shift';
  String get synced => isAr ? 'متزامن' : 'Synced';
  String get openTill =>
      isAr ? 'فتح الكاشير ولوحة الطلبات' : 'Open Till & Order Matrix';
  String get terminal => isAr ? 'الرئيسية' : 'Terminal';
  String get queue => isAr ? 'الطلبات' : 'Queue';
  String get stock => isAr ? 'المخزون' : 'Stock';
  String get reports => isAr ? 'التقارير' : 'Reports';
  String get liveOrderQueue => isAr ? 'طابور الطلبات الحي' : 'Live Order Queue';
  String get newOrders => isAr ? 'جديد' : 'New Orders';
  String get preparing => isAr ? 'قيد التحضير' : 'Preparing';
  String get acceptOrder => isAr ? 'قبول الطلب' : 'Accept Order';
  String get decline => isAr ? 'رفض' : 'Decline';
  String get markAsReady => isAr ? 'تحديد كجاهز' : 'Mark as Ready';
  String get menuStock => isAr ? 'القائمة والمخزون' : "Menu & 86'd Stock";
  String get addNewProduct => isAr ? 'إضافة منتج جديد' : 'Add New Product';
  String get salesReports =>
      isAr ? 'تقارير المبيعات والأداء' : 'Sales & Performance Reports';
  String get totalOrders => isAr ? 'إجمالي الطلبات' : 'Total Orders';
  String get pendingQueue => isAr ? 'في الانتظار' : 'Pending Queue';
  String get inPrep => isAr ? 'قيد التحضير' : 'In Preparation';
  String get fulfilled => isAr ? 'مكتمل' : 'Fulfilled';
  String get recentActivity => isAr ? 'أحدث الطلبات' : 'RECENT RUSH ACTIVITY';
  String get scanOrderCode => isAr ? 'بحث / مسح كود الطلب' : 'Scan / Find Order';
}
