# SmartKnowledgeBase

一个基于 Flutter + SQLite 3 的离线优先个人知识管理移动应用，支持 Markdown 笔记编辑、文件夹与置顶收藏管理、30 天防误删回收站、历史版本回滚、设备端离线语义搜索与相关推荐，以及可选的 LLM 自动打标签。

## 功能特性

- **Markdown 笔记与快捷工具栏** — 文档风无边框编辑与实时预览，内置 8 键格式工具栏（H2、加粗、斜体、待办、列表、引用、代码块、时间戳），支持手动标签管理与一键创建副本
- **文件夹分类与置顶 / 收藏** — 支持新建、重命名、删除文件夹（删除文件夹保留其中笔记），支持按文件夹与收藏筛选、置顶独立分组以及多维度排序（更新时间 / 创建时间 / 标题）
- **本地回收站（30 天防误删）** — 删除笔记时通过单事务转存至回收站，完整保留正文、原编辑时间、语义向量、标签及归属标记，30 天内可一键无损恢复或彻底清理
- **历史版本与可逆回滚** — 每次修改保存自动留存旧版快照（单篇最多保留 30 版），回滚前自动备份当前版本，防止误回滚
- **设备端离线语义搜索与相关推荐** — 基于本地 `EmbeddingGemma-300M` 模型完全离线运行（768 维向量），支持语义搜索、时间/标签多条件筛选、最近搜索历史（自动去重累加，最多 20 条）、设置页一键重建全库语义索引，以及详情页 Top-3 语义相关笔记推荐
- **关键词降级搜索** — 语义模型未就绪或笔记未建索引时自动降级/补全 SQL `LIKE` 关键词检索
- **LLM 自动打标签** — 可选配置 DeepSeek / OpenAI 等兼容 API，按需或保存时自动生成/审核标签
- **单篇分享与全库备份导出** — 支持单篇 `.md` 导出分享与全库 Markdown 合集打包导出，并在本地留存导出与备份记录流水

## 技术栈

| 层次 | 选型 |
|------|------|
| 框架 | Flutter 3.x (Dart SDK `^3.12.0`) |
| UI 组件库 | ForUI 0.22.x — shadcn/ui 风格，Lucide 图标 |
| 状态管理 / 路由 / DI | GetX 4.7.x |
| 本地数据库 | Drift 2.x (SQLite 3，`schemaVersion = 3`，显式开启 `PRAGMA foreign_keys = ON`) |
| 设备端嵌入 | `flutter_gemma` + `flutter_gemma_embeddings` (LiteRT) |
| 远程 API | `dio` (DeepSeek / OpenAI 兼容) |
| Markdown 渲染 | `flutter_markdown` |
| 安全存储 | `flutter_secure_storage` |

## 本地数据库结构（SQLite 3，8 张表 / 7 个索引）

| 表名 | 作用说明 |
|------|----------|
| `notes` | 笔记正文、标题、768 维 `BLOB` 语义向量与创建/更新时间 |
| `tags` | 笔记标签及来源（`manual` / `llm`），随笔记级联删除 |
| `folders` | 个人知识文件夹分类、色标、排序权重（`UNIQUE` 名称约束与非负排序校验） |
| `note_marks` | 笔记 1:1 归属文件夹、置顶与收藏标记（删文件夹时 `ON DELETE SET NULL` 保住笔记） |
| `trash_notes` | 30 天回收站快照表（保存正文、向量、标签 JSON、原时间戳与到期时间） |
| `note_revisions` | 笔记历史版本快照表（单篇保留最近 30 版，支持可逆回滚） |
| `export_records` | 单篇分享与全库备份导出记录流水表 |
| `search_histories` | 本地搜索历史表（按查询词去重累加频次，保留最近 20 条） |

## 前置条件

- Flutter SDK ≥ 3.44（ForUI 要求）
- 启用 Native Assets：`flutter config --enable-native-assets`
- Android NDK（用于 LiteRT FFI）

## 快速开始

```bash
# 1. 克隆项目
git clone https://github.com/Nochaye/smart_knowledge_front.git
cd smart_knowledge_front

# 2. 下载嵌入模型文件（约 176 MB，不纳入 Git 版本控制）
# 下载模型 (.tflite)
curl -L -o "assets/models/embeddinggemma-300M_seq512_mixed-precision.tflite" \
  "https://huggingface.co/litert-community/embeddinggemma-300m/resolve/main/embeddinggemma-300M_seq512_mixed-precision.tflite"

# 下载分词器 (sentencepiece.model)
curl -L -o "assets/models/sentencepiece.model" \
  "https://huggingface.co/litert-community/embeddinggemma-300m/resolve/main/sentencepiece.model"

# 3. 安装依赖
flutter pub get

# 4. 运行
flutter run
```

## 模型文件

离线语义搜索依赖以下本地模型文件，需放置在 `assets/models/` 目录下（已在 `.gitignore` 中排除）：

```
assets/models/
├── embeddinggemma-300M_seq512_mixed-precision.tflite   # 嵌入模型 (~171 MB)
└── sentencepiece.model                                  # 分词器 (~4.5 MB)
```

> 模型来源：[litert-community/embeddinggemma-300m](https://huggingface.co/litert-community/embeddinggemma-300m)  
> 支持多语言（含中文），768 维输出，512 token 序列长度。

## 项目结构

```
lib/
├── main.dart                                   # 应用入口与服务初始化
├── app.dart                                    # GetMaterialApp + FTheme 暗色主题
├── theme/
│   └── app_theme.dart                          # 间距 / 圆角 / 毛玻璃 / 搜索常量
├── routes/
│   └── app_routes.dart                         # 路由表定义
├── core/
│   ├── database/                               # Drift SQLite 3 数据层 (v3)
│   │   ├── app_database.dart                   # 迁移策略 (v1→v2→v3) 与外键开启
│   │   ├── tables/                             # 8 张本地表定义
│   │   └── daos/                               # 7 个 DAO 事务与查询扩展
│   ├── embedding/                              # 嵌入服务（三层降级 + 异步互斥锁）
│   │   ├── embedding_service.dart              # 抽象接口
│   │   ├── litert_embedding_service.dart       # 设备端 LiteRT（串行互斥）
│   │   ├── api_embedding_service.dart          # 远程 API 降级
│   │   ├── unavailable_embedding_service.dart  # 兜底占位服务
│   │   └── embedding_constants.dart            # 全局常量
│   ├── enum/                                   # 枚举（标签来源、嵌入方案、筛选/排序模式）
│   ├── llm/
│   │   └── tag_generation_service.dart         # LLM 标签生成服务
│   └── storage/
│       └── secure_storage_service.dart         # API Key 安全存储
├── features/
│   ├── note_list/                              # 首页列表（文件夹筛选、置顶分组、排序、副本）
│   ├── note_editor/                            # 笔记编辑页（Markdown 工具栏 + 预览 + 标签）
│   ├── note_detail/                            # 笔记详情页（相关推荐、历史版本回滚、分享）
│   ├── search/                                 # 语义/关键词搜索页（筛选栏 + 搜索历史）
│   ├── trash/                                  # 30 天回收站页（无损恢复 / 彻底删除）
│   ├── model_download/                         # 嵌入模型下载引导页
│   └── settings/                               # 设置页（API 配置、索引重建、全库导出与记录）
└── shared/
    ├── utils/
    │   ├── export_helper.dart                  # 单篇与全库 Markdown 导出工具
    │   ├── text_utils.dart                     # UTF-16 代理对安全截断与摘要生成
    │   └── vector_utils.dart                   # 零装箱 Float64List 向量编解码与余弦相似度
    └── widgets/
        └── frosted_container.dart              # 按需模糊毛玻璃容器

test/
├── folders_trash_db_test.dart                  # 文件夹、标记与回收站事务测试
├── v3_tables_test.dart                         # 历史版本、导出记录、搜索历史与 v1/v2→v3 真实迁移测试
├── pages_smoke_test.dart                       # 页面渲染、320px+1.3x 窄屏大字零溢出与工具类边界测试
└── widget_test.dart                            # 应用启动首页冒烟测试
```

## 配置

### LLM 自动打标签

在应用内 **设置页** 配置：

| 配置项 | 默认值 | 说明 |
|--------|--------|------|
| API Key | — | DeepSeek / OpenAI 等 API 密钥 |
| Base URL | `https://api.deepseek.com/v1` | API 地址 |
| 模型名称 | `deepseek-v4-flash` | 使用的 LLM 模型 |
| 自动标签 | 关闭 | 保存笔记时自动调用 LLM 生成标签 |

### 嵌入方案

在设置页可自由切换：

- **自动**（默认）— 优先设备端 LiteRT，不可用时降级远程 API
- **LiteRT** — 仅使用本地离线模型，完全无需联网
- **API** — 仅使用远程嵌入 API（需配置 API Key 且接口支持 `/embeddings`）

## 架构与性能设计

```
保存笔记 → 单事务留存历史快照 + 落库 → 后台异步计算 768 维向量 → BLOB 存入 SQLite
                                          ↓
搜索 / 相关推荐 → 轻量投影读取 (id, embedding) → Isolate.run 后台余弦相似度排序 → Top K
                                          ↓ (嵌入不可用或未命中时)
                                 SQL LIKE 关键词降级/补全
```

嵌入服务三层降级：

```
LiteRtEmbeddingService (设备端 EmbeddingGemma-300M，离线)
  → 不可用时降级
ApiEmbeddingService (远程 OpenAI 兼容 API)
  → 不可用时降级
UnavailableEmbeddingService (仅关键词检索)
```

## 测试与检查

```bash
# 静态分析
flutter analyze --no-pub

# 全量单元测试与组件回归测试（30 项）
flutter test --no-pub
```
