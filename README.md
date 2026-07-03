# 医院预约挂号 App

基于 HarmonyOS / ArkTS 开发的医院预约挂号移动端应用，连接 Java/Spring Boot 后端，实现从科室选择到预约完成的完整挂号流程。

## 技术栈

- **前端**: HarmonyOS (API 12+) / ArkTS / ArkUI
- **后端**: Java + Spring Boot (Session + JSESSIONID Cookie 认证)
- **数据库**: MySQL 8.0

## 项目结构

```
MyApplication/
├── entry/src/main/ets/
│   ├── pages/
│   │   ├── Index.ets                  # 首页（引导/欢迎）
│   │   └── demo/
│   │       ├── Login.ets              # 登录（手机号 + 密码）
│   │       ├── Register.ets           # 注册（手机号 + 密码 + 确认密码）
│   │       ├── MainPage.ets           # 主页（预约 / 我的信息）
│   │       ├── DeptCategory.ets       # 科室分类选择（Grid 布局）
│   │       ├── DoctorPage.ets         # 医生列表 + 排班时段（左右分栏）
│   │       ├── ConfirmPage.ets        # 确认预约（就诊人选择 + 详情）
│   │       ├── SuccessPage.ets        # 预约成功页（预约号展示）
│   │       ├── ProfilePage.ets        # 个人信息（查看 / 编辑模式）
│   │       ├── RecordPage.ets         # 预约记录 & 就诊记录（Tabs 切换）
│   │       └── AddPatientPage.ets     # 添加就诊人（自动填充当前用户信息）
│   ├── util/
│   │   ├── api-config.ts              # API 接口封装（APIS 类）
│   │   ├── http-client.ts             # HTTP 客户端（手动维护 JSESSIONID Cookie）
│   │   └── data_validation_utils.ets  # 数据校验工具
│   └── entryability/
│       ├── EntryAbility.ets           # 入口 Ability
│       └── EntryBackupAbility.ets     # 备份 Ability
├── testdata/                          # 数据库测试 SQL 脚本
│   ├── hospital_test_data.sql
│   ├── hosdatabase_data_v2.sql
│   ├── hosdatabase_data_v2.1.sql
│   └── hosdatabase_data_v3.sql        # 当前使用的数据库版本
└── build-profile.json5                # 项目构建配置
```

## 页面路由

```
Index → Login ↔ Register
         ↓
      MainPage
       /     \
  DeptCategory  ProfilePage
      ↓            ↓
  DoctorPage    RecordPage (Tabs: 预约记录 | 就诊记录)
      ↓        AddPatientPage (自动填充当前用户信息)
  ConfirmPage
      ↓
  SuccessPage → 返回 MainPage
```

## API 接口列表

| 接口 | 方法 | 说明 |
|------|------|------|
| `/api/dept/category` | GET | 查询科室分类列表 |
| `/api/dept/doctors?deptId=` | GET | 根据科室查询医生列表 |
| `/api/schedule?doctorId=` | GET | 查询医生未来7天排班 |
| `/api/user/register` | POST | 用户注册 |
| `/api/user/login` | POST | 用户登录 |
| `/api/user/info` | GET | 获取当前用户信息 |
| `/api/user/update` | POST | 修改用户信息 |
| `/api/patient/list` | GET | 获取就诊人列表 |
| `/api/patient/add` | POST | 添加就诊人 |
| `/api/appointment` | POST | 提交预约 `{ scheduleId, patientId }` |
| `/api/appointment/list` | GET | 获取预约记录列表 |
| `/api/appointment/history` | GET | 获取就诊记录（status >= 3） |

## 认证方式

基于 `HttpSession` + `JSESSIONID` Cookie：

- 登录成功后前端手动提取 `set-cookie` 响应头中的 `JSESSIONID`
- 后续所有请求自动附加 `Cookie: JSESSIONID=xxx`
- 前端 `http-client.ts` 维护模块级 `sessionCookie` 变量

## 前端映射表

**职称**: `1→医师, 2→主治医师, 3→副主任医师, 4→主任医师`

**号别**: `1→普通号, 2→专家号`（后端根据医生职称自动判断）

**预约状态**: `1→预约中, 2→已取消, 3→已报到, 4→已完成`

## 后端需要的关键接口实现要点

- **`POST /api/appointment`**: 仅接收 `{ scheduleId, patientId }`，自动根据 `schedule_instance.doctor_id → doctor.title_level` 判断号别
- **`POST /api/patient/add`**: 接收 `{ name, gender, idCard, phone, relationship }`，关联当前登录用户
- 建议注册接口自动为新建用户在 `patient` 表创建默认就诊人记录
