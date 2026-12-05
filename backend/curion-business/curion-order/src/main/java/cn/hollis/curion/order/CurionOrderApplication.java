package cn.hollis.curion.order;

import org.apache.dubbo.config.spring.context.annotation.EnableDubbo;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * @author hollis
 */
@SpringBootApplication(scanBasePackages = "cn.hollis.curion.order")
@EnableDubbo
public class CurionOrderApplication {

    public static void main(String[] args) {
        SpringApplication.run(CurionOrderApplication.class, args);
    }

}
