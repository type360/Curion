#!/bin/bash
set -e

HOST_IP="${HOST_IP:-改成你自己的服务器IP}"
NACOS_ADDR="${NACOS_ADDR:-127.0.0.1:8848}"
NACOS_USER="${NACOS_USER:-改成你自己的Nacos账号}"
NACOS_PASS="${NACOS_PASS:-改成你自己的Nacos密码}"
TENANT="${TENANT:-seata_server}"
GROUP="${GROUP:-seata}"

SEATA_CONTENT=$(cat <<EOF
store.mode=db
#-----db-----
store.db.datasource=druid
store.db.dbType=mysql
store.db.driverClassName=com.mysql.cj.jdbc.Driver
store.db.url=jdbc:mysql://mysql:3306/seata-server?useUnicode=true&characterEncoding=utf8&connectTimeout=1000&socketTimeout=3000&autoReconnect=true&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Shanghai
store.db.user=curion
store.db.password=改成你自己的数据库或Redis密码
store.db.minConn=1
store.db.maxConn=20
store.db.maxWait=5000
store.db.globalTable=global_table
store.db.branchTable=branch_table
store.db.lockTable=lock_table
store.db.queryLimit=100
server.undo.logSaveDays=7
server.undo.logDeletePeriod=86400000
server.maxCommitRetryTimeout=-1
server.maxRollbackRetryTimeout=-1
server.recovery.committingRetryPeriod=1000
server.recovery.asynCommittingRetryPeriod=1000
server.recovery.rollbackingRetryPeriod=1000
server.recovery.timeoutRetryPeriod=1000
EOF
)

echo "同步 Seata Nacos 配置到 ${NACOS_ADDR} ..."
# upsert seataServer.properties
curl -fsS -u "${NACOS_USER}:${NACOS_PASS}" -X POST "http://${NACOS_ADDR}/nacos/v1/cs/configs" \
  --data-urlencode "tenant=${TENANT}" \
  --data-urlencode "group=${GROUP}" \
  --data-urlencode "dataId=seataServer.properties" \
  --data-urlencode "type=properties" \
  --data-urlencode "content=${SEATA_CONTENT}" >/dev/null

# upsert tx group mapping
curl -fsS -u "${NACOS_USER}:${NACOS_PASS}" -X POST "http://${NACOS_ADDR}/nacos/v1/cs/configs" \
  --data-urlencode "tenant=${TENANT}" \
  --data-urlencode "group=${GROUP}" \
  --data-urlencode "dataId=service.vgroupMapping.default_tx_group" \
  --data-urlencode "type=text" \
  --data-urlencode "content=default" >/dev/null

echo "Seata Nacos 配置同步完成。请确认 Nacos 服务列表中的 seata-server 实例为 ${HOST_IP}:8091。"
