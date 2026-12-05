package cn.hollis.curion.user.facade;

import cn.hollis.curion.api.user.request.*;
import cn.hollis.curion.api.user.request.condition.NickNameQueryCondition;
import cn.hollis.curion.api.user.request.condition.UserIdQueryCondition;
import cn.hollis.curion.api.user.request.condition.UserPhoneAndPasswordQueryCondition;
import cn.hollis.curion.api.user.request.condition.UserPhoneQueryCondition;
import cn.hollis.curion.api.user.response.UserOperatorResponse;
import cn.hollis.curion.api.user.response.UserQueryResponse;
import cn.hollis.curion.api.user.response.data.UserInfo;
import cn.hollis.curion.api.user.service.UserFacadeService;
import cn.hollis.curion.base.response.PageResponse;
import cn.hollis.curion.rpc.facade.Facade;
import cn.hollis.curion.user.domain.entity.User;
import cn.hollis.curion.user.domain.entity.convertor.UserConvertor;
import cn.hollis.curion.user.domain.service.UserService;
import org.apache.dubbo.config.annotation.DubboService;
import org.springframework.beans.factory.annotation.Autowired;

/**
 * @author Hollis
 */
@DubboService(version = "1.0.0")
public class UserFacadeServiceImpl implements UserFacadeService {

    @Autowired
    private UserService userService;

    @Override
    public UserQueryResponse<UserInfo> query(UserQueryRequest userQueryRequest) {
        //使用switch表达式精简代码，如果这里编译不过，参考我的文档调整IDEA的JDK版本
        //文档地址：https://thoughts.aliyun.com/workspaces/6655879cf459b7001ba42f1b/docs/6673f26c5e11940001c810fb#667971268a5c151234adcf92
        User user = switch (userQueryRequest.getUserQueryCondition()) {
            case UserIdQueryCondition userIdQueryCondition:
                yield userService.findById(userIdQueryCondition.getUserId());
            case NickNameQueryCondition nickNameQueryCondition:
                yield userService.findByNickname(nickNameQueryCondition.getNickName());
            case UserPhoneQueryCondition userPhoneQueryCondition:
                yield userService.findByTelephone(userPhoneQueryCondition.getTelephone());
            case UserPhoneAndPasswordQueryCondition userPhoneAndPasswordQueryCondition:
                yield userService.findByTelephoneAndPass(userPhoneAndPasswordQueryCondition.getTelephone(), userPhoneAndPasswordQueryCondition.getPassword());
            default:
                throw new UnsupportedOperationException(userQueryRequest.getUserQueryCondition() + "'' is not supported");
        };

        UserQueryResponse<UserInfo> response = new UserQueryResponse();
        response.setSuccess(true);
        UserInfo userInfo = UserConvertor.INSTANCE.mapToVo(user);
        response.setData(userInfo);
        return response;
    }

    @Override
    public PageResponse<UserInfo> pageQuery(UserPageQueryRequest userPageQueryRequest) {
        var queryResult = userService.pageQueryByState(userPageQueryRequest.getKeyWord(), userPageQueryRequest.getState(), userPageQueryRequest.getCurrentPage(), userPageQueryRequest.getPageSize());
        PageResponse<UserInfo> response = new PageResponse<>();
        if (!queryResult.getSuccess()) {
            response.setSuccess(false);
            return response;
        }
        response.setSuccess(true);
        response.setDatas(UserConvertor.INSTANCE.mapToVo(queryResult.getDatas()));
        response.setCurrentPage(queryResult.getCurrentPage());
        response.setPageSize(queryResult.getPageSize());
        return response;
    }

    @Override
    @Facade
    public UserOperatorResponse register(UserRegisterRequest userRegisterRequest) {
        return userService.register(userRegisterRequest.getTelephone(), userRegisterRequest.getInviteCode());
    }

    @Override
    @Facade
    public UserOperatorResponse modify(UserModifyRequest userModifyRequest) {
        return userService.modify(userModifyRequest);
    }

    @Override
    @Facade
    public UserOperatorResponse auth(UserAuthRequest userAuthRequest) {
        return userService.auth(userAuthRequest);
    }

    @Override
    @Facade
    public UserOperatorResponse active(UserActiveRequest userActiveRequest) {
        return userService.active(userActiveRequest);
    }

    @Override
    @Facade
    public Integer getInviteScore(String userId) {
        return userService.getInviteScore(userId);
    }

    @Override
    @Facade
    public Boolean deductInviteScore(String userId, Integer score) {
        return userService.deductInviteScore(userId, score);
    }

    @Override
    @Facade
    public Boolean increaseInviteScore(String userId, Integer score) {
        return userService.increaseInviteScore(userId, score);
    }
}
