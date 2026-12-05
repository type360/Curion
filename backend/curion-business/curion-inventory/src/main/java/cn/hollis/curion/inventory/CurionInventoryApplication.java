package cn.hollis.curion.inventory;

import org.apache.dubbo.config.spring.context.annotation.EnableDubbo;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * @author hollis
 */
@SpringBootApplication(scanBasePackages = "cn.hollis.curion.inventory")
@EnableDubbo
public class CurionInventoryApplication {

    public static void main(String[] args) {
        SpringApplication.run(CurionInventoryApplication.class, args);
    }

}
