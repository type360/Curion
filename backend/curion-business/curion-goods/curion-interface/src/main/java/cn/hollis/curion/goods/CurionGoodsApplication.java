package cn.hollis.curion.goods;

import org.apache.dubbo.config.spring.context.annotation.EnableDubbo;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * @author hollis
 */
@SpringBootApplication(scanBasePackages = {"cn.hollis.curion.goods","cn.hollis.curion.collection","cn.hollis.curion.box"})
@EnableDubbo(scanBasePackages = {"cn.hollis.curion.goods","cn.hollis.curion.collection","cn.hollis.curion.box"})
public class CurionGoodsApplication {

    public static void main(String[] args) {
        SpringApplication.run(CurionGoodsApplication.class, args);
    }

}
