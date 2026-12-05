package cn.hollis.curion.pay.infrastructure.mapper;

import cn.hollis.curion.pay.domain.entity.WechatTransaction;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Mapper;

/**
 * @author hollis
 */
@Mapper
public interface WechatTransactionMapper extends BaseMapper<WechatTransaction> {


}
