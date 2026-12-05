package cn.hollis.curion.user;

import org.apache.dubbo.config.spring.context.annotation.EnableDubbo;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * @author hollis
 */
@SpringBootApplication(scanBasePackages = "cn.hollis.curion.user")
@EnableDubbo
public class CurionUserApplication {

    public static void main(String[] args) {
        SpringApplication.run(CurionUserApplication.class, args);
    }

}
