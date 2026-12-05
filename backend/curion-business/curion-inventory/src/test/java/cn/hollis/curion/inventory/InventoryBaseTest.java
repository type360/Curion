package cn.hollis.curion.inventory;

import cn.hollis.curion.api.chain.service.ChainFacadeService;
import cn.hollis.curion.api.collection.service.CollectionReadFacadeService;
import cn.hollis.curion.api.order.OrderFacadeService;
import cn.hollis.curion.api.user.service.UserFacadeService;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.redisson.api.RedissonClient;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.junit4.SpringRunner;

@RunWith(SpringRunner.class)
@SpringBootTest(classes = {CurionInventoryApplication.class})
@ActiveProfiles("test")
public class InventoryBaseTest {

    @MockBean
    private RedissonClient redissonClient;

    @MockBean
    private ChainFacadeService chainFacadeService;

    @MockBean
    private UserFacadeService userFacadeService;

    @MockBean
    private CollectionReadFacadeService collectionReadFacadeService;

    @MockBean
    private OrderFacadeService orderFacadeService;

    @Test
    public void test(){

    }
}
