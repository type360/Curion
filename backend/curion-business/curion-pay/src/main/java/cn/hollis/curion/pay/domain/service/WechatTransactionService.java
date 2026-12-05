package cn.hollis.curion.pay.domain.service;

import cn.hollis.curion.pay.domain.entity.WechatTransaction;
import cn.hollis.curion.pay.infrastructure.mapper.WechatTransactionMapper;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

/**
 * @author Hollis
 */
@Service
public class WechatTransactionService extends ServiceImpl<WechatTransactionMapper, WechatTransaction> {
    private static final Logger logger = LoggerFactory.getLogger(WechatTransactionService.class);

    @Autowired
    private WechatTransactionMapper wechatTransactionMapper;

    @Override
    public WechatTransactionMapper getBaseMapper() {
        return this.wechatTransactionMapper;
    }

    public WechatTransaction queryByMchOrderNo(String mchOrderNo) {
        return wechatTransactionMapper.selectOne(
                new QueryWrapper<WechatTransaction>()
                        .eq("mch_order_no", mchOrderNo)
        );
    }
}
