package cn.hollis.curion.order.validator;

import cn.hollis.curion.api.order.request.OrderCreateRequest;
import cn.hollis.curion.api.user.constant.UserRole;
import cn.hollis.curion.api.user.constant.UserStateEnum;
import cn.hollis.curion.api.user.request.UserQueryRequest;
import cn.hollis.curion.api.user.response.UserQueryResponse;
import cn.hollis.curion.api.user.response.data.UserInfo;
import cn.hollis.curion.api.user.service.UserFacadeService;
import cn.hollis.curion.order.OrderException;

import static cn.hollis.curion.api.order.constant.OrderErrorCode.*;

/**
 * 用户校验器
 *
 * @author hollis
 */
public class UserValidator extends BaseOrderCreateValidator {

    private UserFacadeService userFacadeService;

    @Override
    public void doValidate(OrderCreateRequest request) throws OrderException {
        String buyerId = request.getBuyerId();
        UserQueryRequest userQueryRequest = new UserQueryRequest(Long.valueOf(buyerId));
        UserQueryResponse<UserInfo> userQueryResponse = userFacadeService.query(userQueryRequest);
        if (userQueryResponse.getSuccess() && userQueryResponse.getData() != null) {
            UserInfo userInfo = userQueryResponse.getData();
            if (userInfo.getUserRole() != null && !userInfo.getUserRole().equals(UserRole.CUSTOMER)) {
                throw new OrderException(BUYER_IS_PLATFORM_USER);
            }
            //判断买家状态
            if (userInfo.getState() != null && !userInfo.getState().equals(UserStateEnum.ACTIVE.name())) {
                throw new OrderException(BUYER_STATUS_ABNORMAL);
            }
            //判断买家状态
            if (userInfo.getState() != null && !userInfo.getCertification()) {
                throw new OrderException(BUYER_NOT_AUTH);
            }
        }
    }

    public UserValidator(UserFacadeService userFacadeService) {
        this.userFacadeService = userFacadeService;
    }

    public UserValidator() {
    }
}
