package cn.hollis.curion.api.user.request.condition;

import lombok.*;

/**
 * @author Hollis
 */
@Getter
@Setter
@ToString
@AllArgsConstructor
@NoArgsConstructor
public class NickNameQueryCondition implements UserQueryCondition {

    private static final long serialVersionUID = 1L;

    /**
     * 用户昵称
     */
    private String nickName;
}
