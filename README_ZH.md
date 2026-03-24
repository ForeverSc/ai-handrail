<h1 align="center">AI Handrail（AI 扶手）</h1>
<p align="center">老项目的“适老化改造”：让 Vibe Coding 在老项目中更安全、可靠。</p>
<p align="center">
  <span>中文</span> · <a href="https://github.com/ForeverSc/ai-handrail/blob/main/README.md">English</a>
</p>

## 项目简介
**AI Handrail** 是一套面向老项目的 Skill，旨在让 Vibe Coding 更安全、可靠地落地。

它不负责一键重写老项目，而是先把老项目改造成一个更适合 AI 协作的系统：

- 先让 AI **基于真实代码和真实依赖理解项目**
- 再把隐性知识**沉淀成可复用文档**
- 然后补上**测试、契约等安全护栏**
- 最后才进入**小步、可验证、可回退的改造流程**

### 为什么需要“适老化”？
老项目像住了很多年的房子： 哪个开关控制哪盏灯、哪扇门要抬一下才能关上、哪根线不能碰，往往只有老维护者知道。 
如果直接让 AI 上手，它很容易把“看起来多余”的东西删掉，把“看起来过时”的实现换掉，最后把核心链路改坏

| 老项目的现实 | 没做适老化，AI 会怎样 |
|------------|-------------------|
| 项目太大，没法一次看完 | 脑补没读过的代码结构 |
| 业务上下文只在老员工脑子里 | 按自己的理解“优化”业务逻辑 |
| 依赖版本还是五年前的 | 用最新版 API 写代码，编译都过不了 |
| 没有测试，没有文档 | 改一行代码，核心链路挂了都不知道 |
| 知识只存在聊天记录里 | 下次对话，又从零开始 |
| 大刀阔斧式重构 | 核心流程很容易就坏了 |

## 安装

### Claude Code（插件方式）

```bash
# 添加 marketplace（一次性）
/plugin marketplace add ForeverSc/ai-handrail

# 安装插件
/plugin install ai-handrail@ai-handrail
```

或从本地安装：

```bash
git clone https://github.com/ForeverSc/ai-handrail.git
cd ai-handrail
/plugin install .
```

### Codex

```bash
git clone https://github.com/ForeverSc/ai-handrail.git ~/.codex/ai-handrail
mkdir -p ~/.agents/skills
ln -s ~/.codex/ai-handrail/skills ~/.agents/skills/ai-handrail
```

详见 [`.codex/INSTALL.md`](.codex/INSTALL.md)。

### Cursor

```bash
git clone https://github.com/ForeverSc/ai-handrail.git ~/.cursor/ai-handrail
```

`.cursor-plugin/plugin.json` 会被自动检测。

### 手动安装（任何支持 SKILL.md 的工具）

将 `skills/` 目录复制到工具的 skill 发现路径下。

## 快速上手

**方式 A：引导式（推荐）**
1. 使用上面的任一方式安装 AI Handrail
2. 打开你的老项目
3. 说 "帮我对这个项目进行AI改造"
4. 跟着提示走，编排器会自动完成后续流程

**方式 B：手动**
1. 使用上面的任一方式安装 AI Handrail
2. 打开你的老项目
3. 对一个业务域或核心链路运行 `legacy-discovery`
4. 按工作流依次推进

## 五个 Skill

| Skill | 用途 |
|-------|------|
| `legacy-kickstart` | **一键引导式改造** — 扫描项目、生成改造计划、自动串联执行阶段 0-2 |
| `legacy-discovery` | 看懂项目，不动代码 |
| `legacy-doc-bootstrap` | 把隐性知识变成 AI 能读的文档 |
| `legacy-safety-rails` | 补测试、锁契约、备回滚 |
| `legacy-refactor-plan` | 拆成小任务，逐个验证，逐个上线 |

## 工作流

```text
一键入口（推荐）→ legacy-kickstart      编排下面的完整流程

阶段 0：摸底    → legacy-discovery        看懂项目，不动代码
阶段 1：建档    → legacy-doc-bootstrap    把隐性知识变成 AI 能读的文档
阶段 2：装护栏  → legacy-safety-rails     补测试、锁契约、备回滚
阶段 3：改造    → legacy-refactor-plan    拆成小任务，逐个验证，逐个上线
```

## 自动化钩子：真正的“扶手”

安装插件后，AI 在编码过程中会被**自动提醒**：

```text
AI 开始新会话
  └→ [session-start] 检测到项目文档 → 注入上下文：“先读文档再改代码”

AI 准备改文件
  └→ [pre-edit-guard] 检查相关文档和测试护栏 → 不满足条件就阻断编辑

AI 改完文件
  └→ [post-edit-verify] 自动检测测试工具 → 提醒：“跑一下测试，确认没搞坏东西”
```

即使是全新对话、零历史上下文，钩子也能保证 AI 遵守安全规程。
知识不再靠 AI“记住”，而是**焊在工作流里**。

## 风险标签系统

每个模块都会被打上标签，AI 一看就知道能不能碰：

| 标签 | 含义 | AI 应该怎么做 |
|------|------|-------------|
| `P0-CRITICAL` | 核心营收/安全链路 | 最高警戒，改动必须人工审批 |
| `HIGH-RISK` | 复杂、脆弱、测试不足 | 先补测试再碰 |
| `LEGACY-SEALED` | 封存区域 | 没有明确授权不许动 |
| `SAFE-TO-EXTRACT` | 低耦合，适合抽离 | 可以安全改造的区域 |
| `DOC-MISSING` | 缺文档 | 先补文档再改代码 |
| `TEST-MISSING` | 缺测试 | 先补测试再改代码 |
| `HUMAN-REVIEW` | 需要人工确认 | 停下来，问人 |
| `DEAD-CODE` | 死代码 | AI 分析时降低优先级，不要删 |
| `CIRCULAR-DEP` | 循环依赖 | 抽离前必须先打破循环 |
| `HOTSPOT` | 高频修改 + 高复杂度 | Bug 最多的地方，最先补测试 |

## 七条铁律

1. **渐进分析** — 禁止一次性扫描整个大项目
2. **二八法则** — 先识别和保护 P0 核心链路
3. **锁文件即真相** — 用项目真实的依赖版本，不要想当然套最新文档
4. **项目代码即参考** — 已有实现比外部示例更可信
5. **先装护栏后动刀** — 测试、观测、灰度、回滚方案全到位了才允许重构
6. **人工卡点不可省** — 业务规则不清楚就停下来问人
7. **每次改动可验证、可回退、可追溯**

## 关键技术

| 技术 | 阶段 | 做什么 |
|------|------|--------|
| **接缝识别** | 摸底 | 找到安全的改造切入点，不用硬拆 |
| **知识考古** | 摸底 | 从 git 历史中挖出高频修改文件和决策背景 |
| **死代码检测** | 摸底 | 排除干扰项，让 AI 分析时不被无用代码误导 |
| **特征化测试** | 装护栏 | 把代码“实际行为”拍成快照，包括那些下游依赖的 bug |
| **契约优先** | 装护栏 | 用 schema 锁死接口边界，改内部不影响外部 |
| **防腐层** | 改造 | 在新旧代码之间加隔离层，互不污染 |
| **绞杀者模式** | 改造 | 新代码和老代码并行跑，流量逐步切换 |

详见 [`docs/methodology.md`](docs/methodology.md)。

## 文档模板

`templates/` 目录下提供了即用的文档模板，每个 skill 会引用对应的模板进行输出。

## License

MIT
