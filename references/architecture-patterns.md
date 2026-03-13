# 架构识别模式

## 常见架构模式识别

### 1. 分层架构 (Layered Architecture)

**特征:**
- 明显的层次结构
- 上层依赖下层
- 单向依赖关系

**目录结构:**
```
project/
├── presentation/     # 表现层（UI、API）
├── business/         # 业务逻辑层
├── persistence/      # 持久化层
└── database/         # 数据库层
```

**或:**
```
project/
├── controllers/      # 控制器层
├── services/         # 服务层
├── models/           # 模型层
└── repositories/     # 数据访问层
```

**判断依据:**
- ✅ 目录按功能层次划分
- ✅ 存在controller/service/model目录
- ✅ 依赖方向清晰（上层→下层）

---

### 2. MVC架构 (Model-View-Controller)

**特征:**
- 三角关系：Model ↔ View ↔ Controller
- 关注点分离

**目录结构:**
```
project/
├── models/          # 数据模型
├── views/           # 视图/模板
└── controllers/     # 控制器
```

**判断依据:**
- ✅ 明确的model/view/controller目录
- ✅ 处理用户输入的逻辑在controllers
- ✅ 数据逻辑在models
- ✅ 展示逻辑在views

---

### 3. 微服务架构 (Microservices)

**特征:**
- 独立部署的服务
- API通信
- 业务领域驱动

**目录结构:**
```
project/
├── services/
│   ├── user-service/
│   ├── order-service/
│   ├── payment-service/
│   └── notification-service/
├── api-gateway/
├── shared/
└── docker-compose.yml
```

**判断依据:**
- ✅ 多个独立的服务目录
- ✅ 每个服务有自己的package.json/pom.xml
- ✅ 存在API Gateway
- ✅ 使用容器化部署

---

### 4. 事件驱动架构 (Event-Driven)

**特征:**
- 事件发布/订阅
- 异步通信
- 松耦合

**目录结构:**
```
project/
├── events/          # 事件定义
├── handlers/        # 事件处理器
├── publishers/      # 事件发布者
├── subscribers/     # 事件订阅者
└── queues/          # 消息队列配置
```

**判断依据:**
- ✅ 存在events目录
- ✅ 使用消息队列（RabbitMQ、Kafka等）
- ✅ 事件处理器模式
- ✅ 异步处理逻辑

---

### 5. 插件架构 (Plugin-Based)

**特征:**
- 核心系统 + 插件
- 动态加载
- 扩展点定义

**目录结构:**
```
project/
├── core/            # 核心系统
├── plugins/         # 插件目录
│   ├── plugin-a/
│   ├── plugin-b/
│   └── plugin-c/
└── extensions/      # 扩展点定义
```

**判断依据:**
- ✅ 明确的core/plugins分离
- ✅ 插件接口/抽象类
- ✅ 动态加载机制
- ✅ 插件配置文件

---

### 6. 单体仓库 (Monorepo)

**特征:**
- 多个项目在同一个仓库
- 共享依赖
- 统一构建

**目录结构:**
```
project/
├── packages/
│   ├── package-a/
│   ├── package-b/
│   └── package-c/
├── apps/
│   ├── app-1/
│   └── app-2/
├── package.json     # root package.json
├── lerna.json       # 或 nx.json
└── turbo.json       # 或 Turborepo配置
```

**判断依据:**
- ✅ packages目录
- ✅ 多个package.json
- ✅ workspace配置（npm workspaces、yarn workspaces）
- ✅ monorepo工具（lerna、nx、turborepo）

---

### 7. 模块化单体 (Modular Monolith)

**特征:**
- 单一部署单元
- 模块化设计
- 清晰的边界

**目录结构:**
```
project/
├── src/
│   ├── modules/
│   │   ├── user/
│   │   │   ├── domain/
│   │   │   ├── application/
│   │   │   ├── infrastructure/
│   │   │   └── interfaces/
│   │   ├── order/
│   │   └── product/
│   └── shared/
│       ├── kernel/
│       └── utils/
```

**判断依据:**
- ✅ modules目录
- ✅ 每个模块有完整层次（domain/application/infrastructure）
- ✅ 模块间边界清晰
- ✅ 共享kernel

---

### 8. Serverless / 函数式

**特征:**
- 函数即服务
- 无状态
- 事件触发

**目录结构:**
```
project/
├── functions/
│   ├── function-a/
│   │   └── handler.js
│   ├── function-b/
│   │   └── handler.py
│   └── function-c/
├── infrastructure/
│   └── terraform/
└── serverless.yml
```

**判断依据:**
- ✅ functions目录
- ✅ 每个函数独立
- ✅ serverless.yml或类似配置
- ✅ 云服务提供商集成

---

## 技术栈特定模式

### React项目架构

**Create React App (CRA)**
```
my-app/
├── public/
├── src/
│   ├── App.js
│   ├── index.js
│   └── ...
└── package.json
```

**Next.js (SSR)**
```
my-app/
├── pages/
│   ├── index.js
│   ├── about.js
│   └── api/
├── public/
├── styles/
└── next.config.js
```

**React + Redux**
```
my-app/
├── src/
│   ├── components/
│   ├── containers/
│   ├── redux/
│   │   ├── actions/
│   │   ├── reducers/
│   │   └── store.js
│   └── App.js
```

### Vue项目架构

**Vue CLI**
```
my-app/
├── src/
│   ├── assets/
│   ├── components/
│   ├── router/
│   ├── store/        # Vuex
│   ├── views/
│   ├── App.vue
│   └── main.js
```

**Nuxt.js (SSR)**
```
my-app/
├── pages/
├── components/
├── store/
├── middleware/
├── plugins/
└── nuxt.config.js
```

### Node.js后端架构

**Express MVC**
```
my-api/
├── src/
│   ├── controllers/
│   ├── models/
│   ├── routes/
│   ├── middleware/
│   ├── services/
│   ├── utils/
│   └── app.js
```

**NestJS (模块化)**
```
my-app/
├── src/
│   ├── modules/
│   │   ├── auth/
│   │   │   ├── auth.controller.ts
│   │   │   ├── auth.service.ts
│   │   │   ├── auth.module.ts
│   │   │   └── auth.dto.ts
│   │   └── users/
│   ├── common/
│   └── main.ts
```

### Python项目架构

**Django**
```
myproject/
├── manage.py
├── myproject/
│   ├── settings.py
│   ├── urls.py
│   └── wsgi.py
└── apps/
    ├── app1/
    │   ├── models.py
    │   ├── views.py
    │   ├── urls.py
    │   └── admin.py
    └── app2/
```

**FastAPI**
```
myapp/
├── app/
│   ├── api/
│   │   ├── v1/
│   │   │   ├── endpoints/
│   │   │   └── api.py
│   ├── core/
│   │   └── config.py
│   ├── models/
│   ├── schemas/
│   ├── services/
│   └── main.py
```

### Java项目架构

**Spring Boot**
```
myapp/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/
│   │   │       └── example/
│   │   │           ├── controller/
│   │   │           ├── service/
│   │   │           ├── repository/
│   │   │           ├── model/
│   │   │           └── Application.java
│   │   └── resources/
│   └── test/
└── pom.xml
```

**DDD (领域驱动设计)**
```
myapp/
├── src/
│   ├── main/
│   │   └── java/
│   │       └── com/
│   │           └── example/
│   │               ├── domain/
│   │               │   ├── model/
│   │               │   ├── repository/
│   │               │   └── service/
│   │               ├── application/
│   │               ├── infrastructure/
│   │               └── interfaces/
```

---

## 设计模式识别

### 工厂模式
- `Factory`后缀的类
- `create*()`方法
- 工厂类目录

### 单例模式
- `getInstance()`方法
- 私有构造函数
- `*Manager`类

### 观察者模式
- `Observer`/`Subject`接口
- `addEventListener`/`emit`
- `*Observer`/`*Listener`类

### 策略模式
- `Strategy`后缀的接口
- 可互换的算法实现
- 上下文类

### 依赖注入
- DI容器（Spring、Angular等）
- `@Inject`/`@Autowired`注解
- 构造函数注入

---

## 架构图生成

### 使用PlantUML

```plantuml
@startuml
package "Presentation Layer" {
  [Controllers]
  [Views]
}

package "Business Layer" {
  [Services]
  [Domain Models]
}

package "Data Layer" {
  [Repositories]
  [Database]
}

[Controllers] --> [Services]
[Views] --> [Controllers]
[Services] --> [Repositories]
[Repositories] --> [Database]
@enduml
```

### 使用Mermaid

```mermaid
graph TD
    A[Controller] --> B[Service]
    B --> C[Repository]
    C --> D[(Database)]
    E[View] --> A
```

---

## 输出模板

```markdown
# 🏗️ 项目架构分析

## 项目类型
- **技术栈:** Node.js + React + MongoDB
- **项目规模:** 中型项目（约50个模块）

## 架构模式
- **主架构:** 分层架构 (Layered Architecture)
- **次要模式:** MVC（后端API）、组件化（前端）

## 层次结构
```
┌─────────────────────────────┐
│   Presentation Layer        │  ← React Components
├─────────────────────────────┤
│   Application Layer         │  ← Express Controllers
├─────────────────────────────┤
│   Business Logic Layer      │  ← Services
├─────────────────────────────┤
│   Data Access Layer         │  ← Mongoose Models
└─────────────────────────────┘
```

## 模块划分
- **用户模块** (user/)
- **订单模块** (order/)
- **支付模块** (payment/)
- **通知模块** (notification/)

## 设计模式
- **工厂模式:** 适配器工厂
- **单例模式:** 数据库连接
- **观察者模式:** 事件系统
- **策略模式:** 支付策略

## 依赖注入
- ✅ 使用InversifyJS进行DI
- ✅ 构造函数注入模式

## 架构优势
- ✅ 清晰的层次结构
- ✅ 模块边界明确
- ✅ 便于测试和维护

## 架构劣势
- ⚠️ 模块间耦合度中等
- ⚠️ 缺少API版本控制
```
