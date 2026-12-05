package cn.hollis.curion.api.box.service;

import cn.hollis.curion.api.box.request.BlindBoxCreateRequest;
import cn.hollis.curion.api.box.response.BlindBoxCreateResponse;

/**
 * 盲盒管理门面服务
 *
 * @author Hollis
 */
public interface BlindBoxManageFacadeService {

    /**
     * 创建盲盒
     *
     * @param request
     * @return
     */
    BlindBoxCreateResponse create(BlindBoxCreateRequest request);
}
