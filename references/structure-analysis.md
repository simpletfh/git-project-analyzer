# 结构分析方法

## 目录树生成

### 工具选择

**tree (推荐)**
```bash
tree -L 3 -I 'node_modules|.git|dist|build' /path/to/project
```

**find (备选)**
```bash
find /path/to/project -maxdepth 3 -not -path '*/node_modules/*'
```

### 过滤规则

**应该排除:**
- `node_modules/` - Node.js依赖
- `.git/` - Git版本控制
- `dist/` - 构建输出
- `build/` - 构建缓存
- `__pycache__/` - Python缓存
- `target/` - Rust编译输出
- `vendor/` - PHP依赖

**应该包含:**
- `src/` - 源代码
- `lib/` - 库代码
- `app/` - 应用代码
- `config/` - 配置文件
- `tests/` - 测试代码
- `docs/` - 文档

## 文件类型统计

### 命令

```bash
# 按扩展名统计
find /path/to/project -type f -not -path '*/node_modules/*' | \
  sed 's/.*\.//' | sort | uniq -c | sort -rn

# 更详细的统计
find /path/to/project -type f -not -path '*/node_modules/*' | \
  sed 's/.*\.//' | sort | uniq -c | sort -rn | \
  awk '{printf "%-20s %5d\n", $2, $1}'
```

### 输出格式

```
扩展名          文件数
js               125
ts                87
json              42
md                15
yml                8
```

## 代码行数统计

### cloc (推荐)

**安装:**
```bash
# Ubuntu/Debian
apt-get install cloc

# macOS
brew install cloc
```

**使用:**
```bash
cloc /path/to/project --exclude-dir=node_modules,.git,dist,build
```

**输出示例:**
```
       103 text files.
       98 unique files.
       74 files ignored.

github.com/AlDanial/cloc v 1.92  T=0.15 s (666.4 files/s, 56228.7 lines/s)
Language                      files          blank        comment           code
JavaScript                       52            234            567           2345
TypeScript                       46            189            432           1876
JSON                             12              0              0            234
Markdown                          8             45              0            156
SUM:                            118            468            999           4611
```

### tokei (备选)

**安装:**
```bash
cargo install tokei
```

**使用:**
```bash
tokei /path/to/project --exclude node_modules,.git,dist,build
```

### wc (简单统计)

```bash
# 仅统计代码行数（排除注释和空行）
find /path/to/project -name "*.js" -o -name "*.ts" | xargs wc -l | tail -1
```

## 目录结构模式识别

### 前端项目

**React典型结构:**
```
my-app/
├── public/
│   └── index.html
├── src/
│   ├── components/
│   ├── hooks/
│   ├── pages/
│   ├── App.js
│   └── index.js
├── package.json
└── README.md
```

**Vue典型结构:**
```
my-app/
├── public/
├── src/
│   ├── assets/
│   ├── components/
│   ├── router/
│   ├── store/
│   ├── views/
│   ├── App.vue
│   └── main.js
└── package.json
```

### 后端项目

**Node.js Express:**
```
my-api/
├── src/
│   ├── controllers/
│   ├── models/
│   ├── routes/
│   ├── middleware/
│   ├── app.js
│   └── server.js
├── tests/
├── package.json
└── README.md
```

**Python Django:**
```
myproject/
├── myapp/
│   ├── __init__.py
│   ├── admin.py
│   ├── models.py
│   ├── views.py
│   └── urls.py
├── myproject/
│   ├── settings.py
│   ├── urls.py
│   └── wsgi.py
└── manage.py
```

**Java Maven:**
```
myproject/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/
│   │   │       └── example/
│   │   │           ├── controller/
│   │   │           ├── service/
│   │   │           └── model/
│   │   └── resources/
│   └── test/
│       └── java/
└── pom.xml
```

## 依赖关系图

### 简单依赖关系

**方法1: 使用grep**
```bash
# 查找所有import语句
grep -r "import.*from" src/ | sed 's/.*from ['\''"]\(.*\)['\''"].*/\1/' | sort | uniq
```

**方法2: 使用madge（推荐）**
```bash
# 安装
npm install -g madge

# 生成依赖图
madge --image deps.png src/

# 循环依赖检测
madge --circular src/
```

### 模块关系矩阵

生成模块间的依赖关系矩阵：

```
           | Controller | Service | Model | Utils
Controller |     -      |    X    |   X   |   X
Service    |     -      |    -    |   X   |   X
Model      |     -      |    -    |   -   |   -
Utils      |     -      |    -    |   -   |   -
```

## 深度分析

### 嵌套深度分析

```bash
# 计算目录嵌套深度
find /path/to/project -type d | awk -F'/' '{print NF-1}' | sort | uniq -c

# 找出最深层的文件
find /path/to/project -type f | awk -F'/' '{print NF-1, $0}' | sort -rn | head -10
```

### 代码分布热力图

```bash
# 每个目录的代码行数
find /path/to/project -name "*.js" -o -name "*.ts" | \
  xargs wc -l | \
  grep -v total | \
  awk '{print $2, $1}' | \
  awk -F'/' '{
    path="";
    for(i=1; i<=NF-1; i++) {
      if(i>1) path=path"/";
      path=path$i;
    }
    count[path]+=$NF;
  } END {
    for(p in count) print p, count[p];
  }' | sort -k2 -rn
```

## 输出模板

```markdown
# 📁 项目结构分析

## 目录树结构
<tree output>

## 文件类型分布
| 扩展名 | 文件数 | 占比 |
|--------|--------|------|
| .js    | 125    | 45%  |
| .ts    | 87     | 31%  |
| .json  | 42     | 15%  |
| .md    | 15     | 5%   |
| .yml   | 8      | 3%   |

## 代码行数统计
| 语言   | 文件数 | 代码行 | 注释行 | 空行 | 总计 |
|--------|--------|--------|--------|------|------|
| JS     | 52     | 2345   | 567    | 234  | 3146 |
| TS     | 46     | 1876   | 432    | 189  | 2497 |
| JSON   | 12     | 234    | 0      | 0    | 234  |
| MD     | 8      | 156    | 0      | 45   | 201  |
| **总计** | 118  | 4611   | 999    | 468  | 6078 |

## 目录组织模式
- 标准源码目录结构 (/src)
- 组件化结构 (/components)
- 模块化结构 (/modules)

## 深度分析
- 平均嵌套深度: 3.2层
- 最深层文件: 7层
- 代码分布: 主要在 src/ 目录 (85%)
```
