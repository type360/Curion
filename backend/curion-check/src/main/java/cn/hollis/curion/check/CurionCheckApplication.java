package cn.hollis.curion.check;

import org.apache.dubbo.config.spring.context.annotation.EnableDubbo;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * @author hollis
 */
@SpringBootApplication(scanBasePackages = {"cn.hollis.curion.check"})
@EnableDubbo
public class CurionCheckApplication {

    public static void main(String[] args) {
        SpringApplication.run(CurionCheckApplication.class, args);
    }

}
