package cn.hollis.curion.api.user.response;

import cn.hollis.curion.api.user.response.data.UserInfo;
import cn.hollis.curion.base.response.BaseResponse;
import lombok.Getter;
import lombok.Setter;

/**
 * 用户操作响应
 *
 * @author Hollis
 */
@Getter
@Setter
public class UserOperatorResponse extends BaseResponse {

    private UserInfo user;
}
