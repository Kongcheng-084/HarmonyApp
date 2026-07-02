# 前端开发记录

## 功能清单

### 1. 用户认证
- **注册页** (RegisterPage): 手机号 + 密码 + 确认密码，手机号位数检测、密码强度校验
- **登录页** (LoginPage): 手机号 + 密码，登录成功后跳转主页
- **Session 管理**: 手动提取并维护 `JSESSIONID` Cookie，每次请求自动附加

### 2. 主页 (MainPage)
- 两个入口按钮："前往预约" → 科室选择、"我的信息" → 个人档案
- 登录后自动获取用户信息并展示

### 3. 预约流程
- **科室选择** (DeptCategory): Grid 布局，从后端加载科室分类列表，点击进入医生页
- **医生选择** (DoctorPage): 左右分栏，左侧医生列表 + 右侧排班时段（日期横向滚动 + 时间段列表），选中时段后底部出现"确认预约"按钮
- **确认预约** (ConfirmPage): 就诊人选择列表 + 预约详情摘要 + 提交按钮
- **预约成功** (SuccessPage): 显示预约号、医生、日期、时段等详情

### 4. 个人信息 (ProfilePage)
- **查看模式**: 展示姓名、性别、身份证、手机号、地址
- **编辑模式**: TextInput 修改各项信息，保存时身份证号触发后端查重
- **就诊记录 & 添加就诊人**: 两个并排按钮

### 5. 就诊人管理 (AddPatientPage)
- 自动填充当前用户信息（姓名、性别、身份证、手机号）
- 性别选择（男/女按钮）、关系选择（5 个按钮分两行）
- 提交前本地查重 + 后端 `checkIdCard` 查重
- 已有就诊人列表展示 + 删除按钮（调后端 DELETE 接口）

### 6. 记录查询 (RecordPage)
- Tabs 切换：预约记录（全部）/ 就诊记录（status >= 3）
- 卡片展示：预约号、状态标签（彩色 badge）、科室、医生+职称、号别、时间
- 前端映射：`appointmentType` (1→普通号, 2→专家号)、`status` (1→预约中, 2→已取消, 3→已报到, 4→已完成)

## API 接口列表

| 接口 | 方法 | 说明 |
|------|------|------|
| `/api/user/register` | POST | 用户注册 |
| `/api/user/login` | POST | 用户登录 |
| `/api/user/info` | GET | 获取当前用户信息 |
| `/api/user/update` | POST | 修改用户信息（gender 转 number） |
| `/api/user/checkIdCard` | GET | 身份证号查重 |
| `/api/dept/category` | GET | 科室分类列表 |
| `/api/dept/doctors` | GET | 科室医生列表 |
| `/api/schedule` | GET | 医生排班 |
| `/api/patient/list` | GET | 就诊人列表（含 relationship 数字字段） |
| `/api/patient/add` | POST | 添加就诊人 |
| `/api/patient/{id}` | DELETE | 删除就诊人 |
| `/api/appointment` | POST | 提交预约 { scheduleId, patientId } |
| `/api/appointment/list` | GET | 预约记录列表 |
| `/api/appointment/history` | GET | 就诊记录列表 |

## 前端映射表

- **职称**: 1→医师, 2→主治医师, 3→副主任医师, 4→主任医师
- **号别**: 1→普通号, 2→专家号
- **状态**: 1→预约中, 2→已取消, 3→已报到, 4→已完成
- **关系**: 1→自己, 2→配偶, 3→父母, 4→子女, 5→其他

## 后端已实现的接口要点

- `POST /api/appointment`: 仅接收 `{ scheduleId, patientId }`，自动根据医生职称判断号别
- `POST /api/user/update`: gender 接收数字类型
- `POST /api/patient/add`: gender 和 relationship 接收数字类型
- `GET /api/patient/list`: 返回 `relationship` 字段为数字
- `GET /api/user/checkIdCard`: 返回 `{ exists: boolean }`
- `DELETE /api/patient/{id}`: 校验归属 + 未完成预约检查
