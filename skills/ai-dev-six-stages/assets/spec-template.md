# Spec 模板

> 落盘路径遵循项目约定；无约定时放 `docs/dev-workflow/specs/<change-name>.md`。
> 只综合已讨论内容，不重新访谈。术语与项目领域词汇表、既有 ADR 保持一致。

## Problem Statement

要解决的问题、业务背景、 affected 用户与系统范围。写清"为什么现在做"。

## Solution

方案概述与边界：需求如何进入现有系统、责任放在哪一层、数据流与关键不变量、接口/契约变化、兼容与降级策略。

## User Stories

以角色与场景描述用户可见行为，覆盖正常路径、本人/他人等视角差异、边界与异常路径。

## Implementation Decisions

已确认的关键技术决策及理由，注明遵循或推翻了哪些 ADR；明确不做的事与原因放在 Out of Scope。

## Testing Decisions

- **测试接缝（seams）**：列出观察点（公开接口、契约输出、用户可见行为），标明复用现有还是新增，并说明为何选最高层；理想数量为 1。
- **验证手段**：TDD 场景 / 契约检查 / 编译验证 / 人工联调，以及关键 Given-When-Then 断言。
- 明确哪些行为不能只靠前端渲染断言，必须在接口或数据层校验。

## Out of Scope

明确本次不做什么、遗留到后续迭代的事项，防止范围膨胀。

## Further Notes

依赖、发布顺序、待确认项、相关 Artifact 路径或链接。
