import '../viewmodels/models.dart';

/// 后端未启动时用于展示完整界面与交互的演示数据
class DemoData {
  static DateTime get _now => DateTime.now();

  static final UserProfile user = UserProfile(
    userId: '29',
    nickName: '藏家_Curion',
    profilePhotoUrl: '',
    telephone: '18000000000',
    state: 'ACTIVE',
    certification: true,
    userRole: 'CUSTOMER',
    inviteCode: 'CUR888',
    blockChainUrl: 'iaa1w57n8adlxcvgas93c5x4j36msen3uxl0jxg7mg',
    createTime: DateTime(2024, 5, 26, 12, 7),
  );

  static List<CollectionItem> get collections => [
        CollectionItem(
          id: '10000',
          name: 'Founders Pirate',
          cover: 'assets/pic/662a-icmpfxc1911932.jpg',
          price: 1.09,
          quantity: 100,
          inventory: 99,
          saleTime: _now.subtract(const Duration(days: 2)),
          canBook: false,
          hasBooked: false,
          state: 'SELLING',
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
          hasBooked: true,
          bookStartTime: _now.subtract(const Duration(days: 3)),
          bookEndTime: _now.add(const Duration(days: 1)),
          state: 'SELLING',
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
          hasBooked: false,
          state: 'SELLING',
        ),
        CollectionItem(
          id: '10005',
          name: 'The Sanctuary',
          cover: 'assets/pic/E5F8BB403CF2BE82E6537EA93DA822E0.png',
          price: 11.18,
          quantity: 100,
          inventory: 99,
          saleTime: _now.add(const Duration(hours: 8)),
          canBook: true,
          hasBooked: false,
          bookStartTime: _now.subtract(const Duration(hours: 2)),
          bookEndTime: _now.add(const Duration(hours: 6)),
          state: 'COMING_SOON',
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
          hasBooked: false,
          state: 'WAIT_FOR_SALE',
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
          hasBooked: false,
          state: 'SOLD_OUT',
        ),
      ];

  static List<HeldCollectionItem> get heldCollections => [
        HeldCollectionItem(
          id: '90001',
          name: 'Computers Cant Jump',
          cover: 'assets/pic/utman2.png',
          purchasePrice: 11.18,
          referencePrice: 18.80,
          rarity: 'RARE',
          collectionId: '10002',
          serialNo: 'CJ-00231',
          assetId: 'asset_10002_00231',
          state: 'ACTIVE',
          holdTime: DateTime(2024, 6, 15, 13, 33),
          bizNo: 'ORD202406150001',
        ),
        HeldCollectionItem(
          id: '90002',
          name: 'Founders Pirate',
          cover: 'assets/pic/662a-icmpfxc1911932.jpg',
          purchasePrice: 1.09,
          referencePrice: 3.20,
          rarity: 'EPIC',
          collectionId: '10000',
          serialNo: 'FP-00088',
          assetId: 'asset_10000_00088',
          state: 'ACTIVE',
          holdTime: DateTime(2024, 6, 15, 13, 26),
          bizNo: 'ORD202406150002',
        ),
        HeldCollectionItem(
          id: '90003',
          name: 'Absolute Zero Block',
          cover: 'assets/pic/3A9663A83F51C53E9DF0BC710070197B.png',
          purchasePrice: 123.18,
          referencePrice: 150.00,
          rarity: 'LEGENDARY',
          collectionId: '10003',
          serialNo: 'AZ-00012',
          assetId: 'asset_10003_00012',
          state: 'ACTIVE',
          holdTime: DateTime(2024, 6, 10, 14, 2),
          bizNo: 'ORD202406100003',
        ),
      ];

  static List<TradeOrderItem> get orders => [
        TradeOrderItem(
          orderId: 'ORD202406150001',
          orderAmount: 11.18,
          itemCount: 1,
          itemPrice: 11.18,
          goodsId: '10002',
          goodsName: 'Computers Cant Jump',
          goodsPicUrl: 'assets/pic/utman2.png',
          orderState: 'CONFIRM',
          payChannel: 'MOCK',
          timeout: false,
          orderConfirmedTime: _now.subtract(const Duration(minutes: 4)),
          payExpireTime: _now.add(const Duration(minutes: 11)),
          usedPoints: 0,
          pointDeductionAmount: 0,
        ),
        TradeOrderItem(
          orderId: 'ORD202406100003',
          orderAmount: 123.18,
          itemCount: 1,
          itemPrice: 123.18,
          goodsId: '10003',
          goodsName: 'Absolute Zero Block',
          goodsPicUrl: 'assets/pic/3A9663A83F51C53E9DF0BC710070197B.png',
          orderState: 'FINISH',
          payChannel: 'ALIPAY',
          timeout: false,
          orderConfirmedTime: DateTime(2024, 6, 10, 13, 55),
          paySucceedTime: DateTime(2024, 6, 10, 13, 56),
          usedPoints: 100,
          pointDeductionAmount: 1.0,
        ),
        TradeOrderItem(
          orderId: 'ORD202406090008',
          orderAmount: 1.09,
          itemCount: 1,
          itemPrice: 1.09,
          goodsId: '10000',
          goodsName: 'Founders Pirate',
          goodsPicUrl: 'assets/pic/662a-icmpfxc1911932.jpg',
          orderState: 'CLOSED',
          payChannel: 'MOCK',
          timeout: true,
          orderConfirmedTime: DateTime(2024, 6, 9, 10, 20),
          payExpireTime: DateTime(2024, 6, 9, 10, 35),
          usedPoints: 0,
          pointDeductionAmount: 0,
        ),
      ];

  static List<BlindBoxModel> get blindBoxes => [
        BlindBoxModel(
          id: '22',
          name: '漫威超级英雄盲盒',
          cover: 'assets/pic/3A06E4A887BAB6B44CFD7D048F2BAC8A.jpg',
          detail: '漫威超级英雄主题盲盒，包含美国队长、钢铁侠、蜘蛛侠、黑寡妇、绿巨人等稀有藏品，随机发货。',
          price: 199.9,
          inventory: 184,
          quantity: 200,
          state: 'SELLING',
          canBook: false,
        ),
      ];

  static List<HeldBoxItem> get heldBoxes => [
        HeldBoxItem(
          id: '22',
          itemId: '1',
          name: '漫威超级英雄盲盒',
          cover: 'assets/pic/3A06E4A887BAB6B44CFD7D048F2BAC8A.jpg',
          price: 199.9,
          buyTime: DateTime(2024, 12, 20, 20, 12),
        ),
        HeldBoxItem(
          id: '22',
          itemId: '2',
          name: '漫威超级英雄盲盒',
          cover: 'assets/pic/3A06E4A887BAB6B44CFD7D048F2BAC8A.jpg',
          price: 199.9,
          buyTime: DateTime(2024, 12, 21, 19, 48),
        ),
      ];

  static List<InviteRankItem> get inviteRanks => const [
        InviteRankItem(nickName: '藏家_CUR***', inviteCode: 'CUR001', inviteScore: 4280),
        InviteRankItem(nickName: '星河***', inviteCode: 'CUR017', inviteScore: 3510),
        InviteRankItem(nickName: '零点***', inviteCode: 'CUR233', inviteScore: 2980),
        InviteRankItem(nickName: '深海***', inviteCode: 'CUR520', inviteScore: 2210),
        InviteRankItem(nickName: '极光***', inviteCode: 'CUR666', inviteScore: 1870),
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
}
