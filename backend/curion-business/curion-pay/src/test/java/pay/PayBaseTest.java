package pay;

import cn.hollis.curion.limiter.SlidingWindowRateLimiter;
import cn.hollis.curion.pay.CurionPayApplication;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.redisson.api.RedissonClient;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.junit4.SpringRunner;

@RunWith(SpringRunner.class)
@SpringBootTest(classes = {CurionPayApplication.class})
@ActiveProfiles("test")
public class PayBaseTest {
    @MockBean
    private RedissonClient redissonClient;

    @MockBean
    protected SlidingWindowRateLimiter slidingWindowRateLimiter;

    @Test
    public void test(){

    }
}
