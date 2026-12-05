package cn.hollis.curion;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * @author hollis
 */
@SpringBootApplication(scanBasePackages = "cn.hollis.curion")
public class CurionBusinessApplication {

    public static void main(String[] args) {
        SpringApplication.run(CurionBusinessApplication.class, args);
    }

}
