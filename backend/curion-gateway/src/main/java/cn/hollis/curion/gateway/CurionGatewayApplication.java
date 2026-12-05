package cn.hollis.curion.gateway;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * @author Hollis
 */
@SpringBootApplication(scanBasePackages = "cn.hollis.curion.gateway")
public class CurionGatewayApplication {

    public static void main(String[] args) {
        SpringApplication.run(CurionGatewayApplication.class, args);
    }

}
