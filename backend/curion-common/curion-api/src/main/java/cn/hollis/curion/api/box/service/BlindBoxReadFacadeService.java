package cn.hollis.curion.api.box.service;

import cn.hollis.curion.api.box.model.BlindBoxItemVO;
import cn.hollis.curion.api.box.model.BlindBoxVO;
import cn.hollis.curion.api.box.model.HeldBlindBoxVO;
import cn.hollis.curion.api.box.request.BlindBoxItemPageQueryRequest;
import cn.hollis.curion.api.box.request.BlindBoxPageQueryRequest;
import cn.hollis.curion.base.response.PageResponse;
import cn.hollis.curion.base.response.SingleResponse;

/**
 * 盲盒门面服务
 *
 * @author Hollis
 */
public interface BlindBoxReadFacadeService {

    /**
     * 根据Id查询藏品
     *
     * @param blindBoxId
     * @return
     */
    SingleResponse<BlindBoxVO> queryById(Long blindBoxId);

    /**
     * 根据id查询盲盒条目
     *
     * @param blindBoxItemId
     * @return
     */
    SingleResponse<BlindBoxItemVO> queryBlindBoxItemById(Long blindBoxItemId);

    /**
     * 盲盒分页查询
     *
     * @param request
     * @return
     */
    public PageResponse<BlindBoxVO> pageQueryBlindBox(BlindBoxPageQueryRequest request);

    /**
     * 盲盒条目分页查询
     *
     * @param request
     * @return
     */
    public PageResponse<HeldBlindBoxVO> pageQueryBlindBoxItem(BlindBoxItemPageQueryRequest request);
}
