package cn.hollis.curion.trade.param;

import jakarta.validation.constraints.NotBlank;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class ClaimAirDropParam {

    @NotBlank(message = "orderId 不能为空")
    private String orderId;
}
