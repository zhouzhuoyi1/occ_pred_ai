---
name: mermaid-flowchart
version: 1.0
description: 根据用户描述的流程步骤，生成风格统一、排版紧凑的 Mermaid 流程图
author: cc
---

# Mermaid 流程图绘制 Skill

## 适用场景

将文字描述的业务流程、迭代闭环、决策判断等，转化为清晰美观的 Mermaid 流程图。

## 核心风格规则

### 1. 布局

- 默认使用 `flowchart TD`（自顶向下）
- 仅在用户明确要求横向时改为 `flowchart LR`

### 2. 箭头语法

| 语义       | 语法           | 说明                     |
| ---------- | -------------- | ------------------------ |
| 主路径     | `==>`          | 粗箭头，视觉上突出主线   |
| 回路/分支  | `-->`          | 细箭头，区分次级路径     |
| 带标签箭头 | `==>\|是\|` 或 `-->\|否\|` | 标签放中间，不要用 `-- text ==>` 混合语法 |

> **常见错误**：`E -- 是 ==> F` 会报 Parse Error，必须写成 `E ==>|是| F`

### 3. 节点形状

| 类型   | 语法         | 用途             |
| ------ | ------------ | ---------------- |
| 圆角矩形 | `([...])`   | 开始 / 结束节点  |
| 矩形   | `[...]`      | 普通步骤节点     |
| 菱形   | `{...}`      | 判断 / 决策节点  |

### 4. 文字风格

- **简洁优先**：步骤节点每个词都有信息量，不堆砌
- **判断框极简**：只放核心问题，如 `达标?`、`合理?`、`符合?`
- **换行**：用 `<br/>` 分行，每行不超过 10 字
- **不加 emoji**：除非用户明确要求

### 5. 全局配置（init）

每个图顶部必须加 init 指令，控制间距和主题：

```
%%{init: {'flowchart': {'nodeSpacing': 10, 'rankSpacing': 20, 'diagramPadding': 10}, 'theme': 'base', 'themeVariables': {'nodeBorder': '#cbd5e1', 'clusterBkg': '#fff'}}}%%
```

| 参数            | 值  | 说明               |
| --------------- | --- | ------------------ |
| nodeSpacing     | 10  | 同层节点横向间距   |
| rankSpacing     | 20  | 层间纵向间距       |
| diagramPadding  | 10  | 图与画布边距       |

### 6. 配色方案（classDef）

```
classDef startEnd fill:#6366f1,color:#fff,stroke:#4f46e5,stroke-width:2px
classDef step fill:#f8fafc,color:#1e293b,stroke:#cbd5e1,stroke-width:1px
classDef decision fill:#fbbf24,color:#1e293b,stroke:#f59e0b,stroke-width:2px,padding:0px,font-size:12px
```

| 样式类     | 用途        | 视觉效果           |
| ---------- | ----------- | ------------------ |
| startEnd   | 开始/结束   | 靛蓝底白字         |
| step       | 普通步骤    | 浅灰底深字，干净   |
| decision   | 判断框      | 琥珀黄底深字，紧凑 |

- decision 使用 `padding:0px` 和 `font-size:12px` 缩小菱形框
- 如需高亮某个步骤（如监督节点），可复用 decision 样式或单独定义

### 6. 循环逻辑模板

带判断的迭代闭环是常见模式，标准写法：

```mermaid
%%{init: {'flowchart': {'nodeSpacing': 10, 'rankSpacing': 20, 'diagramPadding': 10}, 'theme': 'base', 'themeVariables': {'nodeBorder': '#cbd5e1', 'clusterBkg': '#fff'}}}%%
flowchart TD
    START([开始]) ==> A["1. 第一步"]
    A ==> B["2. 第二步"]
    B ==> C{"达标?"}
    C -->|否| A
    C ==>|是| END([结束])

    classDef startEnd fill:#6366f1,color:#fff,stroke:#4f46e5,stroke-width:2px
    classDef step fill:#f8fafc,color:#1e293b,stroke:#cbd5e1,stroke-width:1px
    classDef decision fill:#fbbf24,color:#1e293b,stroke:#f59e0b,stroke-width:2px,padding:0px,font-size:12px

    class START,END startEnd
    class A,B step
    class C decision
```

关键点：
- 主路径用 `==>`，回路用 `-->`
- 判断后 `否` 回到需要调整的步骤，`是` 继续前进
- class 声明放在图末尾

## 绘制流程

1. **解析步骤**：从用户描述中提取步骤、判断点、循环关系
2. **编号+提炼**：给步骤编号，精炼文字
3. **构图**：确定开始→步骤→判断→结束/循环的拓扑
4. **输出 Mermaid**：按上述风格规则生成代码
5. **迭代**：根据用户反馈调整（配色、文字、布局）

## 注意事项

- 每个图顶部必须加 `%%{init:...}%%` 指令控制间距
- Mermaid 中 `-- text ==>` 是非法语法，标签只能用 `|text|` 包裹
- 节点 ID 不要用中文，文字放方括号/花括号内
- 如果步骤超过 7 个，考虑是否可以合并，保持图的可读性
- 保持同一对话内多张图的风格一致
