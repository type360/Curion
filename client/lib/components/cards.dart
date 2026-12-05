import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/Formatters.dart';
import '../viewmodels/models.dart';
import 'ui.dart';

class CollectionGridCard extends StatelessWidget {
  final CollectionItem item;
  final VoidCallback? onTap;
  final double? width;

  const CollectionGridCard({super.key, required this.item, this.onTap, this.width});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: GlassCard(
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.08,
                  child: CoverImage(url: item.cover, fallbackText: item.name, radius: const BorderRadius.vertical(top: Radius.circular(20))),
                ),
                Positioned(
                  left: 10,
                  top: 10,
                  child: StateChip.goods(item.state),
                ),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '剩余 ${item.inventory}',
                      style: const TextStyle(fontSize: 10, color: Colors.white70),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      PriceText(item.price, fontSize: 16),
                      const Spacer(),
                      if (item.canBook)
                        const Icon(Icons.event_available, size: 14, color: AppColors.accent),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CollectionWideCard extends StatelessWidget {
  final CollectionItem item;
  final VoidCallback? onTap;

  const CollectionWideCard({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CoverImage(
            url: item.cover,
            width: 82,
            height: 82,
            fallbackText: item.name,
            radius: BorderRadius.circular(14),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                    ),
                    StateChip.goods(item.state),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '发售 ${Formatters.dateTime(item.saleTime)}',
                  style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    PriceText(item.price, fontSize: 15),
                    const Spacer(),
                    Text(
                      item.comingSoon ? '距开售 ${Formatters.remaining(item.saleTime)}' : '限量 ${item.quantity}',
                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HeldCollectionCard extends StatelessWidget {
  final HeldCollectionItem item;
  final VoidCallback? onTap;

  const HeldCollectionCard({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Row(
        children: [
          CoverImage(
            url: item.cover,
            width: 88,
            height: 88,
            fallbackText: item.name,
            radius: BorderRadius.circular(16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                    ),
                    StateChip(label: item.rarityLabel, color: rarityColor(item.rarity), filled: true),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  '编号 ${item.serialNo.isEmpty ? '--' : item.serialNo}',
                  style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                ),
                const SizedBox(height: 5),
                Text(
                  '持有时间 ${Formatters.date(item.holdTime)}',
                  style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Text('参考价 ', style: TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                    PriceText(item.referencePrice, fontSize: 14),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Color rarityColor(String rarity) {
  switch (rarity) {
    case 'RARE':
      return AppColors.accent;
    case 'EPIC':
      return AppColors.primarySoft;
    case 'LEGENDARY':
      return AppColors.gold;
    case 'MYTHICAL':
      return AppColors.danger;
    default:
      return AppColors.textMuted;
  }
}

class OrderCard extends StatelessWidget {
  final TradeOrderItem order;
  final VoidCallback? onTap;
  final VoidCallback? onPay;
  final VoidCallback? onCancel;

  const OrderCard({super.key, required this.order, this.onTap, this.onPay, this.onCancel});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '订单 ${order.orderId}',
                style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
              ),
              const Spacer(),
              StateChip.order(order.orderState),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              CoverImage(
                url: order.goodsPicUrl,
                width: 64,
                height: 64,
                fallbackText: order.goodsName,
                radius: BorderRadius.circular(12),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.goodsName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${Formatters.dateTime(order.orderConfirmedTime)} · 共 ${order.itemCount} 件',
                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              PriceText(order.orderAmount, fontSize: 16),
            ],
          ),
          if (order.canPay || order.canCancel) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (order.canCancel)
                  GhostButton(text: '取消订单', onPressed: onCancel),
                if (order.canPay) ...[
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 96,
                    child: GradientButton(text: '去支付', height: 38, onPressed: onPay),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class BlindBoxCard extends StatelessWidget {
  final BlindBoxModel box;
  final VoidCallback? onTap;

  const BlindBoxCard({super.key, required this.box, this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 178,
      child: GlassCard(
        padding: EdgeInsets.zero,
        onTap: onTap,
        gradient: LinearGradient(
          colors: [AppColors.surfaceHigh, AppColors.surface.withValues(alpha: 0.9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.2,
                  child: CoverImage(
                    url: box.cover,
                    fallbackText: box.name,
                    radius: const BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                ),
                const Positioned(
                  left: 10,
                  top: 10,
                  child: StateChip(label: '盲盒', color: AppColors.gold, filled: true),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    box.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      PriceText(box.price, fontSize: 15),
                      const Spacer(),
                      Text(
                        box.stateLabel,
                        style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class InviteRankTile extends StatelessWidget {
  final int index;
  final InviteRankItem item;

  const InviteRankTile({super.key, required this.index, required this.item});

  @override
  Widget build(BuildContext context) {
    final isTop3 = index < 3;
    final colors = [AppColors.gold, const Color(0xFFC0C7D8), const Color(0xFFD08B5B)];
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isTop3 ? colors[index].withValues(alpha: 0.16) : Colors.white.withValues(alpha: 0.04),
              shape: BoxShape.circle,
              border: Border.all(
                color: isTop3 ? colors[index].withValues(alpha: 0.6) : Colors.white.withValues(alpha: 0.08),
              ),
            ),
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: isTop3 ? colors[index] : AppColors.textMuted,
              ),
            ),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.surfaceHigh,
            child: Text(
              item.nickName.isEmpty ? '?' : item.nickName[0],
              style: const TextStyle(fontSize: 13, color: AppColors.text),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nickName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  '邀请码 ${item.inviteCode}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          Text(
            '${item.inviteScore} 分',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.gold),
          ),
        ],
      ),
    );
  }
}
