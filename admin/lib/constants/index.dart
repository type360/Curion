class GlobalConstants {
  static const String APP_NAME = 'Curion Admin';
  static const String DEFAULT_BASE_URL = 'http://改成你自己的服务器IP:9001';
  static const int TIMEOUT = 15;
  static const String TOKEN_KEY = 'curion_admin_token';
  static const String USER_ID_KEY = 'curion_admin_user_id';
  static const String BASE_URL_KEY = 'curion_admin_base_url';
  static const String DEMO_KEY = 'curion_admin_demo';
  static const String CURRENT_TAB_KEY = 'curion_admin_current_tab';
  static const String DEMO_PHONE = '13333333333';
  static const String DEMO_PASSWORD = '13333333333';

  static String baseUrl = DEFAULT_BASE_URL;
}

class HttpConstants {
  static const String login = '/admin/user/login';
  static const String logout = '/admin/user/logout';
  static const String adminUserInfo = '/admin/user/getUserInfo';
  static const String userList = '/admin/user/userList';
  static const String freezeUser = '/admin/user/freeze';
  static const String unfreezeUser = '/admin/user/unfreeze';

  static const String collectionList = '/admin/collection/collectionList';
  static const String createCollection = '/admin/collection/createCollection';
  static const String removeCollection = '/admin/collection/removeCollection';
  static const String modifyInventory = '/admin/collection/modifyInventory';
  static const String modifyPrice = '/admin/collection/modifyPrice';
  static const String airDrop = '/admin/collection/airDrop';
  static const String airDropList = '/admin/collection/airDropList';
  static const String uploadCollection = '/admin/collection/uploadCollection';

  static const String blindBoxList = '/admin/box/blindBoxList';
  static const String createBlindBox = '/admin/box/createBlindBox';
  static const String uploadBlindBox = '/admin/box/uploadBlindBox';
}
