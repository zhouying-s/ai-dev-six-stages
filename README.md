# ai-dev-six-stages

一个 **Agent Skill**：把软件开发的六个检查点（Brainstorm → Design → Plan → Execute → Verify → Ship）变成 AI 编码 Agent 可以遵守的行为约束、产物（Artifact）和门禁（Gate）。

它是纯 Markdown + YAML frontmatter 的技能包，不含可执行代码、不联网、不绑定厂商或技术栈。支持 Agent Skills 开放规范的编码 Agent 都能直接读取；不支持的也可降级为规则文件或系统提示使用。

> 提炼自 czm 的《从 AI 写代码到 AI 工作流》与 Matt Pocock 的六个最小 stage skill。原文见文末「来源与致谢」。

---

## 1. 这是什么

### 要解决的问题

同一个模型，一句「给列表页加个导出 Excel」丢过去，十分钟就能出 PR，但导出列对不上、十万行卡死服务、没有权限校验、测试只覆盖理想路径——**能编译、测试绿、Agent 宣布完成，三件事都是真的，交付仍然失败**。差距不在模型，而在所有没对齐的地方都被 AI 顺手补成了默认答案。

核心主张是 **Agent = Model + Harness**：智能由模型提供，可靠性由模型之外的工具、上下文、状态和约束决定。所以要把「已确认的事实」写进 Artifact，把「什么时候可以继续」写进 Gate，而不是留在聊天上下文里。

### 六个检查点

| 阶段 | 要回答的问题 | 主要 Artifact | 通过 Gate |
|---|---|---|---|
| Brainstorm 需求澄清 | 我们理解的是同一个问题吗？ | 目标、范围、业务规则、决策记录 | 关键取舍已由人确认 |
| Design 方案设计 | 需求怎样进入现有系统？ | Spec、ADR、测试接缝 | 边界与测试入口已确认 |
| Plan 任务规划 | 怎样拆成可独立验证的工作？ | 垂直切片、依赖、验收标准 | 每项能说明「怎样算完成」 |
| Execute 实现执行 | 怎样在短反馈里安全实现？ | 小步 Diff、测试与运行记录 | 当前切片有新鲜验证结果 |
| Verify 验证审查 | 有什么证据证明做对了？ | 测试输出、Standards/Spec 双轴审查 | Blocker 已处理 |
| Ship 交付沉淀 | 怎样发布并让后续工作接得上？ | PR、发布计划、Handoff、经验回流 | 发布与接续路径闭环 |

关键设计：

- **事实自查，决策归人**：能从代码库查到的事实自行检索；会产生业务后果的取舍交人拍板，AI 只给推荐答案。
- **一次只问一个问题**，沿决策树逐条澄清，确认达成共同理解前不写实现代码。
- **先定测试接缝（seams）**，优先复用现有、层级最高、数量最少（理想为 1 个），避免临场发明观察点。
- **垂直切片而非按技术层横切**，每个切片窄但完整穿过必要各层，能独立演示验证，装得进一个全新上下文窗口。
- **双轴独立审查**：Standards（工程规范）与 Spec（原始需求）分开报告，不合并、不重排，防止 FAIL 被 PASS 平均掉。
- **Evidence before completion**：任何「完成/通过」前必须运行验证命令并读取输出；「应该能过」不算证据。

六阶段是**风险地图，不是流水线**：任务在哪个检查点容易失控就补哪一段，发现证据与原假设冲突时回退是正常动作。

---

## 2. 兼容性与适用边界

### 所有 AI Agent 都能用吗？

**格式上可以，能力上有前提。**

`SKILL.md` + frontmatter（`name` / `description`）+ 相对路径的 `references/`、`assets/` 是开放规范（agentskills.io）。到 2026 年，Claude Code、WorkBuddy、Codex CLI、GitHub Copilot、Cursor、Gemini CLI、Antigravity CLI、Windsurf、OpenCode、Amp 等主流编码 Agent 都支持本地 SKILL.md 目录，**但各家读取的目录不同**。本 Skill 只用核心 frontmatter 字段、不写厂商专属工具名，因此跨 Agent 安全。

真正的能力前提是四条：**能读仓库文件、能运行验证命令、能写入 Artifact、允许多轮交互**。缺少任意一条，它就退化成「一段提示词」，Gate 无法被检查。只做单轮补全、无文件访问、纯问答场景不适用。

### 边界在哪里

| 维度 | 边界 |
|---|---|
| 约束强度 | Gate 是**提示级约束，不是技术强制**。需要硬保证时，用 CI、hooks、分支保护或 PR 模板把 Gate 固化到 harness 里 |
| 自动触发 | 只有解析 frontmatter 并做 Skill 发现的 harness 才会自动触发；其他需显式点名（`/<name>`、`$<name>`、或在规则文件里写明） |
| 不替代 | 项目编码规范、测试策略、CI/CD、代码审查制度、领域知识；本 Skill 只规定「何时产出什么、何时可以往前走」 |
| 不负责 | 替人做业务取舍、绑定技术栈、自动生成业务决策、单轮无状态补全 |
| 上下文成本 | SKILL.md 常驻上下文占用 token；长任务靠 Handoff 与按需读取 `references/` 控制体积 |
| 流程成本 | 第 0 步先分流：一次性脚本/低风险微调走轻量模式直接实现；只有跨模块、涉及权限/隐私/资金/迁移/兼容、需多人接力或长期维护才走完整六阶段 |

### 还能怎么优化

已经做的跨 harness 优化：纯核心 frontmatter、去掉厂商专属字段、正文用结果描述动作而非工具名、参考资料与模板全部放在技能目录内部（避免单 skill 安装断链）、新增 `references/harness-adapters.md` 与 `assets/gate-checklist.md`。

可选的下一步（欢迎 PR）：

1. **把 Gate 硬化**：提供 Claude Code hooks / GitHub Actions / PR 模板示例，让「无新鲜验证输出不放行」成为技术强制而非提示。
2. **回归评测集**：准备 3~5 个历史真实需求，装与不装各跑一次，对比返工步骤数，避免凭感觉改 prompt 越改越差。
3. **项目定制层**：把项目术语表、Artifact 落盘目录、规范来源做成可配置项，减少每次会话重复声明。
4. **版本锁定**：用 `skills-lock.json` 或 `npx skills install` 固定团队使用的提交版本。
5. **英文版 SKILL.md** 与 CI 校验（frontmatter 与目录名一致、相对路径引用存在）。
6. **与任务系统打通**：把 Slice / Gate 状态写回 issue 或 PR checklist。

---

## 3. 下载

仓库地址：`https://github.com/zhouying-s/ai-dev-six-stages`

```bash
# 方式 1：克隆（推荐，便于更新与二次开发）
git clone https://github.com/zhouying-s/ai-dev-six-stages.git
cd ai-dev-six-stages

# 方式 2：下载 ZIP 压缩包（无需 git）
# https://github.com/zhouying-s/ai-dev-six-stages/archive/refs/heads/main.zip
curl -L -o ai-dev-six-stages.zip \
  https://github.com/zhouying-s/ai-dev-six-stages/archive/refs/heads/main.zip

# 方式 3：只取单个原始文件
curl -O https://raw.githubusercontent.com/zhouying-s/ai-dev-six-stages/main/skills/ai-dev-six-stages/SKILL.md
```

**方式 4：技能包 zip（可直接导入）**

```bash
curl -L -o ai-dev-six-stages-skill.zip \
  https://github.com/zhouying-s/ai-dev-six-stages/releases/download/v1.0.0/ai-dev-six-stages-skill.zip
```

Release 页面：<https://github.com/zhouying-s/ai-dev-six-stages/releases/tag/v1.0.0>。zip 内即 `ai-dev-six-stages/SKILL.md` 加 `references/`、`assets/`，与本仓库 `skills/ai-dev-six-stages/` 一致，适合 WorkBuddy 等支持 zip 导入的技能加载器。

跨工具 CLI（`vercel-labs/skills`，需 Node.js 22.20+）：

```bash
npx skills add zhouying-s/ai-dev-six-stages --skill ai-dev-six-stages -a claude-code
npx skills add zhouying-s/ai-dev-six-stages -g          # 装到用户级，所有项目可用
npx skills list                                        # 查看已安装
npx skills update                                      # 更新
```

---

## 4. 安装到各种 Harness

### 一键安装脚本

```bash
./install.sh --list                                  # 查看支持的 harness 与路径
./install.sh --harness claude-code --scope project   # 装到当前项目
./install.sh --harness workbuddy                     # 默认：用户级
./install.sh --target ~/.agents/skills               # 自定义目标目录
./install.sh --harness codex --dry-run               # 只预览，不写入
```

脚本只做本地文件复制，可用 `--dry-run` 预览。Windows 用 Git Bash 运行即可。

### 路径速查

| Harness | 项目级 | 用户级 | 调用 |
|---|---|---|---|
| WorkBuddy | `.workbuddy/skills/ai-dev-six-stages/` | `~/.workbuddy/skills/ai-dev-six-stages/` | 自动 / `/ai-dev-six-stages` |
| Claude Code | `.claude/skills/ai-dev-six-stages/` | `~/.claude/skills/ai-dev-six-stages/` | 自动 / `/ai-dev-six-stages` |
| Codex CLI | `.agents/skills/ai-dev-six-stages/` | `~/.codex/skills/ai-dev-six-stages/` | `$ai-dev-six-stages` / `/skills` |
| GitHub Copilot | `.github/skills/ai-dev-six-stages/` | `~/.copilot/skills/ai-dev-six-stages/` | agent 模式自动 |
| Cursor | `.cursor/skills/ai-dev-six-stages/` | `~/.cursor/skills/ai-dev-six-stages/` | 自动 / `/技能名` |
| Gemini CLI | `.gemini/skills/ai-dev-six-stages/` | `~/.gemini/skills/ai-dev-six-stages/` | 自动 / `/ai-dev-six-stages` |
| Antigravity CLI | `.agents/skills/ai-dev-six-stages/` | `~/.gemini/config/skills/ai-dev-six-stages/` | 自动 / `/ai-dev-six-stages` |
| Windsurf | `.windsurf/skills/ai-dev-six-stages/` | `~/.codeium/windsurf/skills/ai-dev-six-stages/` | 规则文件常驻 |
| OpenCode | `.opencode/skill/ai-dev-six-stages/` | `~/.config/opencode/skill/ai-dev-six-stages/` | 意图识别 |
| Amp | `.agents/skills/ai-dev-six-stages/` | `~/.config/agents/skills/ai-dev-six-stages/` | 自动 |

> `.agents/skills/` 正在成为多家共用的备援路径，混用多种 Agent 时优先选它可以少维护几份拷贝。路径随各工具版本变化，以官方文档为准；完整的安装命令、降级方案与排错清单见 [`skills/ai-dev-six-stages/references/harness-adapters.md`](skills/ai-dev-six-stages/references/harness-adapters.md)。

### 手动安装（通用）

```bash
SRC=./skills/ai-dev-six-stages
mkdir -p ~/.claude/skills && cp -R "$SRC" ~/.claude/skills/ai-dev-six-stages
```

把 `~/.claude/skills` 换成上表对应目录即可。装完**重启会话或重载窗口**让工具重新扫描，然后问一句「当前有哪些技能？」确认已被发现。

### 不支持原生 Skills 的 harness

把 `SKILL.md` 内容作为规则文件或系统提示加载（Windsurf 的 `.windsurfrules`、Aider 的 `CONVENTIONS.md`、通用 `CLAUDE.md` / `AGENTS.md`）。这类文件常驻上下文，建议只保留核心原则、六阶段表和 Gate 自检，并显式声明「需要模板时读 `assets/`，需要阶段细节时读 `references/`」。

---

## 5. 怎么用

### 触发

- 原生支持的 harness：直接描述开发任务，模型按 `description` 判断是否加载；也可显式点名 `/ai-dev-six-stages`。
- 只支持规则文件的 harness：在请求里写「先读 `<path>/SKILL.md` 并按其 Gate 执行」。

### 一次完整任务的走向

```
用户：给后台列表页加个导出 Excel，按六阶段工作流做
→ 第 0 步：识别为「完整」模式（涉及权限 + 大数据量 + 长期维护）
→ Brainstorm：一次一问确认导出列、分页/异步策略、权限范围、不做什么
→ Design：读仓库与既有 ADR → 定测试接缝（接口响应 + 权限边界）→ 落盘 Spec
→ Plan：拆成「小数据量基础导出 / 大数据量异步导出 / 权限校验」三个垂直切片，附 Given-When-Then
→ Execute：每片先建验证入口 → 最小修改 → 立即验证 → 一个可回滚提交 → 送审
→ Verify：固定比较点，Standards 与 Spec 两轴独立审查，报告分开
→ Ship：发布计划 + 引用式 Handoff + 经验回流
```

### 产物放哪里

- 项目级长期材料（Spec、ADR、切片清单、验证记录）优先遵循项目已有约定目录；无约定时统一放 `docs/dev-workflow/`，并在 Handoff 里给出路径。
- 交接文档属于临时材料，放系统临时目录，避免污染项目共享事实源。
- 长任务在任意阶段中途都可以写 Handoff，不必等到 Ship。

模板见 `skills/ai-dev-six-stages/assets/`：`spec-template.md`、`tickets-template.md`、`handoff-template.md`、`gate-checklist.md`。

---

## 6. 目录结构

```
ai-dev-six-stages/
├── README.md                      # 本文档
├── LICENSE                        # MIT
├── install.sh                     # 本地安装脚本（仅复制文件）
└── skills/
    └── ai-dev-six-stages/
        ├── SKILL.md               # 技能入口：原则、边界、六阶段 Gate、跨 harness 说明
        ├── references/
        │   ├── stage-playbooks.md     # 六阶段详细手册、六个最小 Skill、案例、失控诊断表
        │   └── harness-adapters.md    # 各 harness 路径、安装命令、降级方案、排错清单
        └── assets/
            ├── spec-template.md       # Spec 七节模板
            ├── tickets-template.md    # 垂直切片与验收标准模板
            ├── handoff-template.md    # 交接文档模板
            └── gate-checklist.md      # 六阶段 Gate 自检清单
```

---

## 7. 来源与致谢

- 原文：[《从 AI 写代码到 AI 工作流 · 一次需求的两条命，和救回它的六个阶段》](https://czm15053.github.io/ai-workflow-six-stages/)（czm）
- 六个最小 stage skill 的思路来自 Matt Pocock 的 Skills（grilling / to-spec / to-tickets / implement / code-review / handoff）
- 格式遵循 [Agent Skills 开放规范](https://agentskills.io)；各 harness 路径参考各家官方文档（核对时间 2026-12）

## 8. 许可

[MIT](LICENSE) — 可自由使用、修改、分发，保留版权声明即可。

---

**English quick start**: This repo ships one Agent Skill (`skills/ai-dev-six-stages/SKILL.md`) that turns software development into six gated checkpoints: Brainstorm, Design, Plan, Execute, Verify, Ship. Clone the repo, run `./install.sh --harness <your-agent> --scope user`, restart the session, then invoke `/ai-dev-six-stages` or describe a development task. See `references/harness-adapters.md` for per-tool paths and fallback instructions for harnesses without native skill discovery.
