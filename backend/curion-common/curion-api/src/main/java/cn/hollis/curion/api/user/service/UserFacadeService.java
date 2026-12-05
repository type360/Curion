package cn.hollis.curion.api.user.service;

import cn.hollis.curion.api.user.request.*;
import cn.hollis.curion.api.user.response.UserOperatorResponse;
import cn.hollis.curion.api.user.response.UserQueryResponse;
import cn.hollis.curion.api.user.response.data.UserInfo;
import cn.hollis.curion.base.response.PageResponse;

/**
 * @author Hollis
 */
public interface UserFacadeService {

    /**
     * 用户信息查询
     * @param userQueryRequest
     * @return
     */
    UserQueryResponse<UserInfo> query(UserQueryRequest userQueryRequest);


    /**
     * 分页查询用户信息
     * @param userPageQueryRequest
     * @return
     */
    PageResponse<UserInfo> pageQuery(UserPageQueryRequest userPageQueryRequest);

    /**
     * 用户注册
     * @param userRegisterRequest
     * @return
     */
    UserOperatorResponse register(UserRegisterRequest userRegisterRequest);

    /**
     * 用户信息修改
     * @param userModifyRequest
     * @return
     */
    UserOperatorResponse modify(UserModifyRequest userModifyRequest);

    /**
     * 用户实名认证
     * @param userAuthRequest
     * @return
     */
    UserOperatorResponse auth(UserAuthRequest userAuthRequest);

    /**
     * 用户激活
     * @param userActiveRequest
     * @return
     */
    UserOperatorResponse active(UserActiveRequest userActiveRequest);

    /**
     * 查询用户可用邀请积分
     */
    Integer getInviteScore(String userId);

    /**
     * 扣减用户邀请积分
     */
    Boolean deductInviteScore(String userId, Integer score);

    /**
     * 增加/退回用户邀请积分
     */
    Boolean increaseInviteScore(String userId, Integer score);

}
