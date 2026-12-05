package cn.hollis.curion.auth;

import org.apache.dubbo.config.spring.context.annotation.EnableDubbo;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * @author hollis
 */
@SpringBootApplication(scanBasePackages = {"cn.hollis.curion.auth"})
@EnableDubbo
public class CurionAuthApplication {

    public static void main(String[] args) {
        SpringApplication.run(CurionAuthApplication.class, args);
    }

}
