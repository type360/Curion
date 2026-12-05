package cn.hollis.curion.api.collection.request;

import cn.hollis.curion.base.request.PageRequest;
import lombok.Getter;
import lombok.Setter;

/**
 * 空投记录分页查询参数
 *
 * @author Hollis
 */
@Getter
@Setter
public class AirDropPageQueryRequest extends PageRequest {

    private String collectionId;

    private String userId;
}
