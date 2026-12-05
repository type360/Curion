package cn.hollis.curion.goods.facade;

import cn.hollis.curion.api.box.constant.BlindAllotBoxRule;
import cn.hollis.curion.api.box.request.BlindBoxCreateRequest;
import cn.hollis.curion.api.box.request.BlindBoxItemCreateRequest;
import cn.hollis.curion.api.box.response.BlindBoxCreateResponse;
import cn.hollis.curion.api.box.service.BlindBoxManageFacadeService;
import cn.hollis.curion.api.chain.response.ChainProcessResponse;
import cn.hollis.curion.api.chain.response.data.ChainOperationData;
import cn.hollis.curion.box.domain.entity.BlindBox;
import cn.hollis.curion.box.domain.service.BlindBoxService;
import cn.hollis.curion.goods.GoodsBaseTest;
import org.junit.Assert;
import org.junit.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.UUID;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

public class BlindBoxManageFacadeServiceTest extends GoodsBaseTest {

    @Autowired
    private BlindBoxManageFacadeService blindBoxManageFacadeService;

    @Autowired
    private BlindBoxService blindBoxService;

    @Test
    public void createTest() {
        BlindBoxCreateRequest request = new BlindBoxCreateRequest();
        request.setName("blindName");
        request.setQuantity(10L);
        request.setCover("blindCover");
        request.setDetail("blindDetail");
        request.setPrice(BigDecimal.TEN);
        request.setIdentifier(UUID.randomUUID().toString());
        request.setCreatorId("123456");
        request.setCreateTime(new Date());
        request.setSaleTime(new Date());
        List<BlindBoxItemCreateRequest> boxItemCreateRequests = new ArrayList<>();
        for (int i = 0; i < 2; i++) {
            BlindBoxItemCreateRequest blindBoxItemCreateRequest = new BlindBoxItemCreateRequest();
            blindBoxItemCreateRequest.setCollectionCover("cover" + i);
            blindBoxItemCreateRequest.setQuantity(5L);
            blindBoxItemCreateRequest.setCollectionDetail("detail" + i);
            boxItemCreateRequests.add(blindBoxItemCreateRequest);
        }
        request.setBlindBoxItemCreateRequests(boxItemCreateRequests);
        request.setAllocateRule(BlindAllotBoxRule.RANDOM.name());
        ChainProcessResponse<ChainOperationData> chainProcessResponse = new ChainProcessResponse<>();
        chainProcessResponse.setSuccess(true);
        when(chainFacadeService.chain(any())).thenReturn(chainProcessResponse);
        BlindBoxCreateResponse response = blindBoxManageFacadeService.create(request);
        Assert.assertTrue(response.getSuccess());
        BlindBox blindBox = blindBoxService.queryById(response.getBlindBoxId());
        Assert.assertEquals(blindBox.getName(), "blindName");


    }
}
