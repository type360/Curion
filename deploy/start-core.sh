#!/bin/bash
set -e

HOST_IP="${HOST_IP:-改成你自己的服务器IP}"
NACOS_ADDR="127.0.0.1:8848"

echo "=========================================="
echo "Curion 环境核心依赖（MySQL、Redis、Nacos、XXL-JOB、RocketMQ、Seata）一键启动脚本"
echo "=========================================="
echo "当前固定使用宿主机内网 IP: ${HOST_IP}"

echo "🔧 校验关键配置..."
grep -q "SEATA_IP=${HOST_IP}" docker-compose.yml || echo "⚠️ docker-compose.yml 中 Seata IP 不是 ${HOST_IP}，请检查。"
grep -q "brokerIP1=${HOST_IP}" rocketMQ/data/broker/conf/broker.conf || echo "⚠️ broker.conf 中 brokerIP1 不是 ${HOST_IP}，请检查。"

if ! docker info >/dev/null 2>&1; then
  echo "❌ Docker 未运行，请先启动 Docker"
  exit 1
fi

echo "✅ Docker 运行正常"

echo "💡 如需改成其他宿主机 IP，请这样执行：HOST_IP=你的IP ./start-core.sh"
read -p "是否清理旧数据（MySQL/Nacos/Seata 旧配置）？建议首次或改过地址时选择 y (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
  echo "🧹 停止服务并清理旧数据..."
  docker compose down || true
  rm -rf mysql/data/* mysql/logs/* nacos/logs/* seata-server/logs/* redis/data/* es/data/*
  echo "✅ 数据清理完成"
fi

echo "🚀 启动 MySQL 和 Redis..."
docker compose up -d mysql redis

echo "⏳ 等待 MySQL 就绪..."
for i in $(seq 1 60); do
  if docker compose exec -T mysql mysqladmin ping -h localhost --silent >/dev/null 2>&1; then
    echo "✅ MySQL 启动成功"
    break
  fi
  if [[ $i -eq 60 ]]; then
    echo "❌ MySQL 未就绪"
    exit 1
  fi
  sleep 2
done

echo "🔧 初始化 Redis 数据..."
./init-redis-data.sh || true

echo "🚀 启动 Nacos..."
docker compose up -d nacos

echo "⏳ 等待 Nacos 就绪..."
for i in $(seq 1 90); do
  if curl -fsS "http://${NACOS_ADDR}/nacos" >/dev/null 2>&1; then
    echo "✅ Nacos 已可访问"
    break
  fi
  if [[ $i -eq 90 ]]; then
    echo "❌ Nacos 未就绪"
    exit 1
  fi
  sleep 2
done

echo "🔧 强制同步 Seata 配置到 Nacos（覆盖旧配置）..."
HOST_IP="${HOST_IP}" NACOS_ADDR="${NACOS_ADDR}" ./sync-nacos-seata-config.sh

echo "🚀 启动 RocketMQ / XXL-JOB / Seata ..."
docker compose up -d namesrv broker rocketmq-dashboard xxl-job seata-server

echo "⏳ 等待 Seata 就绪..."
for i in $(seq 1 60); do
  if curl -fsS "http://${HOST_IP}:7091" >/dev/null 2>&1 || docker compose logs --no-color seata-server 2>/dev/null | tail -n 30 | grep -q "seata server started"; then
    echo "✅ Seata 启动成功"
    break
  fi
  if [[ $i -eq 60 ]]; then
    echo "⚠️ Seata 启动超时，请执行: docker compose logs --tail=200 seata-server"
  fi
  sleep 2
done

echo "=========================================="
echo "🎉 核心服务启动完成"
echo "宿主机内网 IP: ${HOST_IP}"
echo "MySQL:    ${HOST_IP}:3306  (用户名/密码: curion/改成你自己的数据库或Redis密码)"
echo "Redis:    ${HOST_IP}:6379  (密码: 改成你自己的数据库或Redis密码)"
echo "Nacos:    http://${HOST_IP}:8848/nacos  (用户名/密码: 改成你自己的Nacos账号/密码)"
echo "XXL-Job:  http://${HOST_IP}:8082/xxl-job-admin  (用户名/密码: 改成你自己的XXL-JOB账号/密码)"
echo "RocketMQ Dashboard: http://${HOST_IP}:8080"
echo "Seata Console:      http://${HOST_IP}:7091  (用户名/密码: 改成你自己的Seata账号/密码)"
echo "=========================================="
echo "📌 如果 Nacos 服务列表里仍显示旧的 seata-server IP，请手动下线旧实例后再重启业务后端。"
docker compose ps
