package cn.hollis.curion.api.collection.response;

import cn.hollis.curion.base.response.BaseResponse;
import lombok.Getter;
import lombok.Setter;

/**
 * @author wswyb001
 */
@Getter
@Setter
public class CollectionRemoveResponse extends BaseResponse {
    /**
     * 藏品id
     */
    private Long collectionId;

}
