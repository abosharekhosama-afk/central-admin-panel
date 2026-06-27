class TRoutes {
  static const login = "/login";
  static const register = "/register";
  static const forgetPassword = "/forgetPassword";
  static const resetPassword = "/resetPassword";
  static const verifyEmail = "/verifyEmail";
  static const successScreen = "/successScreen";

  static const profile = "/profile";
  static const notification = "/notification";
  static const dashboard = "/dashboard";
  static const financial = "/financial";
  static const wallet = "/wallet";
  static const media = "/media";
  static const merchants = '/merchants';
  static const orders = '/orders';
  static const users = '/users';
  static const products = '/products';
  static const categories = '/categories';
  static const banners = '/banners';
  static const addBanner = '/addBanner';
  static const store = '/store';
  static const addAddress = '/addAddress';
  static const addresses = '/addresses';
  static const shippingAddresses = '/shippingAddresses';
  static const addShippingAddress = '/addShippingAddress';
  static const productScreen = '/productScreen';
  static const productDetailsScreen = '/productDetailsScreen';
  static const orderTap = '/orderTap';
  static const driver = '/driver';
  static const finalDelivery = '/finalDelivery';
  static const readyStoresScreen = '/ReadyStoresScreen';
  static const refundScreen = '/RefundScreen';
  static const notificationsBankScreen = '/NotificationsBankScreen';
  static const allUsersScreen = '/AllUsersScreen';
  static const walletScreen = '/WalletScreen';
  static const adminRequestsDashboardScreen = '/AdminRequestsDashboardScreen';
  static const adminPaymentReviewScreen = '/AdminPaymentReviewScreen';
  static const shippingMatrixScreen = '/ShippingMatrixScreen';

  // قائمة العناصر التي تظهر في القائمة الجانبية (ليستخدمها الـ Observer)
  static const sidebarMenuItems = [
    dashboard,
    merchants,
    orders,
    users,
    products,
    categories,
    banners,
    wallet,
    store,
  ];
}
