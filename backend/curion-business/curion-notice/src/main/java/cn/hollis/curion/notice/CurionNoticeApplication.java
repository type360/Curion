package cn.hollis.curion.notice;

import org.apache.dubbo.config.spring.context.annotation.EnableDubbo;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * @author hollis
 */
@SpringBootApplication(scanBasePackages = "cn.hollis.curion.notice")
@EnableDubbo
public class CurionNoticeApplication {

    public static void main(String[] args) {
        SpringApplication.run(CurionNoticeApplication.class, args);
    }

}
