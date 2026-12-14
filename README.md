# local_store

第 10 课《本地数据存储》案例复现：一个「主题记忆 + 备忘录」的 Flutter 应用，用来对比 **shared_preferences、sqflite、path_provider 文件** 三种本地存储方式。

## 功能

| 模块 | 功能 |
| --- | --- |
| 主题记忆 | 设置页切换深浅色，选择写入 shared_preferences，重启应用后保持；首次启动无记录时兜底为浅色 |
| 备忘录 CRUD | sqflite 建 `notes` 表，支持新增（表单校验）、列表（置顶优先）、编辑、删除（二次确认） |
| 关键词搜索 | 标题或正文模糊匹配，条件查询走参数化 SQL；无结果时给出友好提示 |
| 导出 JSON | 把全部备忘录写成 JSON 快照，存到应用私有文档目录 |

## 目录结构

```text
lib/
├── main.dart                # 入口：读取主题后决定渲染
├── theme_controller.dart    # 主题状态 + shared_preferences 读写
├── data/
│   ├── notes_db.dart        # 建库建表 + 增删改查 + 条件查询
│   └── notes_export.dart    # 导出 JSON 到应用文档目录
├── models/
│   └── note.dart            # 备忘录模型，手写 toMap/fromMap
└── pages/
    ├── home_page.dart       # 首页入口
    ├── settings_page.dart   # 主题开关
    ├── notes_page.dart      # 列表 + 搜索 + 导出
    └── note_edit_page.dart  # 新增/编辑共用表单
```

## 存储选型

| 数据 | 方式 | 理由 |
| --- | --- | --- |
| 主题开关 | shared_preferences | 单个布尔配置，不涉及结构化查询 |
| 备忘录 | sqflite | 多条记录，需要按 id 修改删除、按关键词条件查询 |
| 导出结果 | 文件（JSON） | 整体一份快照，用于备份与外部读取，不需要按条查询 |

选型三问的答案：备忘录是「很多条」且「要按条件查」，所以进数据库；主题是「整体一份」的极小配置，所以进键值存储；导出是「整体一份」的快照，所以走文件。

## 数据库

`notes.db`，version 1，`onCreate` 执行建表：

```sql
CREATE TABLE notes(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  body TEXT,
  pinned INT DEFAULT 0,
  updatedAt TEXT
)
```

- `pinned` 用 `INT` 存 0/1，读取时再转 `bool`
- `updatedAt` 存 ISO8601 文本，用于排序
- 列表排序：`ORDER BY pinned DESC, updatedAt DESC`
- 改表结构必须升 `version` 并补 `onUpgrade`，否则老用户的数据表不会变化

## 运行

```bash
flutter pub get
flutter run                     # 连接真机或模拟器
flutter build apk --debug       # 打包调试 APK
flutter analyze                 # 静态检查，应为 No issues found
```

安装到设备后：

```bash
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

## 验证要点

| 检查项 | 操作 | 预期 |
| --- | --- | --- |
| 默认值兜底 | `adb shell pm clear <包名>` 后重启 | 首启为浅色主题 |
| 主题持久化 | 切深色 → `adb shell am force-stop <包名>` → 重启 | 仍为深色 |
| CRUD | 新建两条、置顶较早的一条、编辑、删除 | 置顶条目在前；删除有确认弹窗；编辑内容回填 |
| 数据落盘 | 强杀进程后重启 | 备忘录仍在 |
| 搜索 | 搜已有关键词 / 搜不存在的词 | 前者过滤命中，后者显示空结果提示 |
| 注入防护 | 搜索框输入 `' or '1'='1` | 命中 0 条，而不是返回全表 |
| 导出 | 点右上角导出按钮 | 提示文件路径；文件内容含 `exportedAt`、`count`、`notes` |

导出文件可直接查看：

```bash
adb shell run-as com.example.local_store cat app_flutter/notes_export.json
```

## 验收截图

- `screenshots/step1`：清数据首启浅色、切换深色、强杀重启仍深色
- `screenshots/step2`：表单校验、新增入列、置顶优先、编辑回填、删除确认、重启后数据仍在
- `screenshots/step3`：搜索命中、空结果提示、导出路径提示、注入串命中 0 条

## 构建环境说明

`pubspec.yaml` 中的 `dependency_overrides` 固定了 `shared_preferences_android: 2.4.23` 与 `path_provider_android: 2.2.17`，原因是在本机上这两个插件的新版本会引入 `jni` 原生模块，其 CMake 构建写文件被安全软件拦截，导致 `:jni:configureCMakeDebug` 失败。固定的版本功能一致（本项目只用布尔键值读写与文档目录取路径），lock 文件中不再出现 `jni`。

`android/gradle.properties` 关闭了 Kotlin 增量编译与构建缓存，避免 Windows 下 `caches-jvm` 被占用导致的构建失败。
