package cn.hollis.curion.admin;

import org.apache.dubbo.config.spring.context.annotation.EnableDubbo;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * @author wangyibo
 */
@SpringBootApplication(scanBasePackages = {"cn.hollis.curion.admin"})
@EnableDubbo
public class  CurionAdminApplication {

    public static void main(String[] args) {
        SpringApplication.run(CurionAdminApplication.class, args);
    }

}
