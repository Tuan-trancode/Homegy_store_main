abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const registerCode = '/register/code';
  static const registerDetails = '/register/details';
  static const forgotPassword = '/forgot-password';
  static const forgotPasswordCode = '/forgot-password/code';
  static const forgotPasswordDetails = '/forgot-password/details';
  static const activate = '/activate';
  static const activateDetails = '/activate/details';
  static const welcome = '/welcome';
  static const applications = '/applications';
  static const newApplication = '/applications/new';
  static const invitations = '/invitations';
  static const home = '/home';
  static const products = '/products';
  static const members = '/members';
  static const inviteMember = '/members/invite';
  static const dealers = '/dealers';
  static const account = '/account';
  static const roles = '/account/roles';
  static const newRole = '/account/roles/new';

  static String product(String productId) =>
      '$products/${Uri.encodeComponent(productId)}';

  static String dealer(String dealerId) =>
      '$dealers/${Uri.encodeComponent(dealerId)}';
}
