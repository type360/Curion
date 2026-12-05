package chain;

import cn.hollis.curion.chain.CurionChainApplication;
import cn.hollis.curion.limiter.SlidingWindowRateLimiter;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.redisson.api.RedissonClient;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.junit4.SpringRunner;

@RunWith(SpringRunner.class)
@SpringBootTest(classes = {CurionChainApplication.class})
@ActiveProfiles("test")
public class ChainBaseTest {
    @MockBean
    protected SlidingWindowRateLimiter slidingWindowRateLimiter;


    @MockBean
    private RedissonClient redissonClient;

    @Test
    public void test(){

    }
}
