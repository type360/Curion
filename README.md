# Curion 数字藏品平台

Curion 是一个基于 **Spring Cloud Alibaba** 的数字藏品交易平台，包含后端微服务、用户端 App、管理端 App 以及 Docker Compose 部署包。

> ⚠️ 本仓库为脱敏版本：所有服务器地址、账号、密码、AccessKey、密钥等均已替换为 `改成你自己的xxx` 占位符，运行前必须替换为你自己的配置。

## 功能概览

- **用户端**：登录注册、藏品浏览、藏品购买、盲盒抽取、实名认证、订单与持仓
- **管理端**：藏品管理、盲盒管理、订单管理、用户管理、系统设置
- **后端服务**：认证、商品、交易、订单、支付、库存、链服务、通知、文件等微服务

## 界面展示

### 用户端

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/client-home.jpg" width="260" alt="用户端首页" /><br />首页</td>
    <td align="center"><img src="docs/screenshots/client-profile.jpg" width="260" alt="用户端我的" /><br />我的</td>
  </tr>
</table>

### 管理端

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/admin-menu.jpg" width="260" alt="管理端功能菜单" /><br />功能菜单</td>
    <td align="center"><img src="docs/screenshots/admin-dashboard.jpg" width="260" alt="管理端数据看板" /><br />数据看板</td>
    <td align="center"><img src="docs/screenshots/admin-collections.jpg" width="260" alt="管理端藏品管理" /><br />藏品管理</td>
  </tr>
</table>

## 技术栈

| 模块 | 技术 |
| --- | --- |
| 后端 | Spring Cloud Alibaba、Nacos、Dubbo、RocketMQ、Seata、XXL-JOB、Sentinel |
| 数据 | MySQL、Redis、Elasticsearch |
| 前端 | Flutter（用户端 / 管理端） |
| 部署 | Docker Compose |

## 项目架构

![Curion 系统架构](docs/architecture.svg)

> 用户端请求经 Spring Cloud Gateway 路由，网关从 Nacos 获取实例列表后，由 Spring Cloud LoadBalancer 分发到多个后端实例；管理端默认直连 `curion-admin`。Nacos 仅用于后端服务注册与配置，Flutter 端不直接访问 Nacos。

## 目录结构

```
Curion/
├── backend/      # 后端微服务
│   ├── curion-auth/          # 认证服务
│   ├── curion-gateway/       # 网关
│   ├── curion-business/      # 业务服务（用户、商品、交易、订单、支付、链、通知等）
│   ├── curion-common/        # 公共组件
│   ├── curion-admin/         # 管理端接口
│   └── curion-config/        # Nacos 配置与数据库脚本
├── client/       # 用户端 Flutter App
├── admin/        # 管理端 Flutter App
├── deploy/       # Docker Compose 部署包
└── README.md
```

## 快速开始

### 1. 启动基础环境

```bash
cd deploy
chmod +x start-core.sh sync-nacos-seata-config.sh init-redis-data.sh
./start-core.sh
```

启动的中间件包括：MySQL、Redis、Nacos、XXL-JOB、RocketMQ、Seata、Elasticsearch、Kibana、Sentinel。

详细说明见 [deploy/README.md](deploy/README.md)。

### 2. 配置

- Nacos 配置文件：`backend/curion-config/nacos/`
- 数据库初始化脚本：`deploy/mysql/init/`
- 将配置中的 `改成你自己的xxx` 替换为你自己的地址、账号和密码

### 3. 启动后端

使用 IDEA 或 Maven 导入 `backend` 工程，按需启动各微服务。启动前确保 Nacos 配置已完成。

### 4. 启动前端

```bash
# 用户端
cd client
flutter pub get
flutter run

# 管理端
cd admin
flutter pub get
flutter run
```

- 用户端默认后端地址：`http://<你的服务器IP>:8081`
- 管理端默认后端地址：`http://<你的服务器IP>:9001`

## 安全提示

- 仓库内所有密钥、密码、地址均已脱敏，仅作为模板使用；
- 请勿提交真实的 AccessKey、支付证书、数据库密码等敏感信息；
- 建议使用 RAM 子账号 + 最小权限、环境变量或密钥管理服务（KMS）保存密钥；
- 生产环境请修改默认密码、启用 Nacos 认证，并通过安全组或防火墙限制中间件端口访问。
