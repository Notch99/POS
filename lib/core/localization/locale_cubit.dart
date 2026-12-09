import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../notifications/notification_service.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(const Locale('en')) {
    NotificationService.instance.isArabic = false;
  }

  bool get isArabic => state.languageCode == 'ar';

  void toggleLanguage() {
    final nextIsArabic = !isArabic;
    NotificationService.instance.isArabic = nextIsArabic;
    emit(nextIsArabic ? const Locale('ar') : const Locale('en'));
  }
}

class AppStrings {
  final bool isAr;
  const AppStrings(this.isAr);

  static AppStrings of(BuildContext context) {
    return AppStrings(context.watch<LocaleCubit>().isArabic);
  }

  // Brand
  String get brandName => isAr ? 'أتيليه روست' : 'Atelier Roast';
  String get branchName => isAr ? 'فرع وسط البلد' : 'Downtown Roastery';
  String get branchShort => isAr ? 'وسط البلد' : 'Downtown';

  // Currency (Egyptian Pound)
  String get currencyUnit => isAr ? 'ج.م' : 'EGP';
  String currency(num amount, {int decimals = 2}) =>
      '${amount.toStringAsFixed(decimals)} $currencyUnit';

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
  String get confirmingOrder =>
      isAr ? 'جاري تأكيد الطلب...' : 'Confirming Order...';
  String get orderFailedRetry => isAr
      ? 'تعذر إرسال الطلب بسبب ضعف الشبكة، حاول مرة أخرى.'
      : 'Could not send order due to weak connection. Please retry.';

  // Orders Screen & Notifications
  String get noActiveOrders =>
      isAr ? 'لا توجد طلبات نشطة' : 'No active orders';
  String get noActiveOrdersSub => isAr
      ? 'اطلب من القائمة لمتابعة التحضير لحظياً.'
      : 'Place an order from your cart to track live preparation.';
  String get orderConfirmed => isAr ? 'تم تأكيد الطلب!' : 'Order Confirmed!';
  String get orderReadyHeadline =>
      isAr ? 'طلبك جاهز للاستلام!' : 'Order is Ready!';
  String orderSentThankYou(String firstName) => isAr
      ? 'شكراً لك يا $firstName. تم إرسال طلبك\nبكل حب إلى فريق الباريستا.'
      : 'Thank you, $firstName. Your order has been\nlovingly sent to our baristas.';
  String orderReadySubtitle(String firstName) => isAr
      ? 'أهلاً $firstName! طلبك خلص وجاهز للاستلام من الكاشير.'
      : 'Great news, $firstName! Your order is ready at the pickup counter.';
  String get pickupCode => isAr ? 'كود الاستلام' : 'PICKUP CODE';
  String get scanAtCashier =>
      isAr ? 'اعرض هذا الـ QR للكاشير للمسح' : 'Show QR to cashier to scan';
  String get readyInMins =>
      isAr ? 'جاهز خلال 8–10 دقائق تقريباً' : 'Ready in approx. 8–10 mins';
  String get counterLine => isAr
      ? 'فرع وسط البلد • كاونتر الباريستا 1'
      : 'Downtown Roastery • Barista Counter 1';
  String get livePreparation => isAr ? 'متابعة التحضير' : 'Live Preparation';
  String get inProgress => isAr ? 'قيد التحضير' : 'In Progress';
  String get orderReceived => isAr ? 'تم استلام الطلب' : 'Order Received';
  String get sentToQueue =>
      isAr ? 'تم الإرسال لطابور التحضير' : 'Sent to roastery queue';
  String get preparingBrew =>
      isAr ? 'جاري تحضير الطلب' : 'Preparing Brew & Warm Pastry';
  String get baristaPreparingSub => isAr
      ? 'يقوم الباريستا بتحضير القهوة وتجهيز طلبك'
      : 'Barista is pulling espresso & preparing your items';
  String get originBadge => isAr
      ? 'خلطة إثيوبية مختارة من المحمصة'
      : 'Single-origin Ethiopian Yirgacheffe profile';
  String get readyForPickup => isAr ? 'جاهز للاستلام' : 'Ready for Pickup';
  String listenForOrder(String code) =>
      isAr ? 'كاونتر 1 • استلم برقم $code' : 'Counter 1 • Listen for $code';
  String get nowLabel => isAr ? 'الآن' : 'Now';
  String get orderSummary => isAr ? 'ملخص الطلب' : 'Order Summary';
  String orderSummaryWithCount(int count) =>
      isAr ? '$orderSummary ($count منتجات)' : '$orderSummary ($count items)';
  String get directions => isAr ? 'الاتجاهات' : 'Directions';
  String get addPass => isAr ? 'إضافة بطاقة' : 'Add Pass';
  String get cancelOrder =>
      isAr ? 'تحتاج لتعديل؟ إلغاء الطلب' : 'Need to modify? Cancel order';
  String get enableNotificationsPrompt => isAr
      ? 'فعّل الإشعارات ليصلك تنبيه فور جاهزية طلبك'
      : 'Enable notifications to get alerted when your order is ready';
  String get enableNotificationsBtn => isAr ? 'تفعيل' : 'Allow';
  String get notificationsEnabledMsg => isAr
      ? 'تم تفعيل إشعارات جاهزية الطلبات بنجاح'
      : 'Order ready notifications enabled';
  String get notificationsDeniedMsg => isAr
      ? 'يرجى تفعيل الإشعارات من إعدادات الجهاز لاستلام تنبيه عند انتهاء الطلب'
      : 'Please enable notifications in device settings to get order-ready alerts';

  // Staff Passkey & Login
  String get baristaPasskey => isAr ? 'دخول الموظفين' : 'Barista Passkey';
  String get rosteredStaff =>
      isAr ? 'طاقم العمل اليوم' : 'ROSTERED STAFF TODAY';
  String get onDuty => isAr ? 'في الخدمة' : 'On Duty';
  String onDutyCount(int count) => isAr ? '$count في الخدمة' : '$count On Duty';
  String get enterPin =>
      isAr ? 'أدخل الرقم السري (4 أرقام)' : 'Enter 4-Digit PIN';
  String pinPromptFor(String name) => isAr
      ? '$name • أدخل الرقم السري (4 أرقام)'
      : '$name • Enter 4-Digit PIN';
  String get clockIn => isAr ? 'تسجيل حضور للوردية' : 'Clock-in for active shift';
  String get synced => isAr ? 'متزامن' : 'Synced';
  String get openTill =>
      isAr ? 'فتح الكاشير ولوحة الطلبات' : 'Open Till & Order Matrix';
  String failedToLoadStaff(String msg) =>
      isAr ? 'فشل تحميل بيانات الموظفين: $msg' : 'Failed to load staff: $msg';
  String get pos01 => isAr ? 'نقطة 01' : 'POS 01';
  String get changeStation => isAr ? 'تغيير المحطة' : 'Change Station';
  String get atelierPosHeader =>
      isAr ? 'نقطة بيع أتيليه روست' : 'ATELIER ROAST POS';
  String get morningShift => isAr
      ? 'الوردية الصباحية • 07:00 ص – 03:30 م'
      : 'Morning Shift • 07:00 AM – 03:30 PM';
  String get staffFallback => isAr ? 'موظف' : 'Staff';
  String levelShort(int level) => isAr ? 'م.$level' : 'Lv.$level';
  String get incorrectPin =>
      isAr ? 'الرقم السري غير صحيح. حاول مرة أخرى.' : 'Incorrect PIN. Please try again.';
  String get offlineMode => isAr ? 'وضع عدم الاتصال' : 'Offline Mode';
  String get managerPasscode => isAr ? 'رمز المدير' : 'Manager Passcode';
  String get smartBadgeTitle =>
      isAr ? 'بطاقة الباريستا الذكية' : 'Barista Smart Badge';
  String get smartBadgeSub => isAr
      ? 'مرّر بطاقة RFID أو الخاتم أمام الكاميرا'
      : 'Hold RFID ring or tag over camera';
  String get kdsFooter => isAr
      ? 'شاشة المطبخ (KDS) والمحمصة متصلة • الوردية #402'
      : 'Kitchen Display System (KDS) & Roastery sync online • Shift #402';

  // Staff POS Dashboard
  String get terminal => isAr ? 'الرئيسية' : 'Terminal';
  String get queue => isAr ? 'الطلبات' : 'Queue';
  String get stock => isAr ? 'المخزون' : 'Stock';
  String get reports => isAr ? 'التقارير' : 'Reports';
  String get staffTeam => isAr ? 'الموظفين' : 'Staff';
  String get manageStaffTitle => isAr ? 'فريق العمل والصلاحيات' : 'Team & Staff Access';
  String get addStaffBtn => isAr ? 'إضافة موظف' : 'Add Staff';
  String get posTerminalLiveSync =>
      isAr ? 'نقطة البيع 01 • مزامنة حية' : 'POS TERMINAL 01 • Live Sync';
  String get optimal => isAr ? 'ممتاز' : 'Optimal';
  String get quickTerminalActions =>
      isAr ? 'إجراءات سريعة' : 'QUICK TERMINAL ACTIONS';
  String get newOrderAction => isAr ? '+ طلب جديد' : '+ New Order';
  String get scanQrAction => isAr ? 'مسح QR' : 'Scan QR';
  String get stockAction => isAr ? 'المخزون' : "86'd Stock";
  String get reportsAction => isAr ? 'التقارير' : 'Reports';
  String get liveMetricsTitle =>
      isAr ? 'الإحصائيات المباشرة وحجم العمل' : 'LIVE METRICS & STATION VOLUME';
  String get totalOrders => isAr ? 'إجمالي الطلبات' : 'Total Orders';
  String grossRevenue(double gross) => isAr
      ? '+${currency(gross)} إجمالي'
      : '+${currency(gross)} gross';
  String get pendingQueue => isAr ? 'في الانتظار' : 'Pending Queue';
  String get awaitingAcceptance =>
      isAr ? 'بانتظار القبول' : 'Awaiting acceptance';
  String get inPrep => isAr ? 'قيد التحضير' : 'In Preparation';
  String get espressoOvenQueue =>
      isAr ? 'طابور التحضير والفرن' : 'Espresso & oven queue';
  String get fulfilled => isAr ? 'مكتمل' : 'Fulfilled';
  String get readyForPickupSub => isAr ? 'جاهز للاستلام' : 'Ready for pickup';
  String get recentActivity =>
      isAr ? 'أحدث الطلبات' : 'RECENT RUSH ACTIVITY';
  String viewAllCount(int count) =>
      isAr ? 'عرض الكل ($count)' : 'View All ($count)';
  String get noLiveOrdersYet => isAr
      ? 'لا توجد طلبات مباشرة بعد. قم بإنشاء طلب من القائمة ليظهر هنا فوراً!'
      : 'No live orders in Supabase yet. Place an order from the Menu to see it here in real time!';
  String ticketLabel(String code) => isAr ? 'تذكرة $code' : 'Ticket $code';
  String itemsAndCustomer(int count, String customer) =>
      isAr ? '$count منتجات • $customer' : '$count items • $customer';

  // Live Order Queue
  String get liveOrderQueue => isAr ? 'طابور الطلبات الحي' : 'Live Order Queue';
  String totalOrdersSynced(int count) => isAr
      ? 'إجمالي $count طلب متزامن مع Supabase'
      : '$count total orders synced with Supabase';
  String get live => isAr ? 'مباشر' : 'Live';
  String get newOrders => isAr ? 'جديد' : 'New Orders';
  String get preparing => isAr ? 'قيد التحضير' : 'Preparing';
  String get noOrdersInQueue =>
      isAr ? 'لا توجد طلبات في هذا الطابور' : 'No orders in this queue';
  String orderCodeLabel(String code) => isAr ? 'طلب $code' : 'Order $code';
  String get acceptOrder => isAr ? 'قبول الطلب' : 'Accept Order';
  String get decline => isAr ? 'رفض' : 'Decline';
  String get markAsReady => isAr ? 'تحديد كجاهز' : 'Mark as Ready';
  String orderReadyToast(String code) =>
      isAr ? '$code → جاهز • تم إرسال إشعار للزبون' : '$code → Ready • Customer notified';

  // Order Expedite
  String get orderNotFoundOrDone =>
      isAr ? 'الطلب غير موجود أو تم إكماله.' : 'Order not found or completed.';
  String get orderExpedite => isAr ? 'تجهيز وتسليم الطلب' : 'Order Expedite';
  String get liveExpediteStation =>
      isAr ? 'محطة التجهيز المباشر' : 'LIVE EXPEDITE STATION';
  String get posTerminalSynced =>
      isAr ? 'نقطة البيع 01 • متزامن' : 'POS Terminal 01 • Synced';
  String get pickupBadge => isAr ? 'استلام' : 'Pickup';
  String minsElapsed(int mins) =>
      isAr ? 'مضى $mins د' : '$mins min elapsed';
  String get mobileAppPickup => isAr
      ? 'استلام عبر التطبيق • فرع وسط البلد'
      : 'Mobile App Pickup • Downtown Roastery';
  String get preparationStatus =>
      isAr ? 'حالة التحضير' : 'PREPARATION STATUS';
  String get receivedLabel => isAr ? 'تم الاستلام' : 'Received';
  String get kitchenFulfillment =>
      isAr ? 'تفاصيل تحضير المطبخ' : 'Kitchen Fulfillment';
  String itemsComplete(int done, int totalCount) =>
      isAr ? 'اكتمل $done من $totalCount' : '$done of $totalCount Complete';
  String customerNote(String note) =>
      isAr ? 'ملاحظة العميل: "$note"' : 'Customer Note: "$note"';
  String get paymentSummary => isAr ? 'ملخص الدفع' : 'Payment Summary';
  String get settledVerified => isAr ? 'مدفوع ومؤكد' : 'Settled & Verified';
  String get tender => isAr ? 'وسيلة الدفع' : 'Tender';
  String get taxLabel => isAr ? 'الضريبة' : 'Tax';
  String get totalPaid => isAr ? 'الإجمالي المدفوع' : 'Total Paid';
  String get alreadyReadyForPickup =>
      isAr ? 'الطلب جاهز للاستلام بالفعل' : 'Already Ready for Pickup';
  String get markAsReadyForPickup =>
      isAr ? 'تحديد كجاهز للاستلام' : 'Mark as Ready for Pickup';

  // Menu & Stock
  String get menuStock => isAr ? 'القائمة والمخزون' : "Menu & 86'd Stock";
  String get stockSyncSubtitle => isAr
      ? 'محطة الباريستا #1 • مزامنة فورية مع Supabase'
      : 'Barista Station #1 • Synced in real-time with Supabase';
  String get searchDrinksPastries =>
      isAr ? 'ابحث عن المشروبات، المخبوزات...' : 'Search drinks, pastries...';
  String allItemsCount(int count) =>
      isAr ? 'كل المنتجات ($count)' : 'All Items ($count)';
  String outItemsCount(int count) =>
      isAr ? 'غير متوفر ($count)' : "86'd / Out ($count)";
  String get inStockDot => isAr ? '• متوفر' : '• In Stock';
  String get outStockDot => isAr ? '• غير متوفر' : "• 86'd / Out";
  String get addNewProduct => isAr ? 'إضافة منتج جديد' : 'Add New Product';

  // Add New Product
  String get discard => isAr ? 'تجاهل' : 'Discard';
  String get enterProductTitleAlert => isAr
      ? 'من فضلك أدخل اسم المنتج للعرض'
      : 'Please enter a Product Display Title';
  String productPublishedMsg(String name) =>
      isAr ? 'تم نشر $name في قائمة Supabase!' : '$name published to Supabase Menu!';
  String productDraftMsg(String name) =>
      isAr ? 'تم حفظ $name كمسودة.' : '$name saved as draft.';
  String errorSavingProduct(String err) =>
      isAr ? 'حدث خطأ أثناء حفظ المنتج: $err' : 'Error saving product: $err';
  String get productVisuals => isAr ? 'صور المنتج' : 'Product Visuals';
  String get primaryLabel => isAr ? 'أساسية' : 'Primary';
  String get productVisualsSub => isAr
      ? 'صورة العرض لشاشة الكاشير وتطبيق العملاء.'
      : 'Display photo for POS screen & customer app.';
  String get imageUrlLabel => isAr ? 'رابط الصورة' : 'Image URL';
  String get essentialProductData =>
      isAr ? 'البيانات الأساسية للمنتج' : 'Essential Product Data';
  String get productDisplayTitle =>
      isAr ? 'اسم المنتج للعرض' : 'Product Display Title';
  String get productTitleHint => isAr
      ? 'مثال: قهوة جواتيمالا مختصة'
      : 'e.g. Guatemala Huehuetenango Single Origin';
  String get tastingNotesStory =>
      isAr ? 'وصف النكهات والقصة' : 'Tasting Notes & Story';
  String charsCount(int len) => isAr ? '$len/160 حرف' : '$len/160 chars';
  String get tastingNotesHint => isAr
      ? 'شوكولاتة بالحليب، برتقال مسكّر، وبندق محمص...'
      : 'Milk chocolate, candied orange peel, and toasted hazelnut...';
  String get skuIdentifier => isAr ? 'رمز المنتج (SKU)' : 'SKU Identifier';
  String get barcodeEan => isAr ? 'الباركود / EAN' : 'Barcode / EAN';
  String get roasterySpecs =>
      isAr ? 'مواصفات المحمصة والمنشأ' : 'Roastery Terroir & Specs';
  String get originRegion => isAr ? 'المنشأ والمنطقة' : 'Origin & Region';
  String get farmElevation => isAr ? 'ارتفاع المزرعة' : 'Farm Elevation';
  String get processMethod => isAr ? 'طريقة المعالجة' : 'Process Method';
  String get targetRoastLevel =>
      isAr ? 'درجة التحميص المطلوبة' : 'Target Roast Level';
  String get pricingMargins => isAr ? 'التسعير وهوامش الربح' : 'Pricing & Margins';
  String get retailBasePrice =>
      isAr ? 'سعر البيع الأساسي (ج.م)' : 'Retail Base Price (EGP)';
  String get unitCost => isAr ? 'تكلفة الوحدة' : 'Unit Cost (COGS)';
  String get applyProductTaxLabel =>
      isAr ? 'تطبيق ضريبة على المنتج' : 'Apply Product Tax';
  String get taxRatePercentLabel =>
      isAr ? 'نسبة الضريبة (%)' : 'Tax Rate (%)';
  String taxRateBadge(double rate) =>
      isAr ? 'ضريبة ${rate.toStringAsFixed(rate % 1 == 0 ? 0 : 1)}%' : 'Tax ${rate.toStringAsFixed(rate % 1 == 0 ? 0 : 1)}%';
  String get grossProfitUnit =>
      isAr ? 'صافي الربح / للوحدة' : 'Gross Profit / Unit';
  String perUnitPrice(double profit) => isAr
      ? '${currency(profit)} للوحدة'
      : '${currency(profit)} per unit';
  String marginPercent(double margin) => isAr
      ? 'هامش ${margin.toStringAsFixed(1)}%'
      : '${margin.toStringAsFixed(1)}% Margin';
  String get modifierGroups => isAr ? 'مجموعات الإضافات' : 'Modifier Groups';
  String get addGroup => isAr ? 'إضافة مجموعة' : 'Add Group';
  String get modifierGroupsDesc => isAr
      ? 'حدد الخيارات التي يراها العميل عند طلب هذا المنتج (اتركها فارغة إن لم توجد).'
      : 'Define the options customers see when ordering this product (leave empty if none).';
  String get presetCupSize => isAr ? '+ حجم الكوب' : '+ Cup Size';
  String get presetMilkBase => isAr ? '+ نوع الحليب' : '+ Milk Base';
  String get presetBagWeight => isAr ? '+ وزن العبوة' : '+ Bag Weight';
  String get addModifierGroupTitle =>
      isAr ? 'إضافة مجموعة خيارات' : 'Add Modifier Group';
  String get groupNameLabel => isAr
      ? 'اسم المجموعة (مثال: حجم الكوب، الطحن)'
      : 'Group Name (e.g. Cup Size, Grind)';
  String get optionLabel => isAr ? 'خيار' : 'Option';
  String get cancel => isAr ? 'إلغاء' : 'Cancel';
  String get saveGroup => isAr ? 'حفظ المجموعة' : 'Save Group';
  String get inventoryChannels =>
      isAr ? 'المخزون وقنوات البيع' : 'Inventory & Channels';
  String get automatedTracking =>
      isAr ? 'تتبع المخزون تلقائياً' : 'Automated Inventory Tracking';
  String get automatedTrackingSub => isAr
      ? 'خصم الكمية تلقائياً عند إتمام البيع'
      : 'Deduct stock automatically upon order sale';
  String get currentInStock => isAr ? 'الكمية المتاحة حالياً' : 'Current In-Stock';
  String get lowStockAlert =>
      isAr ? 'تنبيه انخفاض المخزون' : 'Low Stock Alert';
  String get availOnPos => isAr
      ? 'متاح على نقطة البيع (الكاشير)'
      : 'Available on POS Register Terminal';
  String get availOnMobile => isAr
      ? 'متاح للطلب عبر تطبيق العملاء'
      : 'Available on Patron Mobile Ordering';
  String get markFeatured => isAr
      ? 'تمييز كعرض خاص لفرع وسط البلد'
      : 'Mark as Downtown Feature Special';
  String get saveDraft => isAr ? 'حفظ كمسودة' : 'Save Draft';
  String get publishToMenu => isAr ? 'نشر في القائمة' : 'Publish to Menu';
  String get publishing => isAr ? 'جاري النشر...' : 'Publishing...';

  // Sales Reports & Advanced Revenue Analytics
  String get salesReports =>
      isAr ? 'تقارير الإيرادات والأرباح' : 'Revenue & Profit Analytics';
  String get salesReportsMultiline =>
      isAr ? 'تحليل الإيرادات\nوصافي الأرباح' : 'Revenue & Profit\nAnalytics';
  String get liveCloudSyncOrders => isAr
      ? 'مزامنة سحابية فورية • إيرادات وتكاليف وأرباح حقيقية'
      : 'Live Cloud Sync • Real-time revenue, COGS & profit';
  String get totalGrossSales =>
      isAr ? 'إجمالي الإيرادات' : 'Gross Revenue';
  String get liveRevenue => isAr ? 'شامل الضريبة' : 'Including tax';
  String get orderCountLabel => isAr ? 'عدد الطلبات' : 'Total Orders';
  String avgPerOrder(double avg) => isAr
      ? 'متوسط ${currency(avg)} / طلب'
      : 'Avg. ${currency(avg)} / order';
  String get topSellersToday =>
      isAr ? 'الأكثر مبيعاً' : 'Top Sellers';
  String get noOrdersPlacedYet =>
      isAr ? 'لا توجد طلبات مسجلة بعد.' : 'No orders placed yet.';
  String soldCount(int qty) => isAr ? 'تم بيع $qty' : '$qty sold';

  // Period Filters & Financial Metrics
  String get periodToday => isAr ? 'اليوم' : 'Today';
  String get period7Days => isAr ? '7 أيام' : '7 Days';
  String get period30Days => isAr ? '30 يوم' : '30 Days';
  String get periodAll => isAr ? 'الكل' : 'All Time';
  String get netProfitLabel => isAr ? 'صافي الربح' : 'Net Profit';
  String profitMarginBadge(double pct) => isAr
      ? 'هامش ربح ${pct.toStringAsFixed(1)}%'
      : '${pct.toStringAsFixed(1)}% Margin';
  String get netSalesPreTax => isAr ? 'صافي المبيعات' : 'Net Sales';
  String get collectedTaxLabel => isAr ? 'الضرائب المحصلة' : 'Tax Collected';
  String get totalCogsLabel => isAr ? 'التكلفة (COGS)' : 'Total Cost (COGS)';
  String get discountsGivenLabel => isAr ? 'الخصومات' : 'Discounts';
  String get fulfilledSalesLabel => isAr ? 'مبيعات مكتملة' : 'Fulfilled Sales';
  String get activePipelineLabel => isAr ? 'قيد التحضير' : 'In Progress';
  String get unitsSoldLabel => isAr ? 'القطع المباعة' : 'Units Sold';
  String avgItemsPerOrder(double avg) => isAr
      ? '${avg.toStringAsFixed(1)} قطعة / طلب'
      : '${avg.toStringAsFixed(1)} items / order';
  String vsPreviousPeriod(double pct) => isAr
      ? '${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(1)}% عن الفترة السابقة'
      : '${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(1)}% vs prior period';
  String get revenueTrendTitle =>
      isAr ? 'مخطط الإيرادات الزمني' : 'Revenue Trend';
  String get hourlyBreakdownSub => isAr
      ? 'توزيع المبيعات على فترات اليوم'
      : 'Sales distribution across hours today';
  String get dailyBreakdownSub => isAr
      ? 'حركة الإيرادات اليومية خلال الفترة'
      : 'Daily revenue across selected period';
  String peakPeriodBadge(String label) =>
      isAr ? 'الذروة: $label' : 'Peak: $label';
  String get categoryRevenueTitle =>
      isAr ? 'الإيرادات حسب التصنيف' : 'Revenue by Category';
  String get channelsAndPaymentsTitle =>
      isAr ? 'قنوات البيع وطرق الدفع' : 'Sales Channels & Payments';
  String get mobileAppOrders =>
      isAr ? 'تطبيق الموبايل (العملاء)' : 'Mobile App Orders';
  String get posCounterOrders =>
      isAr ? 'الكاشير المباشر (POS)' : 'POS Counter Walk-in';
  String ordersCountShort(int c) => isAr ? '$c طلب' : '$c orders';
  String get productProfitabilityTitle =>
      isAr ? 'ربحية وأداء المنتجات التفصيلي' : 'Product Profitability & Margin';
  String profitAmountShort(double p) => isAr
      ? 'صافي +${currency(p)}'
      : 'Net +${currency(p)}';
  String costAmountShort(double c) => isAr
      ? 'تكلفة ${currency(c)}'
      : 'COGS ${currency(c)}';
  String get recentTransactionsTitle =>
      isAr ? 'سجل الفواتير والمعاملات المالية' : 'Financial Transactions Ledger';
  String get noTransactionsInPeriod => isAr
      ? 'لا توجد معاملات مالية مسجلة في هذه الفترة.'
      : 'No financial transactions in this period.';
  String get appChannelShort => isAr ? 'تطبيق' : 'App';
  String get posChannelShort => isAr ? 'كاشير' : 'POS';

  // Advanced Stock & Inventory Tracking
  String get inventoryTab => isAr ? 'إدارة المخزون' : 'Inventory';
  String get stockLogsTab => isAr ? 'سجل الحركات' : 'Stock Log';
  String get totalStockUnits => isAr ? 'إجمالي الوحدات' : 'Total Units';
  String activeSkusSub(int count) =>
      isAr ? '$count صنف مسجل' : '$count tracked SKUs';
  String get stockRetailValue =>
      isAr ? 'قيمة المخزون (بيع)' : 'Retail Stock Value';
  String stockCostValueSub(double cost) => isAr
      ? 'بالتكلفة: ${currency(cost, decimals: 0)}'
      : 'At cost: ${currency(cost, decimals: 0)}';
  String get lowStockTitle => isAr ? 'منخفض المخزون' : 'Low Stock';
  String get needsRestockSub =>
      isAr ? 'يحتاج توريد قريباً' : 'Needs restock soon';
  String get outOfStockTitle => isAr ? 'نفد المخزون' : 'Out of Stock';
  String get hiddenFromMenuSub =>
      isAr ? 'موقوف من القائمة' : 'Paused on menu';
  String lowItemsCount(int count) =>
      isAr ? 'منخفض ($count)' : 'Low ($count)';
  String healthyItemsCount(int count) =>
      isAr ? 'متوفر ($count)' : 'Healthy ($count)';
  String unitsLeftLabel(int qty) =>
      isAr ? '$qty وحدة متبقية' : '$qty units left';
  String onlyLeftBadge(int qty) =>
      isAr ? 'متبقي $qty فقط' : 'Only $qty left';
  String alertThresholdLabel(int min) =>
      isAr ? 'تنبيه ≤ $min' : 'Alert ≤ $min';
  String unitCostInline(double cost) => isAr
      ? 'تكلفة: ${currency(cost)}'
      : 'Cost: ${currency(cost)}';
  String unitMarginInline(double pct) => isAr
      ? 'هامش ${pct.toStringAsFixed(0)}%'
      : '${pct.toStringAsFixed(0)}% margin';
  String get restockEditBtn => isAr ? 'توريد / ضبط' : 'Restock / Edit';
  String manageStockTitle(String name) =>
      isAr ? 'إدارة مخزون: $name' : 'Manage Stock: $name';
  String get quickRestockSection =>
      isAr ? 'توريد سريع (+ إضافة للمخزون)' : 'Quick Restock (+ Add Units)';
  String get recordWasteSection =>
      isAr ? 'تسجيل هالك / تالف (- خصم)' : 'Record Waste / Spoilage (- Deduct)';
  String get exactCountSection =>
      isAr ? 'تحديث الجرد الفعلي والأسعار' : 'Exact Stock Count & Unit Economics';
  String get stockNoteHint => isAr
      ? 'ملاحظة أو سبب التعديل (مثال: توريد صباحي)...'
      : 'Note or reason (e.g. Morning delivery)...';
  String get saveChanges => isAr ? 'حفظ التعديلات' : 'Save Changes';
  String stockUpdatedToast(String name, int qty) => isAr
      ? 'تم تحديث مخزون $name إلى $qty وحدة'
      : '$name updated to $qty units in stock';
  String get noStockLogsYet => isAr
      ? 'لا توجد حركات مخزون بعد. ستظهر عمليات البيع والتوريد والهالك هنا لحظياً.'
      : 'No stock movements yet. Sales deductions, restocks & waste logs appear here live.';
  String stockBalanceAfter(int qty) =>
      isAr ? 'الرصيد: $qty وحدة' : 'Balance: $qty units';
  String maxStockReachedMsg(int stock) => isAr
      ? 'الكمية المتبقية في المخزون $stock فقط'
      : 'Only $stock units available in stock';
  String stockAlertBanner(int outCount, int lowCount) {
    if (isAr) {
      if (outCount > 0 && lowCount > 0) {
        return 'تنبيه مخزون: $outCount أصناف نفدت و $lowCount أوشكت على النفاد';
      } else if (outCount > 0) {
        return 'تنبيه مخزون: $outCount أصناف نفدت من المخزون';
      }
      return 'تنبيه مخزون: $lowCount أصناف منخفضة المخزون تحتاج تزويد';
    } else {
      if (outCount > 0 && lowCount > 0) {
        return 'Stock Alert: $outCount out of stock & $lowCount running low';
      } else if (outCount > 0) {
        return 'Stock Alert: $outCount items out of stock';
      }
      return 'Stock Alert: $lowCount items running low on stock';
    }
  }

  String stockLogTypeLabel(String type) {
    switch (type) {
      case 'sale':
        return isAr ? 'خصم مبيعات طلب' : 'Order Sale Deduction';
      case 'restock':
        return isAr ? 'توريد مخزون جديد' : 'Stock Replenishment';
      case 'waste':
        return isAr ? 'تسجيل هالك / تالف' : 'Waste / Spoilage';
      case 'cancel_restore':
        return isAr ? 'استرجاع طلب ملغي' : 'Cancelled Order Restore';
      default:
        return isAr ? 'تعديل جرد يدوي' : 'Manual Stock Count';
    }
  }

  // Staff New Order
  String get posRegisterNewOrder =>
      isAr ? 'إنشاء طلب جديد (POS)' : 'POS Register • New Order';
  String get customerNameHint => isAr ? 'اسم العميل' : 'Customer name';
  String get walkInGuestDefault => isAr ? 'عميل مباشر' : 'Walk-in Guest';
  String get cashShort => isAr ? 'كاش' : 'Cash';
  String get cardShort => isAr ? 'بطاقة' : 'Card';
  String itemsCountLabel(int count) =>
      isAr ? '$count منتجات' : '$count items';
  String get sending => isAr ? 'جاري الإرسال...' : 'Sending...';
  String get placePosOrder => isAr ? 'تأكيد وإرسال الطلب' : 'Place POS Order';
  String get posOrderSentToast => isAr
      ? 'تم إنشاء الطلب وإرساله للمطبخ!'
      : 'POS Order created & sent to kitchen!';

  // QR Scanner
  String get scanOrderCode => isAr ? 'بحث / مسح كود الطلب' : 'Scan / Find Order';
  String orderNotFoundWithCode(String code) =>
      isAr ? 'لم يتم العثور على الطلب: $code' : 'Order not found: $code';
  String get enterOrderCode => isAr ? 'أدخل كود الطلب' : 'Enter Order Code';
  String get orderCodeHint =>
      isAr ? 'مثال: #A-248 أو 248' : 'e.g. #A-248 or 248';
  String get openLabel => isAr ? 'فتح' : 'Open';
  String get orderNotFound => isAr ? 'الطلب غير موجود' : 'Order not found';
  String get pointCameraQr => isAr
      ? 'وجّه الكاميرا نحو QR Code الخاص بالطلب'
      : 'Point camera at the customer order QR code';

  // Translation helpers for stored English values
  String statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'new':
        return isAr ? 'جديد' : 'NEW';
      case 'preparing':
        return isAr ? 'قيد التحضير' : 'PREPARING';
      case 'ready':
        return isAr ? 'جاهز' : 'READY';
      default:
        return status.toUpperCase();
    }
  }

  String queueStatusBadge(String status) {
    switch (status.toLowerCase()) {
      case 'new':
        return isAr ? '• الآن' : '• Just Now';
      case 'preparing':
        return isAr ? '• جاري التحضير' : '• Brewing';
      case 'ready':
        return isAr ? '• جاهز' : '• Ready';
      default:
        return status;
    }
  }

  String translateStation(String station) {
    if (!isAr) return station;
    switch (station) {
      case 'Main Espresso Bar':
        return 'بار الإسبريسو الرئيسي';
      case 'Roastery Counter 2':
        return 'كاونتر المحمصة 2';
      case 'Pastry & Pickup':
        return 'المخبوزات والاستلام';
      default:
        return station;
    }
  }

  String translateCategory(String category) {
    if (!isAr) return category;
    switch (category) {
      case 'All':
        return 'الكل';
      case 'Coffee':
        return 'قهوة';
      case 'Hot Drinks':
        return 'مشروبات ساخنة';
      case 'Cold Drinks':
        return 'مشروبات باردة';
      case 'Pastries':
        return 'مخبوزات';
      default:
        return category;
    }
  }

  String translatePaymentMethod(String method) {
    if (!isAr) return method;
    final lower = method.toLowerCase();
    if (lower.contains('card')) return creditCard;
    if (lower.contains('cash')) return cashAtCounter;
    return method;
  }

  String translateStaffRole(String role) {
    if (!isAr) return role;
    switch (role) {
      case 'Lead Barista':
        return 'كبير الباريستا';
      case 'Brew Bar':
        return 'بار التحضير';
      case 'Pastry':
        return 'المخبوزات';
      case 'Manager':
        return 'مدير';
      default:
        return role;
    }
  }

  String translateProcess(String process) {
    if (!isAr) return process;
    switch (process) {
      case 'Washed':
        return 'مغسولة';
      case 'Natural':
        return 'طبيعية (مجففة)';
      case 'Honey':
        return 'عسلية';
      case 'Anaerobic':
        return 'لاهوائية';
      default:
        return process;
    }
  }

  String translateRoast(String roast) {
    if (!isAr) return roast;
    switch (roast) {
      case 'Light':
        return 'فاتح';
      case 'Med-Light':
        return 'فاتح متوسط';
      case 'Medium':
        return 'متوسط';
      case 'Med-Dark':
        return 'داكن متوسط';
      default:
        return roast;
    }
  }

  String translateOption(String value) {
    if (!isAr) return value;
    switch (value) {
      case 'Regular':
        return 'عادي';
      case 'Standard':
        return 'قياسي';
      case 'Oat Milk':
        return 'حليب الشوفان';
      case 'Whole Milk':
        return 'حليب كامل الدسم';
      case 'Almond Milk':
        return 'حليب اللوز';
      case 'House Blend':
        return 'مزيج المحمصة';
      case 'No Syrup':
        return 'بدون سيرب';
      case 'Hot':
        return 'ساخن';
      case 'Iced':
        return 'مثلج';
      case 'Walk-in Guest':
        return 'عميل مباشر';
      case 'POS Counter Order':
        return 'طلب كاشير';
      default:
        return value;
    }
  }
}
