import '../viewmodels/models.dart';

class DemoData {
  static DateTime get _now => DateTime.now();

  static final AdminUser admin = AdminUser(
    userId: '36',
    nickName: '平台管理员',
    profilePhotoUrl: '',
    telephone: '13333333333',
    state: 'ACTIVE',
    certification: true,
    userRole: 'ADMIN',
    inviteCode: 'ADMIN01',
    blockChainUrl: '',
    createTime: DateTime(2024, 7, 6, 14, 13),
  );

  static final List<CollectionItem> collections = [
        CollectionItem(
          id: '10000',
          name: 'Founders Pirate',
          cover: 'assets/pic/662a-icmpfxc1911932.jpg',
          price: 1.09,
          quantity: 100,
          inventory: 99,
          saleTime: _now.subtract(const Duration(days: 2)),
          canBook: false,
          state: 'SELLING',
          detail: 'Founders Pirate 创世海盗系列',
        ),
        CollectionItem(
          id: '10001',
          name: 'Sheep',
          cover: 'assets/pic/utman4.png',
          price: 0.18,
          quantity: 100,
          inventory: 100,
          saleTime: _now.subtract(const Duration(days: 1)),
          canBook: false,
          state: 'SELLING',
          detail: 'Sheep 系列数字藏品',
        ),
        CollectionItem(
          id: '10002',
          name: 'Computers Cant Jump',
          cover: 'assets/pic/utman2.png',
          price: 11.18,
          quantity: 100,
          inventory: 96,
          saleTime: _now.subtract(const Duration(days: 1)),
          canBook: true,
          bookStartTime: _now.subtract(const Duration(days: 3)),
          bookEndTime: _now.add(const Duration(days: 1)),
          state: 'SELLING',
          detail: 'Computers Cant Jump 联名藏品',
        ),
        CollectionItem(
          id: '10003',
          name: 'Absolute Zero Block',
          cover: 'assets/pic/3A9663A83F51C53E9DF0BC710070197B.png',
          price: 123.18,
          quantity: 100,
          inventory: 98,
          saleTime: _now.subtract(const Duration(hours: 6)),
          canBook: false,
          state: 'SELLING',
          detail: 'Absolute Zero Block 极寒区块',
        ),
        CollectionItem(
          id: '10004',
          name: 'TinFun',
          cover: 'assets/pic/utman11.png',
          price: 999.99,
          quantity: 100,
          inventory: 0,
          saleTime: _now.subtract(const Duration(days: 5)),
          canBook: false,
          state: 'SOLD_OUT',
          detail: 'TinFun 高定系列',
        ),
        CollectionItem(
          id: '10005',
          name: 'The Sanctuary NFT',
          cover: 'assets/pic/E5F8BB403CF2BE82E6537EA93DA822E0.png',
          price: 11.18,
          quantity: 100,
          inventory: 99,
          saleTime: _now.add(const Duration(hours: 8)),
          canBook: true,
          bookStartTime: _now.subtract(const Duration(hours: 2)),
          bookEndTime: _now.add(const Duration(hours: 6)),
          state: 'COMING_SOON',
          detail: 'The Sanctuary 圣域系列',
        ),
        CollectionItem(
          id: '10006',
          name: 'M_Common_1064',
          cover: 'assets/pic/7DF7DF682D0F97CCAB17AAA44603BEF0.png',
          price: 32.18,
          quantity: 100,
          inventory: 99,
          saleTime: _now.add(const Duration(days: 3)),
          canBook: false,
          state: 'WAIT_FOR_SALE',
          detail: 'M_Common 系列',
        ),
        CollectionItem(
          id: '10007',
          name: '测试藏品',
          cover: 'https://t7.baidu.com/it/u=1595072465,3644073269&fm=193&f=GIF',
          price: 10,
          quantity: 100,
          inventory: 100,
          saleTime: _now.add(const Duration(days: 1)),
          canBook: false,
          state: 'NOT_FOR_SALE',
          detail: '用于联调测试的藏品',
        ),
      ];

  static final List<AdminUser> users = [
        AdminUser(
          userId: '29',
          nickName: '藏家_zH9sQA0bob1',
          profilePhotoUrl: '',
          telephone: '18000000000',
          state: 'ACTIVE',
          certification: true,
          userRole: 'CUSTOMER',
          inviteCode: 'NFT888',
          blockChainUrl: 'iaa1w57n8adlxcvgas93c5x4j36msen3uxl0jxg7mg',
          createTime: DateTime(2024, 5, 26, 12, 7),
        ),
        AdminUser(
          userId: '36',
          nickName: '平台管理员',
          profilePhotoUrl: '',
          telephone: '13333333333',
          state: 'ACTIVE',
          certification: true,
          userRole: 'ADMIN',
          inviteCode: 'ADMIN01',
          blockChainUrl: '',
          createTime: DateTime(2024, 7, 6, 14, 13),
        ),
        for (var i = 1; i <= 8; i++)
          AdminUser(
            userId: '${100 + i}',
            nickName: '藏家_${['星河', '深海', '极光', '零点', '山风', '流云', '晨雾', '晚星'][i - 1]}',
            profilePhotoUrl: '',
            telephone: '1380000000$i',
            state: i == 3 ? 'FROZEN' : (i == 5 ? 'INIT' : 'ACTIVE'),
            certification: i != 5,
            userRole: 'CUSTOMER',
            inviteCode: 'NFT${100 + i}',
            blockChainUrl: 'iaa1w57n8adlxcvgas93c5x4j36msen3uxl0jxg7${i}',
            createTime: DateTime(2024, 6, i, 10, 30),
          ),
      ];

  static final List<BlindBoxItem> blindBoxes = [
        BlindBoxItem(
          id: '22',
          name: '漫威超级英雄盲盒',
          cover: 'assets/pic/3A06E4A887BAB6B44CFD7D048F2BAC8A.jpg',
          detail: '漫威超级英雄主题盲盒，随机发放稀有藏品。',
          price: 199.9,
          quantity: 200,
          inventory: 184,
          state: 'SELLING',
          canBook: false,
        ),
        BlindBoxItem(
          id: '23',
          name: '赛博朋克城市盲盒',
          cover: 'assets/pic/7DF7DF682D0F97CCAB17AAA44603BEF0.png',
          detail: '赛博朋克城市主题盲盒，包含 5 款城市限定藏品。',
          price: 99.9,
          quantity: 100,
          inventory: 100,
          state: 'COMING_SOON',
          canBook: true,
          bookStartTime: _now,
          bookEndTime: _now.add(const Duration(days: 2)),
        ),
      ];

  static final List<AirDropRecord> airDrops = [
        AirDropRecord(
          collectionId: '10000',
          recipientUserId: '29',
          quantity: 1,
          airDropTime: DateTime(2024, 6, 18, 10, 20),
        ),
        AirDropRecord(
          collectionId: '10002',
          recipientUserId: '101',
          quantity: 2,
          airDropTime: DateTime(2024, 6, 19, 15, 42),
        ),
      ];

  static PageResult<T> page<T>(List<T> all, int currentPage, int pageSize) {
    final start = ((currentPage - 1) * pageSize).clamp(0, all.length);
    final end = (start + pageSize).clamp(0, all.length);
    return PageResult(
      list: all.sublist(start, end),
      total: all.length,
      page: currentPage,
      size: pageSize,
    );
  }

  static void addCollection(CollectionItem item) => collections.insert(0, item);

  static void removeCollection(String id) => collections.removeWhere((e) => e.id == id);

  static void updateCollection(String id, {int? inventory, int? quantity, double? price}) {
    final index = collections.indexWhere((e) => e.id == id);
    if (index < 0) return;
    final c = collections[index];
    collections[index] = CollectionItem(
      id: c.id,
      name: c.name,
      cover: c.cover,
      price: price ?? c.price,
      quantity: quantity ?? c.quantity,
      inventory: inventory ?? c.inventory,
      saleTime: c.saleTime,
      bookStartTime: c.bookStartTime,
      bookEndTime: c.bookEndTime,
      canBook: c.canBook,
      state: c.state,
      detail: c.detail,
    );
  }

  static void setUserState(String userId, String state) {
    final index = users.indexWhere((e) => e.userId == userId);
    if (index < 0) return;
    final u = users[index];
    users[index] = AdminUser(
      userId: u.userId,
      nickName: u.nickName,
      profilePhotoUrl: u.profilePhotoUrl,
      telephone: u.telephone,
      state: state,
      certification: u.certification,
      userRole: u.userRole,
      inviteCode: u.inviteCode,
      blockChainUrl: u.blockChainUrl,
      createTime: u.createTime,
    );
  }

  static void addBlindBox(BlindBoxItem item) => blindBoxes.insert(0, item);

  static void addAirDrop(AirDropRecord record) => airDrops.insert(0, record);
}
