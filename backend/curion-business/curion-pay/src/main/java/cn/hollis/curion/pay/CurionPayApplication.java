package cn.hollis.curion.pay;

import org.apache.dubbo.config.spring.context.annotation.EnableDubbo;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * @author hollis
 */
@SpringBootApplication(scanBasePackages = "cn.hollis.curion.pay")
@EnableDubbo
public class CurionPayApplication {
    public static void main(String[] args) {
        SpringApplication.run(CurionPayApplication.class, args);
    }

}
