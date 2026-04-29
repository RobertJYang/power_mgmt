*openUBMC 支持注册固件生效任务时携带固件信息及注册固件时携带生效条件功能详细设计说明书*

<table>
    <tr>
        <td>所属SIG组:</td>
        <td>hardware_sig</td>
    </tr>
    <tr>
        <td>落入版本:</td>
        <td>26.5</td>
    </tr>
    <tr>
        <td>设计人员:</td>
        <td>付明权</td>
    </tr>
    <tr>
        <td>日期:</td>
        <td>2026.4.26</td>
    </tr>
</table>

**Copyright © 2025 openUBMC Community**

您对&quot;本文档&quot;的复制，使用，修改及分发受木兰宽松许可证, 第2版协议(以下简称&quot;MulanPSL2&quot;)的约束。
为了方便用户理解，您可以通过访问<https://license.coscl.org.cn/MulanPSL2>了解MulanPSL2的概要 (但不是替代)。
MulanPSL2的完整协议内容您可以访问如下网址获取：<https://license.coscl.org.cn/MulanPSL2>。

**改版记录**

<table>
    <tr>
        <th>日期</th>
        <th>修订版本</th>
        <th>修订描述</th>
        <th>作者</th>
        <th>审核</th>
    </tr>
    <tr>
        <td>xxx</td>
        <td>xxx</td>
        <td>xxx</td>
        <td>xxx</td>
        <td>xxx</td>
    </tr>
    <tr>
        <td>xxx</td>
        <td>xxx</td>
        <td>xxx</td>
        <td>xxx</td>
        <td>xxx</td>
    </tr>
</table>

**List of abbreviations**  **缩略语清单** ：

<table>
    <tr>
        <th>Abbreviations 缩略语</th>
        <th>Full spelling 英文全名</th>
        <th>Chinese explanation 中文解释</th>
    </tr>
    <tr>
        <td>xxx</td>
        <td>xxx</td>
        <td>xxx</td>
    </tr>
    <tr>
        <td>xxx</td>
        <td>xxx</td>
        <td>xxx</td>
    </tr>
</table>

[TOC]

# 1.功能分析
## 1.1 功能背景
<!-- 描述该需求的来源或背景，比如：支撑XXX功能、XXX优化等；以及该需求对用户（含组件）带来什么具体价值，如果没有该需求，对用户（含组件）带来什么损失； -->
1、固件管理为支持redfish接口查询待生效固件信息，需要在注册固件生效任务时携带信息。
2、某客户希望支持升级和生效合并的升级流程，需要在注册可升级固件时携带生效信息。

## 1.2 功能描述
<!-- 描述该需求交付的整体功能，主要实现XXX功能，解决XXX问题，明确方案如何实现 -->
1、固件注册生效任务时携带如下信息：1）当前固件的版本号；2）待生效固件与固件清单的匹配信息（用以和固件清单资源匹配来获取关联设备信息）
2、注册固件生效信息时，需要注册固件的生效条件，用于在升级信号下发前，判断是否满足升级条件。

## 1.3 功能场景
<!-- 描述该需求的业务使用场景，内容包括：
1) 场景出发条件及对象：什么角色/工具/接口等在什么具体情况下使用该特性，使用对象技能如何？
2) 使用时间及频度
3) 描述该特性主要有哪些场景、子场景及关键任务操作 -->
1、注册固件生效任务携带固件版本号和固件匹配信息<br>
2、注册可升级固的件生效条件信息

## 1.4 功能列表
<!-- 描述该需求交付的功能列表，内容包括：列出功能详细描述，标题、描述。 -->
| 功能编号 | 功能标题 | 功能描述 |
| ------- | ------- | -------- |
| 1 | 支持注册固件生效任务携带固件版本号和固件匹配信息 | 注册固件生效任务携带固件版本号和固件匹配信息 |
| 2 | 支持注册可升级固的件生效条件信息 | 注册可升级固的件生效条件信息 |


# 2.功能设计
## 2.1 总体方案分析
<!-- 描述该方案的总体设计（注：相关输出方案可同步刷新到各组件仓） -->

### 2.1.1 方案详细设计
#### 2.1.1.1 方案概述
<!-- 描述该方案的整体实现，内容包括：涉及的关键点，实现策略等 -->
1、注册固件生效任务携带固件版本号和固件匹配信息
当组件进行固件升级操作时，需要在固件升级的process阶段将本次升级执行了升级动作的固件信息保存下来。在固件升级的finish阶段，如果判断需要注册生效任务，则取出process阶段保存的信息，在注册生效任务新增注册固件版本号和固件匹配信息，把这些信息提供给基础服务。

2、注册可升级固的件生效条件信息
在注册组件固件信息，如果固件是可升级固件，在注册固件时，把固件生效条件信息携带上

#### 2.1.1.2 开发视图
<!-- 开发视图面向系统开发及软件管理，描述系统代码结构，构建结构的视图，主要解决系统技术实现和开发的问题，它依托逻辑视图，描述代码、构建结构 -->
```mermaid
graph TB
  %% 开发视图（简化）：只强调关键参与方与关键接口/数据
  subgraph UI[BMC前台]
    UI1[固件升级界面/北向入口]
  end

  subgraph FW[基础服务（firmware_mgmt）]
    FW1[固件升级编排/状态机]
    FW2[注册固件信息接口<br/>FirmwareInventory.Add<br/>（可携带ActiveCondition）]
    FW3[注册生效任务接口<br/>（携带固件信息）<br/>ComponentID/SubComponentID/TargetUIDs/TargetVersion/Targets]
  end

  subgraph SUB[子系统组件]
    SUB1[固件升级实现<br/>prepare/process/finish/active]
    SUB2[注册固件信息调用方]
    SUB3[注册生效任务调用方]
  end

  UI1 -->|触发升级| FW1
  FW1 -->|阶段回调| SUB1
  SUB1 --> SUB2
  SUB2 -->|调用Add注册固件信息| FW2
  SUB1 --> SUB3
  SUB3 -->|必要时注册生效任务| FW3
```


#### 2.1.1.3 运行视图
<!-- 运行视图面向系统运行，描述系统启动过程、运行期交互的视图，主要解决系统运行期交互，描述各可执行交付件在运行期的交互关系 -->
```mermaid
sequenceDiagram
    autonumber
    participant fw as 基础服务（firmware_mgmt）
    participant sub as 子系统组件

    fw->>sub: 触发固件升级（prepare）
    Note over sub: 初始化本次升级上下文（沿用现有逻辑）
    sub-->>fw: prepare结果

    fw->>sub: 执行固件升级（process）
    Note over sub: 完成升级；记录本次升级涉及的固件信息
    sub-->>fw: process结果

    fw->>sub: 收尾处理（finish）
    alt 需要立即生效（不注册生效任务）
        Note over sub: 沿用现有生效路径
        sub-->>fw: finish结果
    else 不能立刻生效（需要注册生效任务）
        sub->>fw: 注册生效任务（携带固件信息）<br/>ComponentID / SubComponentID / TargetUIDs / TargetVersion / Targets
        Note over fw: 基础服务持久化任务，并用于后续生效编排
        fw-->>sub: 注册结果
        sub-->>fw: finish结果
    end

    fw->>sub: 后续状态推进（active）
    Note over sub: 沿用现有逻辑
    sub-->>fw: active结果
```

### 2.1.2 内部依赖分析
<!-- 是否涉及与其他组件接口依赖，如果涉及需要确认当前是否已完成，是否匹配当前需求开发诉求 -->
不涉及

### 2.1.3 外部依赖分析
<!-- 是否涉及与平台SDK的依赖关系 -->
不涉及

### 2.1.4 北向接口分析
<!-- 需要分析当前功能是否有以下接口影响，如果有影响，则需要具体的补充影响点。其中注意点如下：
（1）如果有新增IPMI接口，请排查代码中IPMI命令注册的过滤字段，是否完全和IPMI命令的定义一致？
（2）新增一个接口时，需要咨询SIG组是否还有其他的接口受影响 -->
| 特性 | SNMP | CLI | WEB | KVM_VMM | IPMI(RMCP/RMCP+) | HMM | Redfish |
| ---- | ---- | ---- | --- | ------ | ---------------- | --- | ------- |
| 支持注册固件生效任务携带固件版本号和固件匹配信息 | NA | NA | NA | NA | NA | NA | NA |
| 支持注册可升级固的件生效条件信息 | NA | NA | NA | NA | NA | NA | NA |

### 2.1.5 兼容性分析
<!-- 当前的功能对现有在网的功能是否有影响，具体的影响点进行分析之后输出影响分析表格 -->
不涉及

### 2.1.6 定制化接口分析
<!-- 如果支持定制化设置，则需要给出定制化时的默认值（空定制化项条件下的设置值），如果涉及到定制化接口变更或新增，注意定制化接口文档需配套修改。注意定制化默认值变更对白牌包的影响 -->
不涉及

### 2.1.7 导入导出分析
<!-- 如果支持导入导出的配置，则需要分析导入导出的schema。 -->
不涉及

### 2.1.8 传感器分析
<!-- 如果需要新增传感器，则需要提前登记和评审新增的传感器要素。新增传感器评审需要上SIG-Interface进行评审 -->
不涉及

### 2.1.9 精准告警事件分析
<!-- 如果需要新增事件，则需要提前登记和评审新增的时间要素 -->
不涉及

### 2.1.10 系统锁定分析
<!-- 对外的接口或者命令是否支持系统锁定 -->
不涉及

### 2.1.11 用例场景分析
<!-- 以表格的形式输出该需求涉及的用例场景 -->
|用例编号|	场景|	预期|
|---|---|---|
|1|	查看CPLD固件注册的生效条件| 资源树正常查看固件生效条件|
|2|	查看MCU固件注册的生效条件| 资源树正常查看固件生效条件|
|3|	查看VRD固件注册的生效条件| 资源树正常查看固件生效条件|
|4|	查看SR固件注册的生效条件| 资源树正常查看固件生效条件|
|5|	查看Retimer固件注册的生效条件| 资源树正常查看固件生效条件|
|6|	查看FPGA固件注册的生效条件| 资源树正常查看固件生效条件|
|7|	查看Driver固件注册的生效条件| 资源树正常查看固件生效条件|
|8|	查看Raid固件注册的生效条件| 资源树正常查看固件生效条件|
|9|	查看网卡固件注册的生效条件(打桩包)| 资源树正常查看固件生效条件|
|10|查看电源固件注册的生效条件| 资源树正常查看固件生效条件|
|11|升级硬盘固件，查看固件信息| 成功查看待生效固件版本号|
|12|升级CPLD固件，查看固件信息| 成功查看待生效固件版本号|
|13|升级MCU固件，查看固件信息| 成功查看待生效固件版本号|
|14|升级FPGA固件，查看固件信息| 成功查看待生效固件版本号|
|15|升级电源固件，查看固件信息| 成功查看待生效固件版本号|
|16|升级VRD固件，查看固件信息| 成功查看待生效固件版本号|

## 2.2 非功能质量属性设计
### 2.2.1 扩展性分析
<!-- 考虑后续新增类似功能可以很好地扩展 -->
不涉及

### 2.2.2 重用性分析
<!-- 是否为通用处理方式、接口，如果是得考虑重用性 -->
不涉及

### 2.2.3 可测试性分析
<!-- 此需求如何验证，是否可直接验证，or通过XXX功能覆盖验证，or需要单独怎加测试接口验证 -->
可通过固件升级及北向接口进行验证

### 2.2.4 资料分析
<!-- 是否涉及资料修改 -->
不涉及

### 2.2.5 资源使用分析
<!-- 新增线程、内存分配、模型属性名长度是否合理，CPU占用率是否会激增，Flash中新增文件是否合理（频繁读写Flash会大幅缩短emmc寿命）；是否涉及消息队列，如果涉及请检查是否存在某些场景下消息队列会满导致消息丢失，例如大量消息发送到队列且处理消息需要耗费较长时间的场景。 -->
不涉及

### 2.2.6 可靠性分析
 | 编号 | 场景 | 问题描述 | 可靠性影响 | 问题级别 | 建议解决方案/需求 | 讨论结果 | 跟踪人 | 备注 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 固件升级，固件包为旧版本，无Version字段 | 解析cfg文件时，无法获取Version属性 | 注册生效任务时，版本号字段为nil | 一般 | 为nil时将空字符串注册给基础服务，由基础服务对该情况进行处理。


### 2.2.7 安全性分析
| 安全合规项 | 是否涉及 | 现有的防护措施 |
| --- | --- | --- |
| 访问控制（通道、文件权限、用户权限、查询权限、配置权限、接口权限） | 不涉及 |  |
| 敏感数据 | 不涉及 |  |
| 日志（操作日志、维护日志、安全日志、运行日志） | 不涉及 |  |
| 文档 | 不涉及 |  |
| 加密及算法 | 不涉及 |  |
| 新增关键资源（密钥、证书、关键配置）备份、恢复 | 不涉及 |  |
| 新增对外接口入参校验 | 不涉及 |  |
| 新增开源及三方软件引入 | 不涉及 |  |
# 3.功能实现
<!-- 通过表格、流程图、简明文字描述提供，力求容易看懂、容易实现，详细描述细节。 -->
## 3.1【功能编号】支持注册固件生效任务携带固件版本号和固件匹配信息
### 3.1.1 功能实现设计
当组件进行固件升级操作时，需要在固件升级的process阶段将本次升级执行了升级动作的固件信息保存下来。在固件升级的finish阶段，如果判断需要注册生效任务，则取出process阶段保存的信息，在注册生效任务新增注册固件版本号和固件匹配信息，把这些信息提供给基础服务。

### 3.1.2 功能详细设计
在process阶段中，当固件升级处理成功之后，将升级成功的固件信息保存下来，固件的component_id、component_id_ex、uid暂存下来。

在finish阶段中，如果判断当前固件不能立刻生效，需要注册生效任务，则在注册生效任务的流程中新增ComponentID、SubComponentID、TargetUIDs、TargetVersion、Targets属性注册给基础服务

```mermaid
flowchart TD
  S([开始：一次固件升级流程]) --> P[process阶段：执行升级]
  P --> C1[升级过程中：按实际升级动作实时记录/暂存升级成功固件对象信息<br/>component_id、component_id_ex、uid（以及target_version/匹配信息如有）]
  C1 --> C2{固件升级成功？}
  C2 -->|否| E1([返回失败/终止])
  C2 -->|是| F[finish阶段：收尾]
  F --> D{是否需要立即生效？}
  D -->|是| A1([走现有立即生效逻辑并结束])
  D -->|否| R1[获取process阶段记录的固件信息集合]
  R1 --> R2[组装注册参数：<br/>ComponentID / SubComponentID / TargetUIDs / TargetVersion / Targets]
  R2 --> R3[调用基础服务：注册生效任务]
  R3 --> A2([结束：等待基础服务后续编排生效])
```


### 3.1.3 开发者测试
<!--
增加模块接口：以活动图/流程图等形式明确模块内处理流程，针对模块处理流程中的分支进行覆盖
修改模块接口处理流程：覆盖修改影响流程分支
-->
DT设计参考：
| 组件名 | 用例类型 | 测试用例描述 | 用例名称 | 预置条件 | 操作步骤 | 预期结果 |
| --- | --- | --- | --- | --- | --- | --- |
| firmware_mgmt | IT | 测试BMC固件更新生效状态 | test_update_bmc_active_status | 状态机为parallel_upgrading | 1.更新固件生效资源<br/>2.访问bmc.kepler.firmware_mgmt下/bmc/kepler/UpdateService/FirmwareActive/BMC接口<br/>3.查看/bmc/kepler/UpdateService/FirmwareActive中生效对象生效信息<br/>4.查看/bmc/kepler/UpdateService/FirmwareActive/BMC下bmc.kepler.UpdateService.FirmwareActiveInfo中生效信息 | 1.更新成功<br/>2.访问成功<br/>3.查询到bmc生效资源<br/>4.bmc生效信息：'FirmwareId'='BMC', 'FirmwareType'='BMC', 'ActiveStatus'='Ready' |
#### 3.1.3.1 单元测试
<!-- UT，主要是功能单元测试，测试对象是功能单元接口。UT测试设计要从黑盒（功能）角度设计，从输入(I)、处理（B）、预期输出（O）的角度进行用例分析设计，测试覆盖率仅作为反馈，用于分析哪些功能场景没有覆盖到，从而指导测试设计优化并补充测试用例 -->
| 组件名 | 用例类型 | 测试用例描述 | 用例名称 | 预置条件 | 操作步骤 | 预期结果 |
| --- | --- | --- | --- | --- | --- | --- |
| 子系统组件 | UT | 延迟生效场景：注册生效任务携带固件信息字段齐全 | test_register_active_task_with_firmware_info | Mock基础服务注册接口；准备一次“升级成功固件对象信息”与“固件包Version（可选）” | 触发升级流程，使finish阶段走“需要注册生效任务”分支 | 注册接口被调用；入参包含：ComponentID、SubComponentID、TargetUIDs、TargetVersion、Targets（Version缺省时允许为空），且与升级成功固件对象匹配 |
| 子系统组件 | UT | 立即生效/版本缺失兼容：不注册任务或TargetVersion可为空 | test_no_active_task_or_empty_version_compatible | Mock基础服务注册接口；分别构造：1）立即生效场景；2）延迟生效但固件包无Version字段场景 | 触发升级流程并进入finish阶段 | 1）立即生效：不调用注册生效任务接口；2）延迟生效且无Version：注册接口被调用且TargetVersion为空/缺省（由基础服务兜底处理） |



#### 3.1.3.2 集成测试
<!-- IT，主要是组件/模块内的集成测试，测试对象是模块/组件接口。IT测试设计将模块/组件当作黑盒测试，IT测试用例中禁止对组件/模块内部代码打桩，如果确实有少量场景难以构造，可以考虑在测试框架中统一打桩并提供接口供测试用例调用构造场景。
说明：API测试属于IT，其测试对象是微服务接口。
PCST，是指PC上的服务集成测试，测试对象是功能需求。PCST测试设计，要覆盖正常功能、异常功能和交叉功能，采用灰盒 -->
无
<!-- 通过表格、流程图、简明文字描述提供，力求容易看懂、容易实现，详细描述细节。 -->


## 3.2【功能编号】支持注册可升级固的件生效条件信息
### 3.2.1 功能实现设计
在注册组件固件信息，如果固件是可升级固件，在注册固件时，把固件生效条件信息携带上。

### 3.2.2 功能详细设计
组件在调用firmware_mgmt组件资源树协作接口bmc.kepler.UpdateService.FirmwareInventory下Add方法注册组件固件信息时，增加属性ActiveCondition，描述固件生效的条件。

**资源path：** /bmc/kepler/UpdateService/FirmwareInventory/:Id
**资源interface：** bmc.kepler.UpdateService.FirmwareInfo
**变化类型：**  新增资源协作接口属性
| 属性名称	| 签名	| 只读	| 变化通知| 	属性描述	| 取值范围	| 访问权限	| 属性来源	| 持久化类型	| 易变属性| 
| ---	| ---	| ---	| ---| 	---	| --- | ---	| --- | ---	| --- | 
| ActiveCondition	| s	|true	|false|	属性描述：固件的生效条件|	None、PowerOff、PowerOn、ResetBMC、ResetTargetDevice|	R：ReadOnly	|各固件下游组件启动时注册	|无需持久化|	false

各组件注册及使用数据对应如下：
| 组件名 | 升级固件 | 生效条件 | 映射关系 |
| --- | --- | --- | --- |
| power_mgmt | psu | PsuSlot.ValidCondition | 0:None, 1：PowerOff |
| general_hardware | dpu cpld | None  | None |
| general_hardware | dpu mcu | None | None |
| general_hardware | dpu vrd | None | None |
| general_hardware | retimer | None | None |
| general_hardware | sr | None | None |
| general_hardware | cpld | LogicFirmware.ValidCondition  | 3:ResetBMC, 其它: PowerOff |
| general_hardware | fpga | LogicFirmware.UpgradeType  | JTAG：PowerOff, 其它：None |
| general_hardware | mcu | PowerOff/None  | mcu_object.active_mode == 1:PowerOff, 其它:None |
| general_hardware | mcu子组件 | PowerOff | PowerOff |
| storage | controller | None | None |
| storage | drive | ResetTargetDevice | ResetTargetDevice |
| network_adapter | nic | PowerOff | PowerOff |


### 3.2.3 开发者测试
<!--
增加模块接口：以活动图/流程图等形式明确模块内处理流程，针对模块处理流程中的分支进行覆盖
修改模块接口处理流程：覆盖修改影响流程分支
-->
DT设计参考：
| 组件名 | 用例类型 | 测试用例描述 | 用例名称 | 预置条件 | 操作步骤 | 预期结果 |
| --- | --- | --- | --- | --- | --- | --- |
| firmware_mgmt | IT | 测试BMC固件更新生效状态 | test_update_bmc_active_status | 状态机为parallel_upgrading | 1.更新固件生效资源<br/>2.访问bmc.kepler.firmware_mgmt下/bmc/kepler/UpdateService/FirmwareActive/BMC接口<br/>3.查看/bmc/kepler/UpdateService/FirmwareActive中生效对象生效信息<br/>4.查看/bmc/kepler/UpdateService/FirmwareActive/BMC下bmc.kepler.UpdateService.FirmwareActiveInfo中生效信息 | 1.更新成功<br/>2.访问成功<br/>3.查询到bmc生效资源<br/>4.bmc生效信息：'FirmwareId'='BMC', 'FirmwareType'='BMC', 'ActiveStatus'='Ready' |
#### 3.2.3.1 单元测试
<!-- UT，主要是功能单元测试，测试对象是功能单元接口。UT测试设计要从黑盒（功能）角度设计，从输入(I)、处理（B）、预期输出（O）的角度进行用例分析设计，测试覆盖率仅作为反馈，用于分析哪些功能场景没有覆盖到，从而指导测试设计优化并补充测试用例 -->
| 组件名 | 用例类型 | 测试用例描述 | 用例名称 | 预置条件 | 操作步骤 | 预期结果 |
| --- | --- | --- | --- | --- | --- | --- |
| power_mgmt | UT | 生效条件映射：PSU场景覆盖 | test_valid_condition_mapping_power_mgmt_psu | 构造PSU可升级固件对象，分别覆盖典型输入与默认输入 | 调用注册固件信息接口 | 注册信息中生效条件按映射规则计算正确 |
| general_hardware  | UT | 生效条件映射：子系统场景覆盖| test_valid_condition_mapping_subsystem | 构造子系统对应固件对象，分别覆盖典型输入与默认输入 | 调用注册固件信息接口 | 注册信息中生效条件按映射规则计算正确 |
| storage | UT | 生效条件映射：存储场景覆盖 | test_valid_condition_mapping_storage | 构造drive/controller固件对象，覆盖典型输入与默认输入 | 调用注册固件信息接口 | 注册信息中生效条件按映射规则计算正确 |
| network_adapter | UT | 生效条件映射：网卡场景覆盖 | test_valid_condition_mapping_network_adapter | 构造nic固件对象 | 调用注册固件信息接口 | 注册信息中生效条件按映射规则计算正确 |



#### 3.2.3.2 集成测试
<!-- IT，主要是组件/模块内的集成测试，测试对象是模块/组件接口。IT测试设计将模块/组件当作黑盒测试，IT测试用例中禁止对组件/模块内部代码打桩，如果确实有少量场景难以构造，可以考虑在测试框架中统一打桩并提供接口供测试用例调用构造场景。
说明：API测试属于IT，其测试对象是微服务接口。
PCST，是指PC上的服务集成测试，测试对象是功能需求。PCST测试设计，要覆盖正常功能、异常功能和交叉功能，采用灰盒 -->
无
