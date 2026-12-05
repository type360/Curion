package cn.hollis.curion.trade;

import org.apache.dubbo.config.spring.context.annotation.EnableDubbo;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * @author hollis
 */
@SpringBootApplication(scanBasePackages = "cn.hollis.curion.trade")
@EnableDubbo
public class CurionTradeApplication {

    public static void main(String[] args) {
        SpringApplication.run(CurionTradeApplication.class, args);
    }

}
