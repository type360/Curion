class GlobalConstants {
  static const String APP_NAME = 'Curion';
  static const String DEFAULT_BASE_URL = 'http://改成你自己的服务器IP:8081';
  static const int TIMEOUT = 15;
  static const String TOKEN_KEY = 'curion_client_token';
  static const String USER_ID_KEY = 'curion_client_user_id';
  static const String BASE_URL_KEY = 'curion_client_base_url';
  static const String DEMO_KEY = 'curion_client_demo';
  static const String DEMO_CAPTCHA = '8888';

  /// 运行期生效的基础地址，由 TokenManager 从本地存储恢复
  static String baseUrl = DEFAULT_BASE_URL;
}

class HttpConstants {
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String sendCaptcha = '/auth/sendCaptcha';
  static const String logout = '/auth/logout';

  static const String collectionList = '/collection/collectionList';
  static const String collectionInfo = '/collection/collectionInfo';
  static const String heldCollectionList = '/collection/heldCollectionList';
  static const String heldCollectionCount = '/collection/heldCollectionCount';
  static const String heldCollectionInfo = '/collection/heldCollectionInfo';
  static const String destroyCollection = '/collection/destroy';
  static const String transferCollection = '/collection/transfer';

  static const String normalBuy = '/trade/normalBuy';
  static const String buyToken = '/token/get';
  static const String book = '/trade/book';
  static const String pay = '/trade/pay';
  static const String cancelOrder = '/trade/cancel';
  static const String claimAirDrop = '/trade/claimAirDrop';

  static const String orderList = '/order/orderList';
  static const String orderDetail = '/order/orderDetail';
  static const String payStatus = '/order/getPayStatus';

  static const String getUserInfo = '/user/getUserInfo';
  static const String modifyNickName = '/user/modifyNickName';
  static const String modifyPassword = '/user/modifyPassword';
  static const String userAuth = '/user/auth';
  static const String inviteTopN = '/user/invite/getTopN';
  static const String inviteMyRank = '/user/invite/getMyRank';
  static const String inviteMyScore = '/user/invite/getMyScore';
  static const String inviteList = '/user/invite/getInviteList';

  static const String boxList = '/box/boxList';
  static const String heldBoxList = '/box/heldBoxList';
  static const String boxInfo = '/box/boxInfo';
  static const String openBlindBox = '/box/openBlindBox';
}
