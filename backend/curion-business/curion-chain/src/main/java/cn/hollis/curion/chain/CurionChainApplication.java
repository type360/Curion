package cn.hollis.curion.chain;

import org.apache.dubbo.config.spring.context.annotation.EnableDubbo;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * @author hollis
 */
@SpringBootApplication(scanBasePackages = "cn.hollis.curion.chain")
@EnableDubbo
public class CurionChainApplication {

    public static void main(String[] args) {
        SpringApplication.run(CurionChainApplication.class, args);
    }

}
