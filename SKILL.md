---
name: git-project-analyzer
description: 深度分析Git项目的多维度分析工具。支持结构分析、架构理解、模块关系梳理、代码流程追踪、配置文件解析。支持目录级深度分析，自动拆分子任务对每个目录进行详细剖析。使用多任务并行提高分析效率，自动保存聊天上下文到压缩文件，支持将分析结果增量更新到飞书文档。当用户要求分析GitHub项目、理解项目架构、探索代码库结构、或需要深入研究开源项目时使用此技能。
---

# Git 项目深度分析器

## 快速开始

分析一个Git项目：

```bash
# 克隆项目
git clone <repo-url> /tmp/project-name

# 执行完整分析
analyze-git-project /tmp/project-name --all

# 执行特定维度分析
analyze-git-project /tmp/project-name --dimension structure
analyze-git-project /tmp/project-name --dimension architecture
```

**重要：** 分析前先保存当前会话上下文！

```bash
save-chat-context /tmp/project-name-context.jsonl
```

## 分析维度

本技能提供5个维度的深度分析：

### 1. 📁 结构分析 (structure)
- 目录树结构
- 文件类型分布
- 代码行数统计
- 依赖关系图

**触发：** "看看项目结构"、"目录组织"、"文件分布"

### 2. 🏗️ 架构分析 (architecture)
- 模块划分
- 层次结构（MVC、微服务、单体等）
- 设计模式识别
- 架构风格判断

**触发：** "项目架构"、"如何组织"、"设计模式"、"架构风格"

### 3. 🔗 模块关系 (modules)
- 模块间依赖关系
- 导入/引用关系
- 接口和抽象
- 耦合度分析

**触发：** "模块关系"、"依赖图"、"模块间调用"

### 4. 🔄 代码流程 (flow)
- 核心功能流程
- 数据流向
- 控制流
- 关键函数调用链

**触发：** "代码流程"、"执行流程"、"如何工作"

### 5. ⚙️ 配置分析 (config)
- 配置文件类型
- 构建系统
- 依赖管理
- 环境配置

**触发：** "配置文件"、"构建系统"、"依赖管理"

---

## 📂 目录级深度分析 (NEW!)

### 功能说明

目录级深度分析会自动拆分子任务，对项目中的每个重要目录进行详细剖析。这比传统的5维度分析更加深入和细致。

### 使用方式

```bash
# 对项目所有目录进行深度分析
analyze-directories /tmp/<project-name> --output /tmp/dir-analysis

# 并行分析（更快）
analyze-directories /tmp/<project-name> --output /tmp/dir-analysis --parallel

# 自定义并行任务数
analyze-directories /tmp/<project-name> --output /tmp/dir-analysis --parallel --max-jobs 8

# 启用文档审核校验（推荐）
analyze-directories /tmp/<project-name> --output /tmp/dir-analysis --review

# 严格审核模式（任何警告都视为失败）
analyze-directories /tmp/<project-name> --output /tmp/dir-analysis --review --review-strict

# 自动修复问题
analyze-directories /tmp/<project-name> --output /tmp/dir-analysis --review --review-auto-fix
```

### 分析内容

对每个目录，分析器会：

1. **识别目录类型** - Skill/Agent/Rule/Script/Test/Doc等
2. **统计文件信息** - 文件数、子目录数、文件类型分布
3. **代码行数统计** - 使用cloc进行详细统计（如果可用）
4. **目录结构** - 显示2-3层目录树
5. **专项分析** - 根据目录类型进行特定分析：
   - **Skill目录**: 提取SKILL.md定义、预览内容、统计资源
   - **Agent目录**: 提取Agent定义、配置参数、职责说明
   - **Rule目录**: 列出所有规则文件、统计行数
   - **Script目录**: 按类型统计脚本、分析依赖关系
   - **Test目录**: 列出测试文件、分析覆盖范围
   - **Doc目录**: 列出文档文件、统计内容

### 输出结构

```
dir-analysis/
├── DIRECTORY_INDEX.md         # 目录分析索引
├── skills_analysis.md         # skills/目录分析
├── agents_analysis.md         # agents/目录分析
├── rules_analysis.md          # rules/目录分析
├── scripts_analysis.md        # scripts/目录分析
├── tests_analysis.md          # tests/目录分析
├── docs_analysis.md           # docs/目录分析
└── ... (其他目录分析)
```

### 智能目录识别

分析器会自动识别以下目录类型：

| 目录模式 | 类型 | 分析重点 |
|---------|------|---------|
| *skill* | Skill | SKILL.md定义、资源文件、子技能 |
| *agent* | Agent | Agent配置、模型参数、工具集 |
| *rule* | Rule | 规则文件列表、规则维度 |
| *script* | Script | 脚本类型统计、依赖分析 |
| *test* | Test | 测试文件、测试类型 |
| *doc* | Documentation | 文档列表、内容统计 |

### 文档审核校验（NEW!）

**重要：** 在上传飞书之前，建议先对生成的文档进行审核校验，确保质量。

#### 审核功能

启用审核后，会自动检查：

**✅ 格式检查:**
- Markdown 格式正确性
- 标题层级（不跳级）
- 代码块语言标注
- 表格格式

**✅ 链接检查:**
- URL 格式有效性
- 链接中无空格
- 裸链接格式

**✅ 内容完整性:**
- 章节结构完整
- 标题数量合理
- 三级标题长度适中

**✅ 代码语法:**
- 代码块正确关闭
- 语言标注完整
- 代码块统计

**✅ 特殊字符:**
- 表格格式正确
- 无不兼容 HTML 标签
- 无控制字符

**✅ 重复内容:**
- 检测重复段落
- 内容唯一性

**✅ 数据一致性:**
- 版本号一致性
- 统计数据合理性

#### 审核模式

**标准模式（推荐）:**
```bash
analyze-directories /tmp/project --output /tmp/analysis --review
```
- 警告不影响继续
- 仅阻止严重错误

**严格模式:**
```bash
analyze-directories /tmp/project --output /tmp/analysis --review --review-strict
```
- 任何警告都视为失败
- 确保最高质量

**自动修复模式:**
```bash
analyze-directories /tmp/project --output /tmp/analysis --review --review-auto-fix
```
- 自动修复可修复的问题
- 保留原始文件备份

#### 审核报告

审核完成后会生成报告：

```
📋 文档审核报告

文档: /tmp/analysis/DIRECTORY_INDEX.md
审核时间: 2026-03-13 12:00:00
审核模式: 标准

---

📊 审核统计
| 指标 | 数值 |
|------|------|
| 检查项通过 | 7 / 7 |
| 错误 | 0 |
| 警告 | 0 |

✅ 审核通过
```

#### 完整工作流（推荐）

```bash
# 1. 分析 + 审核
analyze-directories /tmp/myproject \\
  --output /tmp/myproject-analysis \\
  --parallel \\
  --review \\
  --review-strict

# 2. 检查审核报告
cat /tmp/myproject-analysis/REVIEW_REPORT.md

# 3. 审核通过后，上传飞书
update-feishu-doc \\
  --doc-token "your-doc-token" \\
  --analysis-dir /tmp/myproject-analysis \\
  --title "项目目录深度分析" \\
  --type create
```

#### 单独使用审核工具

也可以单独使用审核工具审核已有文档：

```bash
# 审核单个文档
document-reviewer /tmp/analysis.md

# 严格审核 + 保存报告
document-reviewer /tmp/analysis.md \\
  --strict \\
  --output /tmp/review-report.txt

# 自动修复
document-reviewer /tmp/analysis.md --auto-fix
```

### 飞书文档集成

目录级分析完成后，可以增量更新到飞书文档：

```bash
# 创建新文档
update-feishu-doc \\
  --doc-token "your-doc-token" \\
  --analysis-dir /tmp/dir-analysis \\
  --title "项目目录深度分析" \\
  --type create

# 追加到现有文档
update-feishu-doc \\
  --doc-token "your-doc-token" \\
  --analysis-dir /tmp/dir-analysis \\
  --type append

# 更新现有文档
update-feishu-doc \\
  --doc-token "your-doc-token" \\
  --analysis-dir /tmp/dir-analysis \\
  --type update
```

### 完整工作流示例

```bash
# 1. 保存上下文
save-chat-context myproject-context.jsonl

# 2. 克隆项目
git clone https://github.com/user/repo.git /tmp/myproject

# 3. 执行目录级深度分析（并行）
analyze-directories /tmp/myproject \\
  --output /tmp/myproject-dir-analysis \\
  --parallel \\
  --max-jobs 6

# 4. 文档审核校验（推荐）
analyze-directories /tmp/myproject \\
  --output /tmp/myproject-dir-analysis-reviewed \\
  --review \\
  --review-strict

# 5. 查看审核报告
cat /tmp/myproject-dir-analysis-reviewed/REVIEW_REPORT.md

# 6. 查看分析索引
cat /tmp/myproject-dir-analysis-reviewed/DIRECTORY_INDEX.md

# 7. 审核通过后，增量更新到飞书
update-feishu-doc \\
  --doc-token "your-existing-doc-token" \\
  --analysis-dir /tmp/myproject-dir-analysis-reviewed \\
  --type append
```

### 性能优化

- **并行模式**: 同时分析多个目录，大幅提升速度
- **智能过滤**: 自动跳过node_modules、.git、dist、build等
- **增量更新**: 支持追加和更新模式，不覆盖已有内容
- **可配置并发**: 通过--max-jobs控制并行任务数

### 典型应用场景

**场景1: 深入理解项目结构**
```bash
analyze-directories /tmp/project --output /tmp/analysis
# 生成每个目录的详细分析报告
```

**场景2: 文档生成 + 审核（推荐）**
```bash
# 分析所有目录 + 启用审核
analyze-directories /tmp/project --output /tmp/analysis --review --review-strict

# 审核通过后，生成完整文档并上传飞书
update-feishu-doc \\
  --doc-token "xxx" \\
  --analysis-dir /tmp/analysis \\
  --title "项目完整分析报告" \\
  --type create
```

**场景3: 增量分析大型项目 + 审核**
```bash
# 首次：创建新文档 + 审核
analyze-directories /tmp/large-project \\
  --output /tmp/analysis \\
  --review
update-feishu-doc --doc-token "xxx" --analysis-dir /tmp/analysis --type create

# 后续：追加新目录分析 + 审核
analyze-directories /tmp/large-project/new-dir \\
  --output /tmp/new-analysis \\
  --review
update-feishu-doc --doc-token "xxx" --analysis-dir /tmp/new-analysis --type append
```

---

## 工作流程

### 完整分析流程

1. **保存上下文** (必须)
   ```bash
   save-chat-context <project-name>-context.jsonl
   ```

2. **克隆项目** (如果需要)
   ```bash
   git clone <repo-url> /tmp/<project-name>
   ```

3. **并行分析** (推荐)
   ```bash
   # 使用多任务并行执行所有维度分析
   analyze-git-project /tmp/<project-name> --parallel --all
   ```

4. **生成报告**
   ```bash
   # 生成Markdown报告
   generate-report /tmp/<project-name> --format markdown

   # 发布到飞书
   publish-to-feishu /tmp/<project-name>-report.md
   ```

### 单维度分析流程

1. 保存上下文
2. 选择目标维度
3. 执行分析
4. 查看结果

## 并行执行策略

本技能使用多任务并行来加速分析：

**场景1: 全维度分析**
- 同时启动5个分析任务（每个维度一个）
- 每个任务独立运行，互不干扰
- 最后汇总所有结果

**场景2: 重点关注**
- 主维度：详细分析（如架构）
- 辅助维度：基础分析（如配置）
- 按优先级分配资源

**场景3: 增量分析**
- 首次：完整分析
- 更新：仅分析变更部分

## 输出格式

分析结果支持多种输出格式：

### Markdown 报告 (默认)
- 结构化的层级文档
- 包含代码块、表格、列表
- 适合阅读和版本控制

### 飞书文档
- 自动排版
- 支持富文本
- 便于团队协作

### JSON 数据
- 机器可读
- 便于后续处理
- 支持可视化工具

## 参考文档

详细分析方法和模式见参考文档：

- **结构分析方法**: [references/structure-analysis.md](references/structure-analysis.md)
- **架构识别模式**: [references/architecture-patterns.md](references/architecture-patterns.md)
- **依赖关系提取**: [references/dependency-extraction.md](references/dependency-extraction.md)
- **代码流程追踪**: [references/code-flow-tracing.md](references/code-flow-tracing.md)
- **配置文件解析**: [references/config-parsing.md](references/config-parsing.md)

## 脚本工具

### analyze-git-project
主分析脚本，执行所有维度的分析。

```bash
analyze-git-project [options] <project-path>

Options:
  --all               执行所有维度分析
  --dimension <name>  执行特定维度分析
  --parallel          并行执行
  --output <path>     输出目录
  --format <type>     输出格式 (markdown|json|html)
```

### save-chat-context
保存当前会话上下文到压缩文件。

```bash
save-chat-context <output-file>

# 压缩和优化
save-chat-context <output-file> --compress
```

### generate-report
从分析结果生成最终报告。

```bash
generate-report <analysis-dir> --format <type>

# 飞书文档
generate-report <analysis-dir> --format feishu --publish
```

## 最佳实践

### 分析前
1. ✅ **先保存上下文** - 避免丢失会话历史
2. ✅ **确认项目大小** - 大项目可能需要更长时间
3. ✅ **明确分析目标** - 选择合适的维度

### 分析中
1. ✅ **使用并行模式** - 提高效率
2. ✅ **监控进度** - 大项目可能需要数分钟
3. ✅ **检查中间结果** - 确保分析正常进行

### 分析后
1. ✅ **生成完整报告** - 包含所有关键发现
2. ✅ **发布到飞书** - 便于查阅和分享
3. ✅ **保存分析数据** - 便于后续对比

## 质量标准

**结构分析:**
- ✅ 完整的目录树（至少3层深度）
- ✅ 文件类型统计（按扩展名分组）
- ✅ 代码行数（空行、注释、代码分离）

**架构分析:**
- ✅ 识别架构模式（MVC、微服务等）
- ✅ 模块划分说明
- ✅ 层次关系图

**模块关系:**
- ✅ 依赖关系矩阵
- ✅ 循环依赖检测
- ✅ 关键路径识别

**代码流程:**
- ✅ 至少3个核心功能流程
- ✅ 数据流向说明
- ✅ 关键函数调用链

**配置分析:**
- ✅ 所有配置文件列表
- ✅ 构建系统识别
- ✅ 依赖项列表

## 示例场景

### 场景1: 全新开源项目
```
用户: "帮我分析这个项目 https://github.com/user/repo"
触发: 完整分析流程
输出: Markdown报告 + 飞书文档
```

### 场景2: 理解架构
```
用户: "这个项目用什么架构？"
触发: 架构分析维度
输出: 架构说明 + 模块关系图
```

### 场景3: 代码探索
```
用户: "X功能是怎么实现的？"
触发: 代码流程追踪
输出: 功能流程图 + 关键代码片段
```

### 场景4: 对比分析
```
用户: "对比v1.0和v2.0的差异"
触发: 增量分析
输出: 差异报告 + 变更说明
```

## 故障排除

**问题：** 分析失败
- 检查项目是否为有效Git仓库
- 确认有足够的磁盘空间
- 查看分析日志

**问题：** 飞书发布失败
- 检查飞书凭证配置
- 确认文档token有效
- 尝试重新发布

**问题：** 并行执行缓慢
- 减少并行任务数
- 检查系统资源
- 使用单线程模式

## 进阶功能

参见参考文档了解：
- 自定义分析维度
- 扩展输出格式
- 集成其他工具
- 可视化选项
