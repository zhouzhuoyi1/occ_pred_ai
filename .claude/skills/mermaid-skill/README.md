# Mermaid 流程图 Skill 使用说明

## 快速开始

将你的流程用自然语言描述给我，例如：

> 1. 上传代码到资源库
> 2. 同步到OSS
> 3. 训练模型
> 4. 判断指标是否达标，不达标回到1

我会按统一风格生成 Mermaid 代码，可直接粘贴到支持 Mermaid 的编辑器中渲染。

## 支持的流程类型

| 类型 | 示例 |
|------|------|
| 线性流程 | 步骤1 → 步骤2 → ... → 结束 |
| 带判断的闭环 | 步骤 → 判断 → 不达标回退 / 达标继续 |
| 多分支流程 | 判断后有多个走向 |
| 高亮节点 | 对关键监督/决策步骤用不同颜色突出 |

## 风格定制

默认风格为浅色简洁主题，你可以要求调整：

- **换配色**：如"用暗色主题"、"换蓝色系"
- **加 emoji**：如"给每个节点加emoji"
- **改布局**：如"改为从左到右"
- **高亮节点**：如"第3步用黄色高亮"

## 文件说明

```
mermaid-skill/
├── skill.md          # 核心规则文件，定义风格、语法、模板
└── README.md         # 本文件，使用说明
```

## 示例

输入：
> 1. 特征固化：FG、Sample
> 2. 新特征指标分析
> 3. 判断指标是否合理
> 4. Feature Store

输出：

```mermaid
flowchart TD
    START([开始]) ==> A["1. 特征固化<br/>FG · Sample"]
    A ==> B["2. 新特征指标分析"]
    B ==> C{"指标合理?"}
    C -->|否| A
    C ==>|是| D["3. Feature Store"]
    D ==> END([结束])

    classDef startEnd fill:#6366f1,color:#fff,stroke:#4f46e5,stroke-width:2px
    classDef step fill:#f8fafc,color:#1e293b,stroke:#cbd5e1,stroke-width:1px
    classDef decision fill:#fbbf24,color:#1e293b,stroke:#f59e0b,stroke-width:2px

    class START,END startEnd
    class A,B,D step
    class C decision
```
