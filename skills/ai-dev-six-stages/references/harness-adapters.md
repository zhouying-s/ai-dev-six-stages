# 跨 Harness 适配指南

> 路径随各工具版本演进，以官方文档为准；本表核对时间为 2026-12。安装后用「排错清单」验证是否真正加载。

## 通用契约

一个 Skill 就是一个目录，根目录必须有 `SKILL.md`（YAML frontmatter 的 `name` + `description`，正文为指令）；`references/` 与 `assets/` 通过相对路径按需引用。这是 Agent Skills 开放规范，没有运行时依赖、没有二进制、没有厂商专属 API，任何能读 Markdown 的 Agent 都能消化。

本 Skill 遵守三条跨 Agent 编写规则：

1. frontmatter 只含 `name` 与 `description`，不使用 `allowed-tools`、`disable-model-invocation` 等各工具语义不同的字段；
2. 正文用结果描述动作（"运行验证命令""把 Spec 落盘"），不写某工具专属的工具名（如 `Bash`、`Edit`）；
3. 详细资料与模板放在 `references/`、`assets/`，由正文相对路径引用，避免把长文塞进常驻上下文。

## 兼容矩阵

| Harness | 项目级目录 | 用户级目录 | 原生 SKILL.md | 调用方式 |
|---|---|---|---|---|
| WorkBuddy | `.workbuddy/skills/<name>/` | `~/.workbuddy/skills/<name>/` | 是 | 自动触发或 `/<name>` |
| Claude Code | `.claude/skills/<name>/` | `~/.claude/skills/<name>/` | 是 | 自动触发或 `/<name>` |
| OpenAI Codex CLI | `.agents/skills/<name>/`（亦认 `.codex/skills/`） | `~/.codex/skills/` 或 `~/.agents/skills/` | 是 | 自动触发、`$<name>` 或 `/skills` |
| GitHub Copilot (agent mode) | `.github/skills/<name>/`（亦认 `.claude/skills/`、`.agents/skills/`） | `~/.copilot/skills/` | 是 | 自动触发 |
| Cursor | `.cursor/skills/<name>/`（亦认 `.agents/skills/`） | `~/.cursor/skills/` | 是 | 自动触发或 `/技能名` |
| Gemini CLI | `.gemini/skills/<name>/`（亦认 `.agents/skills/`） | `~/.gemini/skills/` | 是 | 自动触发或 `/<name>` |
| Google Antigravity CLI | `.agent/skills/` 或 `.agents/skills/` | `~/.gemini/config/skills/` 或 `~/.gemini/antigravity/skills/` | 是 | 自动触发或 `/<name>` |
| Windsurf | `.windsurf/skills/<name>/` | `~/.codeium/windsurf/skills/`（不是 `~/.windsurf/`） | 部分版本 | 规则文件常驻 |
| OpenCode | `.opencode/skill/<name>/SKILL.md`（单数 `skill`） | `~/.config/opencode/skill/` | 是 | 意图识别，无 slash 命令 |
| Amp | `.agents/skills/<name>/` | `~/.config/agents/skills/` | 是 | 自动触发 |

**单一目录的最强选择**：`.agents/skills/` 正在成为多家共用的备援路径（Codex CLI 当主路径，Claude Code、Cursor、Gemini CLI、GitHub Copilot 均可发现）。团队混用多种 Agent 时，把 `skills/ai-dev-six-stages/` 复制到项目 `.agents/skills/ai-dev-six-stages/` 可减少多份拷贝漂移；Claude Code 用户在 `claude skill list` 中可能看不到它，但会加载。

## 各 Harness 安装命令

设 `SRC` 为本仓库的 `skills/ai-dev-six-stages` 目录，`NAME=ai-dev-six-stages`。

### WorkBuddy

```bash
cp -R "$SRC" ~/.workbuddy/skills/$NAME          # 用户级，跨项目
# 或 cp -R "$SRC" <project>/.workbuddy/skills/$NAME  # 项目级，随仓库共享
```

也可直接导入 Release 中的 zip 包。若需要让 WorkBuddy 的技能管理识别为可管理/可删除，在 frontmatter 中补 `agent_created: true`（其他 harness 会忽略该字段）。

### Claude Code

```bash
mkdir -p ~/.claude/skills && cp -R "$SRC" ~/.claude/skills/$NAME
# 项目级：mkdir -p .claude/skills && cp -R "$SRC" .claude/skills/$NAME
```

新开会话后输入 `/ai-dev-six-stages`，或直接描述一个开发任务让模型自动判断。插件市场方式：`/plugin marketplace add <owner>/<repo>` 后 `/plugin install`。

### OpenAI Codex CLI

```bash
mkdir -p .agents/skills && cp -R "$SRC" .agents/skills/$NAME
```

调用 `$ai-dev-six-stages` 或在 `AGENTS.md` 写明「涉及功能开发/复杂修复时遵循该 Skill 的六阶段 Gate」。

### Cursor

```bash
mkdir -p .cursor/skills && cp -R "$SRC" .cursor/skills/$NAME
```

需要一条短规则指路时，在 `.cursor/rules/ai-dev-six-stages.mdc` 写明「非简单技术任务先读 `.cursor/skills/ai-dev-six-stages/SKILL.md` 并按其 Gate 执行」。不要把整份 SKILL.md 粘进规则文件——规则文件应短，长流程交给 Skill。

### Gemini CLI / Antigravity CLI

```bash
mkdir -p .gemini/skills && cp -R "$SRC" .gemini/skills/$NAME      # Gemini CLI
mkdir -p .agents/skills && cp -R "$SRC" .agents/skills/$NAME      # Antigravity CLI 也认
```

Gemini CLI 启用技能可能要求逐次确认；注意 `/plan` 等内置命令与自定义命令冲突。

### Windsurf / 无原生 Skills 的 harness

不支持按需加载时，退化为规则文件常驻上下文。上下文较紧，只挑核心段落（六大原则、六阶段检查点表、Gate 自检），并保留模板路径引用：

```bash
# Windsurf
cp "$SRC/SKILL.md" .windsurfrules            # 建议精简后再写入
# Aider：把规则写入 CONVENTIONS.md 或用 --read 指定
# 通用：作为 system prompt / 会话首条指令，显式声明
#       "需要模板时读 assets/，需要阶段细节时读 references/"
```

### 跨工具 CLI（推荐给多 Agent 用户）

`vercel-labs/skills` 的 `npx skills` 可自动识别仓库中的 SKILL.md 并写入对应目录：

```bash
npx skills add <owner>/ai-dev-six-stages --skill ai-dev-six-stages -a claude-code   # 指定 Agent
npx skills add <owner>/ai-dev-six-stages -g                                        # 装到用户级
npx skills list                                                                   # 查看已装
npx skills update                                                                 # 更新
```

注意：某些 CLI 的单 Skill 安装只复制 `skills/<name>/` 目录，不带仓库根级 `references/`。本仓库把参考文档与模板都放在 `skills/ai-dev-six-stages/` 内部，因此不会断链。

### 软链接分发（避免多份拷贝漂移）

```bash
git clone https://github.com/<owner>/ai-dev-six-stages.git ~/.ai-skills-src/ai-dev-six-stages
ln -s ~/.ai-skills-src/ai-dev-six-stages/skills/ai-dev-six-stages ~/.claude/skills/ai-dev-six-stages
ln -s ~/.ai-skills-src/ai-dev-six-stages/skills/ai-dev-six-stages ~/.cursor/skills/ai-dev-six-stages
```

Windows 下用 `mklink /D`（可能需要管理员权限）或 WSL 内的 `ln -s`。

## 使用差异与降级

| 能力 | 原生 Skills harness | 仅规则文件 harness |
|---|---|---|
| 自动触发 | 靠 `description` 匹配 | 需显式点名或在规则文件写明触发条件 |
| `references/` 按需加载 | 原生支持 | 需在提示中显式声明读取路径 |
| Gate 强制 | 仍是提示级 | 更弱，建议用 CI / hooks 固化 |
| 上下文成本 | 元数据常驻、正文按需 | 全文常驻，建议精简到核心段落 |

## 排错清单

1. 目标目录下是 `<name>/SKILL.md`，没有多套一层目录（常见错误：`skills/<name>/<name>/SKILL.md`）。
2. frontmatter 的 `name` 与目录名一致，YAML 缩进用空格。
3. `description` 写清「做什么 + 什么时候用」，不能空泛。
4. 确认放的是项目级还是用户级目录，且当前会话工作目录正确。
5. 重启会话或重载窗口，让工具重新扫描 Skills 目录。
6. 问一句「当前有哪些技能？」确认已被发现；用一个真实小任务验证触发与 Gate 是否生效。

## 安全提示

Skill 拥有与 Agent 相同的权限。安装第三方 Skill 前通读 `SKILL.md`；本仓库不含任何可执行脚本、不联网、不读取凭据，只含 Markdown 指令与模板。`install.sh` 仅做本地文件复制，可用 `--dry-run` 预览。
