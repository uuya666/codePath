# -*- coding: utf-8 -*-
"""Git 协作与 CI 流水线：1 章 2 节 -> 8 章 20 节。"""

CHAPTERS = []

# ── 第 1 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '提交与分支',
    'lessons': [
        {
            'slug': 'git-commit-branch',
            'title': '提交信息与分支',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '提交信息不是写给自己看的。半年后排查「这行为什么改成这样」的人是别人，也可能是不记得当时想法的你。'
                 '一条好的提交信息应该让人不看代码就知道「改了什么范围、为什么改」，'
                 '而分支的作用是把「正在做的这件事」和「已经稳定的主干」隔开。'),
                ('CODE', 'bash', '一次规范的提交过程',
                 '# 从最新主干拉一个短分支，名字带类型和意图\n'
                 'git switch main\n'
                 'git pull --ff-only\n'
                 'git switch -c fix/cache-ttl-wrong\n'
                 '\n'
                 '# 改完先看自己动了什么，避免夹带无关改动\n'
                 'git status --short\n'
                 'git diff\n'
                 '\n'
                 '# 提交：标题 50 字内，空一行写正文说明动机\n'
                 'git commit -m "fix(cache): 修正 TTL 单位误用导致缓存永不过期" \\\n'
                 '  -m "setExpire 传的是毫秒，调用方按秒传了 300，实际生效 0.3 秒。" \\\n'
                 '  -m "改为 Duration.ofSeconds(300)，并补一条断言 TTL 的测试。"'),
                ('PARAGRAPH', None, None,
                 '第一条 -m 是标题（50 字符内、祈使句、不带句号），第二条 -m 是正文，两者之间 git 会自动空一行。'
                 '标题里 fix(cache) 的括号是「范围」，指明影响哪个模块，'
                 '这一条让 git log --oneline 变成可读的变更索引。'
                 '分支名带类型前缀（feat/fix/chore）的好处是列表里一眼能分出轻重，也方便按前缀批量清理。'),
                ('TABLE', None, '提交类型与分支命名',
                 '| 类型 | 用途 | 示例 |\n'
                 '| --- | --- | --- |\n'
                 '| feat | 新增功能 | feat(order): 支持按时间区间导出 |\n'
                 '| fix | 修复缺陷 | fix(cache): 修正 TTL 单位 |\n'
                 '| refactor | 重构不改行为 | refactor(user): 拆出校验逻辑 |\n'
                 '| docs | 文档 | docs(api): 补分页参数说明 |\n'
                 '| test | 测试 | test(order): 补边界用例 |\n'
                 '| chore | 杂项 | chore(deps): 升级 spring 到 3.2.5 |'),
                ('TIP', None, '提交习惯上的五个坑',
                 '① 一次提交混多个主题：review 时无法判断哪部分该看、回滚时只能整块回退，一个提交只做一件事。'
                 '② 提交「wip」「fix」「update」这类无信息标题：等于没写，三个月后自己都看不懂。'
                 '③ 把格式化改动和逻辑改动混在一起：diff 全是空白变化，真正的改动被淹没，应该单独一个 style 提交。'
                 '④ 提交了不该提交的文件：target、node_modules、IDE 配置，先配好 .gitignore。'
                 '⑤ 直接往 main 提交：一旦要紧急回滚，会把别人的提交一起带走。'),
            ],
        },
        {
            'slug': 'branch-strategy',
            'title': '分支模型怎么选',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '分支模型的复杂度应该匹配团队的发布节奏。三个人的内部工具用 Git Flow 是自找麻烦，'
                 '两百人、每周发版的产品用纯 trunk-based 又容易互相阻塞。'
                 '判断标准只有两条：多久发一次版、有多少人同时改同一块代码。'),
                ('CODE', 'bash', '主干开发的实际操作',
                 '# 主干开发：分支存活不超过两天\n'
                 'git switch main && git pull --ff-only\n'
                 'git switch -c feat/order-export\n'
                 '\n'
                 '# 做完就推，开 PR，小步合入\n'
                 'git push -u origin feat/order-export\n'
                 '\n'
                 '# 主干更新了，先变基再推（保持线性历史）\n'
                 'git fetch origin\n'
                 'git rebase origin/main\n'
                 'git push --force-with-lease\n'
                 '\n'
                 '# 发版：从主干打 tag，而不是从分支\n'
                 'git tag -a v1.4.2 -m "release 1.4.2"\n'
                 'git push origin v1.4.2'),
                ('PARAGRAPH', None, None,
                 '主干开发的关键纪律是「分支短命」：一个分支活过三天，冲突概率就指数上升，'
                 '而且它承载的改动越大，review 越敷衍。'
                 '配套要求是功能开关（feature flag）——没做完的功能用开关关掉合进主干，'
                 '而不是让它躺在分支上等。'
                 'release 分支只在需要「同时维护两个版本」时才有价值，比如要给老客户持续打补丁。'),
                ('TABLE', None, '三种主流模型',
                 '| 模型 | 分支数 | 适合团队 | 代价 |\n'
                 '| --- | --- | --- | --- |\n'
                 '| 主干开发 | 1 条 + 短分支 | 有自动化测试、发版频繁 | 需要功能开关 |\n'
                 '| GitHub Flow | 1 条 + 短分支 + PR | 大多数团队 | 同上 |\n'
                 '| Git Flow | main/develop/release/hotfix | 版本化交付、多版本并存 | 流程重、合并多 |\n'
                 '| 发布火车 | 固定周期切分支 | 大团队、需固定节奏 | 未完成功能要摘出去 |'),
                ('TIP', None, '别为了「规范」引入用不上的复杂度',
                 'Git Flow 是 2010 年为桌面软件（多版本并存、发布周期长）设计的，'
                 '现在大多数 Web 服务一天发好几次，develop 分支纯属多余。'
                 '选模型时问：我们真的需要同时维护两个线上版本吗？不需要就别要 release 分支。'
                 '流程的价值在于减少沟通成本，多了就是负担。'),
            ],
        },
        {
            'slug': 'git-rebase-merge',
            'title': '变基与合并的选择',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'merge 和 rebase 都能把两个分支的改动合到一起，区别在历史长什么样：'
                 'merge 保留分叉，产生一个合并提交；rebase 把提交「搬」到新基点上，历史是一条直线。'
                 '团队里常见的争论其实是「要不要保留分叉」，而不是哪个更正确。'),
                ('CODE', 'bash', '两种方式的差别',
                 '# 合并：保留分叉，产生 merge commit\n'
                 'git switch main\n'
                 'git merge --no-ff feat/order-export\n'
                 '\n'
                 '# 变基：把自己的提交搬到 main 最新提交之后\n'
                 'git switch feat/order-export\n'
                 'git rebase main\n'
                 '\n'
                 '# 交互式变基：整理自己的提交历史（合并、改消息、重排）\n'
                 'git rebase -i HEAD~3\n'
                 '\n'
                 '# 合并时压成一个提交（适合琐碎的过程提交）\n'
                 'git merge --squash feat/order-export\n'
                 'git commit -m "feat(order): 支持按时间区间导出"'),
                ('PARAGRAPH', None, None,
                 '一条实用的规则：**只对自己的、还没被别人基于其开发的分支做变基**。'
                 '已经推送到共享分支并被别人拉取过的提交，变基会重写哈希，别人再拉就会产生重复提交和莫名冲突。'
                 '所以本地整理用 rebase，合入主干用 merge（或平台上的 squash merge），这样既不污染历史也不伤害协作。'),
                ('TABLE', None, 'merge 与 rebase 对比',
                 '| 维度 | merge | rebase |\n'
                 '| --- | --- | --- |\n'
                 '| 历史形状 | 保留分叉与合并点 | 线性 |\n'
                 '| 是否改写哈希 | 否 | 是 |\n'
                 '| 安全性 | 高，任何时候都能用 | 仅限私有分支 |\n'
                 '| 冲突处理次数 | 一次合并解决 | 每个提交都可能冲突 |\n'
                 '| 适用 | 合入共享分支 | 本地整理、同步主干 |'),
                ('TIP', None, '--force 要换成 --force-with-lease',
                 '变基后推送必须强推，但 git push --force 会无条件覆盖远端——'
                 '如果同事刚好推了新提交，就被你静默删掉了。'
                 '--force-with-lease 会先检查远端是否还是你上次看到的样子，不是就拒绝。'
                 '这是唯一该用的强推形式，值得写进团队规范。'),
            ],
        },
    ],
})

# ── 第 2 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '冲突与回退',
    'lessons': [
        {
            'slug': 'merge-conflict-resolve',
            'title': '冲突的正确处理方式',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '冲突不是错误，是「两个人改了同一处」的正常信号。'
                 '真正危险的是「冲突解决得看起来没问题」——把别人的改动误删、把两个逻辑拼成一个四不像，'
                 '编译能过、测试也可能过，但行为已经错了。所以解决冲突的重点不是让冲突消失，而是理解两边为什么这么改。'),
                ('CODE', 'bash', '定位、理解、验证',
                 '# 看哪些文件冲突\n'
                 'git status\n'
                 '\n'
                 '# 冲突标记长这样，上下两段要人工判断\n'
                 '# <<<<<<< HEAD\n'
                 '# 本地这一版\n'
                 '# =======\n'
                 '# 对方那一版\n'
                 '# >>>>>>> feat/order-export\n'
                 '\n'
                 '# 用三方对比看清「共同祖先」是什么样\n'
                 'git mergetool\n'
                 '\n'
                 '# 只想看自己这侧的改动\n'
                 'git diff --ours path/to/File.java\n'
                 '# 只想看对方那侧的\n'
                 'git diff --theirs path/to/File.java\n'
                 '\n'
                 '# 解决后标记并继续\n'
                 'git add path/to/File.java\n'
                 'git commit'),
                ('PARAGRAPH', None, None,
                 '理解冲突的关键是「共同祖先」：三方差分（base / ours / theirs）能看出两边各自改了什么，'
                 '很多冲突其实是「一边重命名、一边改内容」，正确答案是保留重命名同时应用内容改动，'
                 '而不是二选一。'
                 '解决完必须做两件事：跑一遍测试，以及搜一遍冲突标记（<<<<<<< 之类）有没有漏在文件里被提交。'),
                ('TABLE', None, '冲突的常见形态',
                 '| 形态 | 表现 | 处理要点 |\n'
                 '| --- | --- | --- |\n'
                 '| 同段不同改 | 两边都改了同一行 | 判断语义，可能要合并两者 |\n'
                 '| 一方重命名 | 文件改名 vs 内容修改 | 用 git mv 保留重命名 |\n'
                 '| 一方删除 | 删除 vs 修改 | 确认删除意图，别盲目保留 |\n'
                 '| 大量格式冲突 | 缩进/换行差异 | 统一格式化工具，单独提交 |\n'
                 '| 二进制冲突 | 图片、jar | 只能二选一，需人工确认 |'),
                ('TIP', None, '冲突越早解决越便宜',
                 '分支活三天和活三周，冲突量差一个数量级。'
                 '养成习惯：每天开工先 git fetch + rebase 主干，把小冲突当场解决，'
                 '别攒到合并前一次性面对二十个文件。'
                 '另外格式统一（.editorconfig + 格式化工具）能消掉一大半「假冲突」——'
                 '那些只是缩进和换行不同的冲突，纯粹浪费时间。'),
            ],
        },
        {
            'slug': 'git-undo-revert',
            'title': '撤销、回退与找回',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'git 的「撤销」有五个层级，用错层级的后果从「丢一行改动」到「污染共享历史」不等。'
                 '判断依据只有两条：改动提交了没有、推送了没有。'
                 '已推送到共享分支的提交，永远用 revert 而不是 reset——reset 会重写历史，别人拉取后一片混乱。'),
                ('CODE', 'bash', '按场景选命令',
                 '# 1. 工作区改了但没 add：丢弃\n'
                 'git restore path/to/File.java\n'
                 '\n'
                 '# 2. 已 add 但没 commit：取消暂存，改动还在\n'
                 'git restore --staged path/to/File.java\n'
                 '\n'
                 '# 3. 已 commit 但没推：软回退，改动回到暂存区\n'
                 'git reset --soft HEAD~1\n'
                 '\n'
                 '# 4. 已推送：反向提交，历史保留，最安全\n'
                 'git revert 9f3c1ab\n'
                 '\n'
                 '# 5. 手滑 reset 丢了提交：从 reflog 找回\n'
                 'git reflog\n'
                 'git reset --hard HEAD@{2}\n'
                 '\n'
                 '# 只想把某个文件恢复到某个版本\n'
                 'git checkout 9f3c1ab -- path/to/File.java'),
                ('PARAGRAPH', None, None,
                 'reflog 是最后的保险：只要提交过，哪怕 reset 到很早的位置，reflog 里都留着那条记录（默认保留 90 天）。'
                 '很多人以为「reset 了就没了」，其实只是 HEAD 移走了，提交对象还在。'
                 '--hard 是唯一真正危险的操作——它会覆盖工作区未提交的改动，那些东西 reflog 救不回来。'
                 '用 --hard 之前先 git stash 或确认工作区干净。'),
                ('TABLE', None, '撤销命令对照',
                 '| 场景 | 命令 | 是否改写历史 | 风险 |\n'
                 '| --- | --- | --- | --- |\n'
                 '| 丢弃工作区改动 | git restore 文件 | 否 | 未提交内容丢失 |\n'
                 '| 取消暂存 | git restore --staged | 否 | 无 |\n'
                 '| 撤销本地提交 | git reset --soft/--mixed | 是 | 仅限未推送 |\n'
                 '| 撤销已推送提交 | git revert | 否 | 无，推荐 |\n'
                 '| 找回丢失提交 | git reflog + reset | 视情况 | 90 天内有效 |\n'
                 '| 暂存现场 | git stash | 否 | 容易忘，记得 pop |'),
                ('TIP', None, 'revert 一个合并提交要带 -m',
                 '合并提交有两个父提交，git 不知道你要回到哪一边，直接 revert 会报错。'
                 'git revert -m 1 <merge-commit> 表示「保留第一父（主干）那一侧」。'
                 '但要注意：revert 掉合并后再想把那个分支合进来，git 会认为「已经合过了」，'
                 '需要先 revert 掉那次 revert。这类操作最好在群里说一声，别一个人默默改历史。'),
            ],
        },
    ],
})

# ── 第 3 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '协作流程',
    'lessons': [
        {
            'slug': 'pr-review-flow',
            'title': 'PR 与代码评审',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'PR 的价值不只是「找人看一遍代码」，它是把「改动意图、验证证据、影响范围」三件事固定下来的载体。'
                 '一个好的 PR 应该让评审者不用问就能知道：为什么要改、改了哪些地方、怎么验证的、有什么风险。'
                 '描述写得敷衍的 PR，评审质量一定也敷衍。'),
                ('CODE', None, '一份能被高效评审的 PR 描述',
                 '## 做了什么\n'
                 '订单导出接口支持按时间区间筛选，导出上限从 1000 条放宽到 10000 条（异步任务）。\n'
                 '\n'
                 '## 为什么\n'
                 '客户反馈月度对账要分十次导，每次都要重新选条件。关联工单 #4821。\n'
                 '\n'
                 '## 怎么验证\n'
                 '- [x] 单测：区间边界、跨月、空结果三个用例\n'
                 '- [x] 本地起服务，用 12000 条数据验证分批与进度回调\n'
                 '- [ ] 预发环境回归（待部署后补）\n'
                 '\n'
                 '## 风险与回滚\n'
                 '异步导出走新的线程池，已配独立队列与超时；出问题可关开关 order.export.async=false 回退到同步。\n'
                 '\n'
                 '## 截图\n'
                 '（导出进度页面）'),
                ('PARAGRAPH', None, None,
                 '这份描述的结构值得照抄：做了什么（结论先行）、为什么（动机与工单）、怎么验证（可核对的证据）、'
                 '风险与回滚（评审者最关心的部分）。'
                 '「怎么验证」这一栏最关键——它把「我觉得没问题」变成「我做了这些检查」，'
                 '评审者可以直接判断检查是否充分，而不是重新跑一遍。'),
                ('TABLE', None, '评审关注点与常见问题',
                 '| 关注点 | 该看什么 | 常见问题 |\n'
                 '| --- | --- | --- |\n'
                 '| 正确性 | 边界、空值、异常路径 | 只测了正常流程 |\n'
                 '| 影响面 | 改了公共方法、全局配置 | 没评估其他调用方 |\n'
                 '| 可读性 | 命名、函数长度、注释 | 一个方法 200 行 |\n'
                 '| 测试 | 是否覆盖新分支 | 只改实现没加测试 |\n'
                 '| 安全 | 输入校验、权限、日志脱敏 | 把密码打进日志 |\n'
                 '| 性能 | N+1 查询、循环里调远程 | 列表页逐条查详情 |'),
                ('TIP', None, 'PR 要小，评审要及时',
                 '超过 400 行的 PR，评审质量会断崖式下降——人看不完，最后只能「看起来没问题」点通过。'
                 '把大改动拆成「先加能力（不接线）、再接线、再删旧代码」几个 PR，每个都能在半小时内看完。'
                 '另外评审别拖过一天：拖久了作者已经开始做下一件事，改起来成本翻倍，你也失去了上下文。'),
            ],
        },
        {
            'slug': 'git-tag-release',
            'title': '标签与发布记录',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '标签是「发布」这件事在 git 里的锚点。它把「某个时刻的代码」固定下来，'
                 '让「线上跑的是哪份代码」这个问题有确定的答案。'
                 '轻量标签只是一个指针，附注标签带作者、时间、说明，还能签名——发布必须用附注标签。'),
                ('CODE', 'bash', '打一个可追溯的发布标签',
                 '# 附注标签（推荐）：带说明，可签名\n'
                 'git tag -a v1.4.2 -m "1.4.2 订单导出支持时间区间"\n'
                 '\n'
                 '# 签名标签：能验证「这个 tag 确实是某人打的」\n'
                 'git tag -s v1.4.3 -m "1.4.3 修复缓存 TTL"\n'
                 '\n'
                 '# 推送标签（普通 push 不会推标签）\n'
                 'git push origin v1.4.2\n'
                 'git push --tags\n'
                 '\n'
                 '# 查看标签指向哪个提交\n'
                 'git show v1.4.2 --stat\n'
                 '\n'
                 '# 从标签生成发布说明：两个标签之间的提交\n'
                 'git log --oneline v1.4.1..v1.4.2\n'
                 '\n'
                 '# 删错了的标签（本地与远端都要删）\n'
                 'git tag -d v1.4.2\n'
                 'git push origin :refs/tags/v1.4.2'),
                ('PARAGRAPH', None, None,
                 '发布说明不用手写，git log 两个标签之间的提交就是素材。'
                 '前提是提交信息本身规范（上一章讲的那套），否则生成出来是一堆「update」「fix bug」。'
                 '标签命名统一带 v 前缀、语义化版本三段，排序和工具识别都省事。'
                 '注意普通 git push 不会推标签，很多人打完标签以为发出去了，CI 里却找不到。'),
                ('TABLE', None, '标签使用要点',
                 '| 事项 | 做法 | 原因 |\n'
                 '| --- | --- | --- |\n'
                 '| 类型 | 用 -a 附注标签 | 带元信息，可追溯 |\n'
                 '| 时机 | 发布动作发生时 | 与线上版本一一对应 |\n'
                 '| 位置 | 打在主干上 | 不从分支发布 |\n'
                 '| 推送 | git push origin 标签名 | 普通 push 不推标签 |\n'
                 '| 删除 | 本地与远端都删 | 否则下次 fetch 又回来 |\n'
                 '| 不可变 | 打过就不改 | 改标签等于篡改发布记录 |'),
                ('TIP', None, '不要移动已发布的标签',
                 '发现 1.4.2 有问题，正确做法是发 1.4.3，而不是把 1.4.2 的标签挪到新提交上。'
                 '标签一旦被 CI 用过、被部署记录引用过，移动它就让「1.4.2 对应哪份代码」永久失去意义，'
                 '线上出问题时无法复现当时的构建。这是少数几个「历史不可改写」的硬规矩。'),
            ],
        },
        {
            'slug': 'git-hooks',
            'title': '钩子与本地防线',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '钩子（hooks）是在 git 动作前后自动执行的脚本，最有用的是 pre-commit（提交前）和 pre-push（推送前）。'
                 '它能把「格式没跑、测试没跑、调试代码没删」这类低级问题挡在本地，'
                 '省掉一次 CI 往返的五分钟，也省掉一次被评审指出的尴尬。'),
                ('CODE', 'bash', '用 husky 管理钩子',
                 '# 安装（Node 项目最常见；Java 项目可用 pre-commit 框架）\n'
                 'npm i -D husky lint-staged\n'
                 'npx husky init\n'
                 '\n'
                 '# .husky/pre-commit：只检查暂存的文件，快\n'
                 'npx lint-staged\n'
                 '\n'
                 '# package.json 里配 lint-staged\n'
                 '# "lint-staged": {\n'
                 '#   "*.{ts,tsx}": ["eslint --fix", "prettier --write"],\n'
                 '#   "*.java": ["mvn -q spotless:apply"]\n'
                 '# }\n'
                 '\n'
                 '# .husky/commit-msg：校验提交信息格式\n'
                 '# npx commitlint --edit "$1"\n'
                 '\n'
                 '# 紧急情况跳过（别养成习惯）\n'
                 'git commit --no-verify -m "hotfix: ..."'),
                ('PARAGRAPH', None, None,
                 '钩子的设计原则是「快」：pre-commit 超过 5 秒，人就会开始用 --no-verify，钩子等于失效。'
                 '所以只跑 lint-staged（仅暂存文件）和格式化，全量测试放 pre-push 或干脆只放 CI。'
                 '另一个常见错误是把钩子写成「自动 git add」——它会让你的提交里混进没打算提交的改动，'
                 'review 时非常难解释。'),
                ('TABLE', None, '常用钩子与耗时预算',
                 '| 钩子 | 时机 | 该做什么 | 耗时上限 |\n'
                 '| --- | --- | --- | --- |\n'
                 '| pre-commit | 提交前 | 格式化、lint 暂存文件 | 5 秒 |\n'
                 '| commit-msg | 提交信息写完 | 校验格式 | 1 秒 |\n'
                 '| pre-push | 推送前 | 跑单元测试 | 60 秒 |\n'
                 '| pre-rebase | 变基前 | 保护主干 | 1 秒 |\n'
                 '| post-merge | 合并后 | 装依赖、跑迁移 | 30 秒 |'),
                ('TIP', None, '钩子不能当门禁',
                 '钩子只在本地生效，可以被 --no-verify 跳过，也可以因为新同事没装而完全不存在。'
                 '所以它是「加速器」，不是「守门员」：真正必须通过的检查（测试、扫描、构建）必须在 CI 上再跑一遍。'
                 '两层都有，本地快速反馈、CI 兜底，这是唯一可靠的组合。'),
            ],
        },
    ],
})

# ── 第 4 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '流水线基础',
    'lessons': [
        {
            'slug': 'ci-min-pipeline',
            'title': '最小 CI：构建与测试',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '持续集成的最小形态只有三步：拉代码、装依赖、跑构建和测试。它的价值不在「自动化」本身，'
                 '而在于把「能不能合」的判定从人变成机器，并且让这个判定在每次推送后几分钟内给出。'
                 '没有这层判定，主干是否可用就只能靠运气。'),
                ('FIGURE', None, '图 1 · 最小可用流水线的六个阶段', 'ci-min-pipeline'),
                ('CODE', 'yaml', '一份最小可用的流水线',
                 'name: ci\n'
                 'on:\n'
                 '  push:\n'
                 '    branches: [main]\n'
                 '  pull_request:\n'
                 'concurrency:\n'
                 '  group: ci-${{ github.ref }}\n'
                 '  cancel-in-progress: true\n'
                 'jobs:\n'
                 '  build:\n'
                 '    runs-on: ubuntu-latest\n'
                 '    steps:\n'
                 '      - uses: actions/checkout@v4\n'
                 '      - uses: actions/setup-java@v4\n'
                 '        with:\n'
                 '          java-version: "17"\n'
                 '          cache: maven\n'
                 '      - run: mvn -B -ntp verify\n'
                 '      - uses: actions/upload-artifact@v4\n'
                 '        if: always()\n'
                 '        with:\n'
                 '          name: surefire-reports\n'
                 '          path: target/surefire-reports/'),
                ('PARAGRAPH', None, None,
                 '几个关键决定。on 同时监听 push 到 main 和所有 pull_request，前者保证主干始终可发布，'
                 '后者让 PR 在合并前就被拦住。concurrency 让同一分支的新推送取消旧的运行——'
                 '连续推三次时只跑最后一次，省机器也省等待。if: always() 让测试报告在失败时也上传，'
                 '否则最需要报告的时候恰好没有。'),
                ('TABLE', None, '流水线阶段与耗时预算',
                 '| 阶段 | 做什么 | 典型耗时 | 失败后怎么办 |\n'
                 '| --- | --- | --- | --- |\n'
                 '| 检出 | checkout 代码 | 5 到 10 秒 | 检查权限与网络 |\n'
                 '| 装依赖 | 下载 maven/npm 包 | 30 秒到 2 分 | 看缓存是否命中 |\n'
                 '| 编译 | 编译主代码 | 30 到 60 秒 | 看首个编译错误 |\n'
                 '| 测试 | 单元测试 | 1 到 5 分 | 看失败用例与报告 |\n'
                 '| 打包 | 产出 jar/镜像 | 30 秒 | 看打包插件配置 |\n'
                 '| 上报 | 上传产物与报告 | 10 秒 | 检查路径与权限 |'),
                ('TIP', None, '让流水线真正有用的五个要点',
                 '① 本地一条命令必须能复现流水线：命令、参数、JDK 版本全部对齐，否则「本地能过线上挂」会反复发生。'
                 '② 测试必须是确定性的：依赖当前时间、随机数、网络、执行顺序的测试要修掉，不稳定测试比没有测试更糟。'
                 '③ 缓存依赖：maven 的 ~/.m2 和 npm 的 node_modules 不缓存，光下载就占一半时间。'
                 '④ 失败必须能定位：上传测试报告和日志，别让人去翻原始输出。'
                 '⑤ 主干必须始终绿：红了立刻修或回滚，允许红着过夜等于宣布 CI 失效。'),
            ],
        },
        {
            'slug': 'ci-pipeline-stages',
            'title': '阶段划分与并行',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '单个 job 串行跑所有事，时间会线性叠加。合理的做法是按「依赖关系」切成多个 job，'
                 '能并行的并行、能提前失败的提前失败。'
                 '一个常见的划分是：快速检查（lint、类型检查）→ 编译 → 测试（并行分片）→ 打包 → 集成测试。'),
                ('CODE', 'yaml', '按依赖切 job，能并行就并行',
                 'jobs:\n'
                 '  lint:\n'
                 '    runs-on: ubuntu-latest\n'
                 '    steps:\n'
                 '      - uses: actions/checkout@v4\n'
                 '      - run: mvn -B -ntp spotless:check\n'
                 '\n'
                 '  test:\n'
                 '    needs: lint\n'
                 '    runs-on: ubuntu-latest\n'
                 '    strategy:\n'
                 '      matrix:\n'
                 '        shard: [1, 2, 3]\n'
                 '    steps:\n'
                 '      - uses: actions/checkout@v4\n'
                 '      - run: mvn -B -ntp test -Dshard=${{ matrix.shard }}\n'
                 '\n'
                 '  package:\n'
                 '    needs: test\n'
                 '    runs-on: ubuntu-latest\n'
                 '    steps:\n'
                 '      - uses: actions/checkout@v4\n'
                 '      - run: mvn -B -ntp package -DskipTests'),
                ('PARAGRAPH', None, None,
                 'needs 决定依赖，没有 needs 关系的 job 会并行。'
                 '把 lint 放最前面单独一个 job，是因为它最便宜最快（十几秒），'
                 '格式错了立刻失败，不用等编译和测试。'
                 '测试分片（matrix + 分片参数）能把 10 分钟压到 4 分钟，代价是要按分片切分用例集'
                 '（按类名哈希或按测试标签），不然各分片负载不均，快的等慢的。'),
                ('TABLE', None, '阶段划分原则',
                 '| 原则 | 做法 | 收益 |\n'
                 '| --- | --- | --- |\n'
                 '| 越快越前 | lint、类型检查先跑 | 十几秒给出反馈 |\n'
                 '| 无依赖就并行 | 多个模块同时构建 | 时间不叠加 |\n'
                 '| 失败即停 | needs 链式依赖 | 不浪费后续资源 |\n'
                 '| 重活分片 | 测试矩阵并行 | 线性缩短时间 |\n'
                 '| 产物传递 | artifact 而非重跑 | 避免重复构建 |'),
                ('TIP', None, '别为了并行把简单的事搞复杂',
                 '三个 job 能压到 3 分钟的流水线，拆成八个 job 可能只剩 2 分钟，但排障难度翻倍——'
                 '到底哪一步挂的要挨个点开看。'
                 '先测出真实瓶颈（多数时候是依赖下载和集成测试），只优化那一段。'
                 '总时长 5 分钟以内就别折腾并行了，人力成本比机器贵。'),
            ],
        },
        {
            'slug': 'ci-cache-artifact',
            'title': '缓存与产物传递',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'CI 每次都是干净的机器，所有东西都要重新下载。缓存（cache）解决「依赖重复下载」，'
                 '产物（artifact）解决「job 之间传递构建结果」。这两个概念经常被混用，'
                 '用错了要么缓存不命中，要么产物拿不到。区分很简单：cache 是「下次还用得上」，artifact 是「下一步马上要用」。'),
                ('CODE', 'yaml', '缓存依赖、传递产物',
                 '# 缓存：key 里带上锁文件的哈希，依赖变了自动失效\n'
                 '- uses: actions/cache@v4\n'
                 '  with:\n'
                 '    path: ~/.m2/repository\n'
                 '    key: m2-${{ hashFiles(\'**/pom.xml\') }}\n'
                 '    restore-keys: |\n'
                 '      m2-\n'
                 '\n'
                 '# 产物：job 之间传构建结果\n'
                 '- uses: actions/upload-artifact@v4\n'
                 '  with:\n'
                 '    name: app-jar\n'
                 '    path: target/*.jar\n'
                 '    retention-days: 7\n'
                 '\n'
                 '# 下游 job 取用\n'
                 '- uses: actions/download-artifact@v4\n'
                 '  with:\n'
                 '    name: app-jar\n'
                 '    path: target/'),
                ('PARAGRAPH', None, None,
                 '缓存的 key 设计是关键：用 pom.xml 的哈希，依赖没变就命中，变了就重建——'
                 '这比用固定 key 正确得多（固定 key 一旦写入就不再更新，依赖升级后仍用旧缓存）。'
                 'restore-keys 是前缀匹配的兜底，哈希对不上时退而求其次用最近一次的缓存，'
                 '虽然可能不全，但比从零下载快。'
                 '产物则有明确的生命周期，默认保留几天，别拿它当长期存储。'),
                ('TABLE', None, '缓存与产物的区别',
                 '| 维度 | cache | artifact |\n'
                 '| --- | --- | --- |\n'
                 '| 目的 | 加速后续运行 | 在 job 之间传文件 |\n'
                 '| 生命周期 | 可跨多次运行，有容量上限 | 单次运行内，按天保留 |\n'
                 '| key | 需要显式设计 | 按名字取 |\n'
                 '| 命中失败 | 静默重建，不影响正确性 | 下游直接报错 |\n'
                 '| 典型内容 | 依赖目录、构建缓存 | jar、测试报告、镜像 |'),
                ('TIP', None, '缓存不要缓存 node_modules',
                 'node_modules 里有大量平台相关的二进制和符号链接，跨机器还原后经常出现「模块找不到」或「binding 版本不对」。'
                 '正确做法是缓存包管理器的下载缓存（~/.npm、~/.m2、~/.gradle），安装步骤仍然执行——'
                 '它很快，因为包已经在本地缓存里。缓存安装结果看起来省了几秒，出问题时排查要几小时。'),
            ],
        },
    ],
})

# ── 第 5 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '质量门禁',
    'lessons': [
        {
            'slug': 'lint-test-gate',
            'title': '把检查变成门禁',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '「跑一下 lint」和「lint 不过就不许合」是两个完全不同的事。'
                 '前者是建议，后者才是门禁。门禁的意义在于把标准从「靠人记得」变成「靠系统强制」——'
                 '新人不需要知道规范，提交时自然被纠正。'),
                ('CODE', 'yaml', '把检查接成必需状态',
                 'jobs:\n'
                 '  quality:\n'
                 '    runs-on: ubuntu-latest\n'
                 '    steps:\n'
                 '      - uses: actions/checkout@v4\n'
                 '\n'
                 '      # 格式：不通过就失败，而不是只报告\n'
                 '      - run: mvn -B -ntp spotless:check\n'
                 '\n'
                 '      # 静态分析：只对新增问题失败\n'
                 '      - run: mvn -B -ntp spotbugs:check\n'
                 '\n'
                 '      # 测试 + 覆盖率阈值\n'
                 '      - run: mvn -B -ntp verify\n'
                 '\n'
                 '      # 依赖漏洞\n'
                 '      - run: mvn -B -ntp org.owasp:dependency-check-maven:check\n'
                 '\n'
                 '# 仓库设置里把这些 job 设为 required status checks\n'
                 '# 并在 main 分支开启「Require status checks to pass」'),
                ('PARAGRAPH', None, None,
                 '只写了 workflow 还不够，必须到仓库设置里把它设为必需检查，否则红的 PR 照样能合。'
                 '另一个关键是「历史债务」：一个从没跑过 lint 的老项目全量开启会立刻几千个错误，'
                 '没人会去修。这时候要么用增量检查（只检查改动行），要么先生成基线文件把现存问题冻结，'
                 '新增的才失败。'),
                ('TABLE', None, '几类门禁的取舍',
                 '| 检查 | 严格程度 | 建议 |\n'
                 '| --- | --- | --- |\n'
                 '| 格式化 | 全量强制、可自动修 | 直接开，配 --fix 让本地自己修 |\n'
                 '| 静态分析 | 只对新增问题 | 老项目容易积压，用基线 |\n'
                 '| 单测 | 必须全绿 | 不稳定测试必须修或删 |\n'
                 '| 覆盖率 | 只设下限不设上限 | 增量覆盖率比整体覆盖率有意义 |\n'
                 '| 依赖漏洞 | 只拦高危 | 全拦会因一个传递依赖卡死 |\n'
                 '| 性能测试 | 只做趋势不做门禁 | 波动太大，容易误报 |'),
                ('TIP', None, '门禁红了要能一眼看出怎么修',
                 '报错信息里直接给出修复命令（mvn spotless:apply），比一句「格式不符合规范」有用十倍。'
                 '门禁的目标是让人快速通过，不是证明他错了。'
                 '如果某个检查每次都要人手动绕过，说明它的规则和团队实际做法脱节，应该改规则，而不是要求大家更自律。'),
            ],
        },
        {
            'slug': 'coverage-gate',
            'title': '覆盖率该怎么用',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '覆盖率是「测了多少代码」，不是「测得对不对」。一个把所有断言都删掉的测试套件也能跑到 90% 覆盖率。'
                 '所以覆盖率适合当「发现盲区」的探照灯，不适合当「质量达标」的奖状。把它设成硬门禁时，'
                 '必须清楚它在防什么：防的是「新写的代码完全没测」。'),
                ('CODE', 'bash', '生成并检查覆盖率',
                 '# 生成报告（JaCoCo）\n'
                 'mvn -B -ntp test jacoco:report\n'
                 '# 报告在 target/site/jacoco/index.html\n'
                 '\n'
                 '# 设置下限：低于阈值构建失败\n'
                 'mvn -B -ntp jacoco:check \\\n'
                 '  -Djacoco.haltOnFailure=true \\\n'
                 '  -Djacoco.rules.rule.element=CLASS \\\n'
                 '  -Djacoco.rules.rule.limits.limit.minimum=0.60\n'
                 '\n'
                 '# 更有用的是「增量覆盖率」：只看这次改动涉及的行\n'
                 '# 很多平台（SonarQube、Codecov）原生支持\n'
                 '\n'
                 '# 看哪个包最差，优先补\n'
                 'grep -o \'Total[^%]*%\' target/site/jacoco/index.html | head'),
                ('PARAGRAPH', None, None,
                 '整体覆盖率有个致命问题：老代码的高覆盖率会掩盖新代码的零覆盖。'
                 '一个 80% 的项目，新加一个模块完全没测，整体只掉到 79%，门禁照样通过。'
                 '所以真正有效的指标是「本次改动行的覆盖率」，通常设 70%~80%。'
                 '对老项目来说，这个指标还能让覆盖率自然爬升，不用专门做「补测试」的专项。'),
                ('TABLE', None, '覆盖率指标的用法',
                 '| 指标 | 防什么 | 局限 |\n'
                 '| --- | --- | --- |\n'
                 '| 行覆盖率 | 代码完全没执行 | 执行了不等于验证了 |\n'
                 '| 分支覆盖率 | 只测了 if 的一半 | 计算复杂，容易被忽略 |\n'
                 '| 增量覆盖率 | 新代码没测 | 依赖工具支持 |\n'
                 '| 变异测试 | 断言是否有效 | 极慢，只适合核心模块 |\n'
                 '| 整体覆盖率 | 大致水位 | 老代码会掩盖新问题 |'),
                ('TIP', None, '别为覆盖率写无断言测试',
                 '门禁一设，就有人写「调用一下方法，不报错就算过」的测试来凑数。'
                 '这类测试让覆盖率好看，但一个 bug 都抓不到，还增加了维护成本（改接口就得改它们）。'
                 '评审时专门盯这类测试：没有断言的、只断言不为 null 的、mock 掉一切只验证调用次数的。'
                 '覆盖率的价值在「有没有想清楚要验证什么」，不在数字。'),
            ],
        },
    ],
})

# ── 第 6 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '构建与产物',
    'lessons': [
        {
            'slug': 'build-artifact',
            'title': '构建产物的管理',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '构建产物（jar、war、前端静态文件、镜像）应该「一次构建、多处部署」，'
                 '而不是「每个环境重新构建一次」。重新构建意味着环境不同、依赖版本可能漂移、'
                 '构建时间不同，最后「测试环境通过、生产失败」的原因可能只是那次构建恰好拉到了新版依赖。'),
                ('CODE', 'bash', '可复现的构建',
                 '# 固定版本、跳过动态解析，构建结果才可复现\n'
                 'mvn -B -ntp -Dreproducible \\\n'
                 '    -Dproject.build.outputTimestamp=2026-01-01T00:00:00Z \\\n'
                 '    package\n'
                 '\n'
                 '# 产物命名带版本与提交号，一眼能追溯\n'
                 '# app-1.4.2-9f3c1ab.jar\n'
                 '\n'
                 '# 校验产物完整性\n'
                 'sha256sum target/app-1.4.2.jar > app-1.4.2.jar.sha256\n'
                 '\n'
                 '# 把 jar 与校验文件一起上传为产物\n'
                 '# 部署时先校验再启动\n'
                 'sha256sum -c app-1.4.2.jar.sha256'),
                ('PARAGRAPH', None, None,
                 '可复现构建的关键是消除不确定性：时间戳（outputTimestamp）、文件顺序、依赖版本范围。'
                 'Maven 默认会把构建时间写进 jar，导致同样代码两次构建的哈希不同，'
                 '「这个产物是不是那次提交的」就无法用哈希验证。'
                 '固定时间戳后，同代码同依赖必然产出同一个哈希，这才叫可复现。'),
                ('TABLE', None, '产物管理要点',
                 '| 要点 | 做法 | 收益 |\n'
                 '| --- | --- | --- |\n'
                 '| 一次构建 | 构建一次，产物推到各环境 | 避免环境差异 |\n'
                 '| 命名可追溯 | 版本 + 提交短哈希 | 线上问题能定位代码 |\n'
                 '| 完整性校验 | 附 sha256 | 传输损坏可发现 |\n'
                 '| 保留策略 | 按发布保留 N 个版本 | 支持回滚又不爆存储 |\n'
                 '| 不可变 | 同一版本不覆盖 | 与标签策略一致 |'),
                ('TIP', None, '别在部署机器上构建',
                 '「登录服务器 git pull && mvn package」是中小团队常见的做法，问题很多：'
                 '服务器上装了编译工具链（攻击面变大）、构建过程消耗生产资源、'
                 '构建失败时线上处于半更新状态、无法确认产物与代码的对应关系。'
                 '正确流程是 CI 构建 → 推仓库 → 部署只做拉取和替换。'),
            ],
        },
        {
            'slug': 'image-build-ci',
            'title': '在 CI 里构建镜像',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '在 CI 里构建镜像和本地构建有两处关键差异：缓存默认不存在、需要登录仓库才能推。'
                 '如果不处理，每次 CI 都要从零拉基础镜像、重下依赖，构建时间可能是本地的五倍。'
                 '现代方案是用 BuildKit 的 registry 缓存，把层缓存存到镜像仓库里跨机器复用。'),
                ('CODE', 'yaml', '带缓存的镜像构建',
                 '- name: 构建并推送镜像\n'
                 '  uses: docker/build-push-action@v6\n'
                 '  with:\n'
                 '    context: .\n'
                 '    push: true\n'
                 '    tags: |\n'
                 '      registry.example.com/team/api:${{ github.sha }}\n'
                 '      registry.example.com/team/api:latest\n'
                 '    cache-from: type=registry,ref=registry.example.com/team/api:buildcache\n'
                 '    cache-to: type=registry,ref=registry.example.com/team/api:buildcache,mode=max\n'
                 '    platforms: linux/amd64\n'
                 '    provenance: true\n'
                 '\n'
                 '# 登录（token 放 secrets，别写明文）\n'
                 '# docker/login-action@v3 配 username + password'),
                ('PARAGRAPH', None, None,
                 'cache-from 和 cache-to 指向同一个 tag，第一次构建时是空的（等于没缓存），'
                 '之后就一直在用。mode=max 会把中间层也缓存，比默认的 min 命中率高，代价是存储更多。'
                 'provenance: true 生成构建来源证明（谁在什么时间用什么源码构建的），'
                 '供应链安全审计会看这个。跨架构构建记得指定 platforms，否则在 arm 的 runner 上构建出 arm 镜像。'),
                ('TABLE', None, 'CI 构建镜像的检查项',
                 '| 项目 | 做法 | 不做的后果 |\n'
                 '| --- | --- | --- |\n'
                 '| 层缓存 | registry cache | 每次构建 5 到 10 分钟 |\n'
                 '| 登录 | token 存 secrets | 推送 401 |\n'
                 '| 平台 | 显式 --platform | arm 镜像跑不了 x86 |\n'
                 '| 标签 | SHA + 环境指针 | 无法回滚 |\n'
                 '| 扫描 | 推送前 trivy | 带漏洞镜像上线 |\n'
                 '| 来源证明 | provenance | 审计无法追溯 |'),
                ('TIP', None, '缓存 tag 要单独一个',
                 '不要把 buildcache 和应用镜像用同一个 tag——缓存层数据会和应用镜像混在一起，'
                 '镜像体积变大，而且每次构建都在改这个 tag，回滚时看起来「同一个 tag 对应不同内容」。'
                 '用 api:buildcache 这样的独立 tag，与应用镜像完全分开。'),
            ],
        },
    ],
})

# ── 第 7 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '发布与部署',
    'lessons': [
        {
            'slug': 'cd-deploy-stage',
            'title': '从 CI 到部署',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'CI 到 CD 的分界线是「动生产环境」。多数团队的安全做法是分环境推进：'
                 '合入主干自动部署到测试环境，打标签后部署到预发，人工确认再上生产。'
                 '每一步都要有明确的门槛和可回退点，而不是一条流水线直通到底。'),
                ('CODE', 'yaml', '分环境推进的流水线',
                 'jobs:\n'
                 '  deploy-staging:\n'
                 '    if: github.ref == \'refs/heads/main\'\n'
                 '    needs: build\n'
                 '    environment: staging\n'
                 '    runs-on: ubuntu-latest\n'
                 '    steps:\n'
                 '      - run: ./deploy.sh staging ${{ github.sha }}\n'
                 '\n'
                 '  deploy-prod:\n'
                 '    if: startsWith(github.ref, \'refs/tags/v\')\n'
                 '    needs: deploy-staging\n'
                 '    environment:\n'
                 '      name: production\n'
                 '      url: https://app.example.com\n'
                 '    runs-on: ubuntu-latest\n'
                 '    steps:\n'
                 '      # 这里会等待人工审批（environment 配 reviewers）\n'
                 '      - run: ./deploy.sh prod ${{ github.sha }}\n'
                 '      - run: ./smoke-test.sh https://app.example.com'),
                ('PARAGRAPH', None, None,
                 'environment 配了 reviewers 之后，这个 job 会停在「等待审批」，'
                 '有人点了 Approve 才继续——这就是人工闸门，比在群里喊「谁来点一下」可靠。'
                 'if 条件把「部署测试」绑定到主干推送、「部署生产」绑定到打标签，'
                 '两个动作的语义就分开了：前者是「代码合了」，后者是「决定发布」。'),
                ('TABLE', None, '环境推进的门槛',
                 '| 环境 | 触发条件 | 门槛 | 回滚方式 |\n'
                 '| --- | --- | --- | --- |\n'
                 '| 开发 | 任意分支推送 | 无 | 无需 |\n'
                 '| 测试 | 合入主干 | 构建与单测通过 | 重新部署上一版 |\n'
                 '| 预发 | 打标签或手动 | 集成测试通过 | 重新部署上一版 |\n'
                 '| 生产 | 人工审批 | 冒烟通过、有回滚方案 | 切回上一版镜像 |'),
                ('TIP', None, '部署脚本要幂等且可重入',
                 '部署中途失败（网络断、机器重启）后重跑，脚本必须能继续或安全地重来，'
                 '而不是留下半新半旧的状态。做法：每一步先检查当前状态再决定是否执行，'
                 '版本标记写在显眼的地方（比如 /opt/app/CURRENT_VERSION），'
                 '重跑时能看出「已经部署到哪一步」。'),
            ],
        },
        {
            'slug': 'release-rollback',
            'title': '回滚的可靠性',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '回滚能力决定了你敢不敢快速发布。一个「回滚要半小时、还得改数据库」的系统，'
                 '团队会本能地减少发布频率，问题积压，最后一次性大爆炸。'
                 '所以回滚不是应急手段，是要在架构和流程里预先设计好的能力。'),
                ('CODE', 'bash', '可执行的回滚脚本',
                 '#!/usr/bin/env bash\n'
                 'set -euo pipefail\n'
                 '\n'
                 '# 回滚 = 把版本指针切回上一个已知good版本\n'
                 'CURRENT=$(cat /opt/app/CURRENT_VERSION)\n'
                 'PREVIOUS=$(cat /opt/app/PREVIOUS_VERSION)\n'
                 '\n'
                 'echo "从 $CURRENT 回滚到 $PREVIOUS"\n'
                 '\n'
                 '# 1. 拉取旧镜像（应该在本地或仓库里还在）\n'
                 'docker pull registry.example.com/team/api:$PREVIOUS\n'
                 '\n'
                 '# 2. 切换\n'
                 'docker compose up -d --no-deps api\n'
                 '\n'
                 '# 3. 验证\n'
                 'for i in $(seq 1 30); do\n'
                 '  if curl -fsS http://localhost:8080/actuator/health; then\n'
                 '    echo "回滚成功"; echo "$PREVIOUS" > /opt/app/CURRENT_VERSION\n'
                 '    exit 0\n'
                 '  fi\n'
                 '  sleep 2\n'
                 'done\n'
                 'echo "回滚后健康检查失败，需要人工介入" >&2\n'
                 'exit 1'),
                ('PARAGRAPH', None, None,
                 '这个脚本的核心是「记录两个版本指针」：每次正常部署时把当前版本写入 PREVIOUS，'
                 '新版本写入 CURRENT。回滚就是把 PREVIOUS 部署回去。'
                 '没有这层记录，回滚时就只能凭记忆「大概是昨天那版」，很容易滚错。'
                 '脚本里必须包含验证步骤——回滚本身也可能失败，失败要立刻告警而不是静默退出。'),
                ('TABLE', None, '回滚可能失败的原因',
                 '| 原因 | 表现 | 预防 |\n'
                 '| --- | --- | --- |\n'
                 '| 旧镜像被清理 | pull 不到 | 保留最近 N 个版本 |\n'
                 '| 数据库已迁移 | 旧代码读不了新表 | 迁移分「兼容/切换/清理」三步 |\n'
                 '| 配置已改 | 旧代码不认识新配置 | 配置向后兼容，未知键忽略 |\n'
                 '| 缓存格式变了 | 反序列化失败 | 缓存加版本前缀，或直接清 |\n'
                 '| 依赖服务已升级 | 接口不兼容 | 接口版本化，保留旧版本一段时间 |'),
                ('TIP', None, '数据库迁移是回滚的最大障碍',
                 '代码回滚是一分钟的事，数据库回滚可能是一小时加丢数据。'
                 '所以迁移必须遵守「扩展-收缩」模式：先加新字段（新旧代码都能跑），'
                 '再切读写到新字段，确认稳定后才删旧字段。'
                 '任何「直接改字段类型/重命名」的迁移都会让回滚变成不可能，必须拆成多次发布。'),
            ],
        },
        {
            'slug': 'version-tagging',
            'title': '版本号与发布说明',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '版本号是团队和外界沟通「这次改了什么性质的东西」的压缩编码。'
                 '语义化版本（主.次.补丁）的约定是：不兼容改动升主版本、向后兼容的新功能升次版本、'
                 '修 bug 升补丁。它的价值在于让人看到版本号就能判断「升级要不要改代码」。'),
                ('CODE', 'bash', '版本号的产生与校验',
                 '# 从提交历史判断该升哪一位\n'
                 'git log --oneline v1.4.1..HEAD\n'
                 '# 有 feat 提交 -> 升次版本 1.5.0\n'
                 '# 只有 fix 提交 -> 升补丁 1.4.2\n'
                 '# 有 BREAKING CHANGE -> 升主版本 2.0.0\n'
                 '\n'
                 '# 用工具自动算（conventional commits + standard-version）\n'
                 'npx standard-version --release-as minor\n'
                 '\n'
                 '# 生成变更日志\n'
                 'npx conventional-changelog -p angular -i CHANGELOG.md -s\n'
                 '\n'
                 '# 校验当前版本与 tag 一致\n'
                 'grep "<version>" pom.xml\n'
                 'git describe --tags --abbrev=0'),
                ('PARAGRAPH', None, None,
                 '手工判断版本号一定会出错，尤其在有几十个提交的发布里。'
                 '把提交信息规范（feat/fix/BREAKING CHANGE）和版本号自动推导接起来，'
                 '版本号就变成提交历史的推论，而不是某个人的判断。'
                 '0.x 阶段的库可以宽松些，但一旦对外的 API 稳定，就应该严格守约定。'),
                ('TABLE', None, '版本号变更规则',
                 '| 改动性质 | 版本变化 | 示例 |\n'
                 '| --- | --- | --- |\n'
                 '| 不兼容的 API 变更 | 主版本 +1 | 1.4.2 → 2.0.0 |\n'
                 '| 向后兼容的新功能 | 次版本 +1 | 1.4.2 → 1.5.0 |\n'
                 '| 向后兼容的修复 | 补丁 +1 | 1.4.2 → 1.4.3 |\n'
                 '| 仅内部重构 | 补丁 +1 或不发版 | 视是否影响产物 |\n'
                 '| 预发布 | 加后缀 | 1.5.0-rc.1 |'),
                ('TIP', None, '发布说明写给用户，不是写给 git',
                 'CHANGELOG 直接从提交信息生成时，会出现「fix: 修正 TTL 单位」这种内部视角的条目，'
                 '用户看不懂。发布说明应该按「影响」组织：新增了什么能力、修了哪个用户能感知的问题、'
                 '有没有需要用户配合的变更（配置项、接口、数据格式）。'
                 '生成之后要人工过一遍，这是少数值得手工打磨的文档。'),
            ],
        },
    ],
})

# ── 第 8 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '流水线排障',
    'lessons': [
        {
            'slug': 'ci-debug-fail',
            'title': '流水线挂了怎么查',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '流水线失败分三类：代码真的有问题、环境不一致、流水线自身配置错。'
                 '排查顺序应该是「先在本地复现」，因为本地有调试器、有完整日志、可以反复试。'
                 '只有在本地跑不出问题时，才去怀疑环境和配置。上来就改 YAML 是最费时的做法。'),
                ('CODE', 'bash', '按顺序缩小范围',
                 '# 1. 本地用完全一样的命令跑\n'
                 'mvn -B -ntp verify\n'
                 '\n'
                 '# 2. 一致就查环境：JDK 版本、Maven 版本、操作系统\n'
                 'java -version && mvn -v\n'
                 '\n'
                 '# 3. 依赖差异：CI 是干净缓存，本地可能有脏缓存\n'
                 'mvn -B -ntp -U clean verify\n'
                 '\n'
                 '# 4. 测试顺序依赖：本地单跑过、全量跑挂\n'
                 'mvn -B -ntp test -Dsurefire.runOrder=alphabetical\n'
                 '\n'
                 '# 5. 时区与locale差异\n'
                 'TZ=UTC LANG=C mvn -B -ntp verify\n'
                 '\n'
                 '# 6. 并发问题：本地单线程，CI 多核\n'
                 'mvn -B -ntp test -DforkCount=4'),
                ('PARAGRAPH', None, None,
                 '「本地能过、CI 挂」最常见的四个原因：JDK 版本不同（本地 21、CI 17）、'
                 '时区不同（本地东八区、CI 是 UTC，涉及日期边界的测试就挂）、'
                 '测试之间有隐藏依赖（本地按某种顺序跑恰好通过）、'
                 '以及依赖缓存脏（本地有旧版本、CI 拉到新版）。'
                 '一条条排下来，比盯着 CI 日志猜要快得多。'),
                ('TABLE', None, '失败类型与定位方法',
                 '| 现象 | 可能原因 | 定位方法 |\n'
                 '| --- | --- | --- |\n'
                 '| 本地能过 CI 挂 | 环境差异 | 对齐 JDK、TZ、LANG |\n'
                 '| 偶发失败（flaky） | 并发、时间、网络 | 重复跑 10 次看概率 |\n'
                 '| 只在 PR 上挂 | 分支落后主干 | 先 rebase 再跑 |\n'
                 '| 依赖下载失败 | 仓库限流或网络 | 加重试或用镜像 |\n'
                 '| 超时 | 步骤确实变慢 | 看各步骤耗时趋势 |\n'
                 '| 权限拒绝 | token 过期 | 检查 secrets 有效期 |'),
                ('TIP', None, '偶发失败必须修，不能重跑糊过去',
                 '「重跑一次就过了」是流水线最常见的慢性病。'
                 '每次重跑都在训练团队忽略红灯，等到真问题出现时也没人当回事。'
                 '正确做法是给 flaky 测试打标记并排期修，修不好就先隔离（从必需检查里摘出来但单独跑），'
                 '绝不能让它留在主流程里制造噪音。'),
            ],
        },
        {
            'slug': 'ci-security',
            'title': '流水线自身的安全',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '流水线手里握着部署凭据、镜像仓库密码、生产环境访问权，它本身就是高价值目标。'
                 '最常见的攻击面是「来自 fork 的 PR」：外部贡献者提交的代码会在你的 runner 上执行，'
                 '如果那个 job 能拿到 secrets，凭据就直接泄露了。'),
                ('CODE', 'yaml', '收紧权限',
                 '# 默认只读，需要写的 job 单独提权\n'
                 'permissions:\n'
                 '  contents: read\n'
                 '\n'
                 'jobs:\n'
                 '  test:\n'
                 '    # PR 来自 fork 时不注入任何 secret\n'
                 '    if: github.event.pull_request.head.repo.full_name == github.repository\n'
                 '    runs-on: ubuntu-latest\n'
                 '    steps:\n'
                 '      - uses: actions/checkout@v4\n'
                 '        with:\n'
                 '          persist-credentials: false\n'
                 '      - run: mvn -B -ntp verify\n'
                 '\n'
                 '  deploy:\n'
                 '    # 只在主干或标签上部署\n'
                 '    if: github.ref == \'refs/heads/main\'\n'
                 '    permissions:\n'
                 '      contents: read\n'
                 '      id-token: write\n'
                 '    steps:\n'
                 '      # 用 OIDC 换短期凭据，不存长期密钥\n'
                 '      - uses: aws-actions/configure-aws-credentials@v4\n'
                 '        with:\n'
                 '          role-to-assume: arn:aws:iam::123:role/deploy\n'
                 '          aws-region: ap-east-1'),
                ('PARAGRAPH', None, None,
                 '三层防护缺一不可：权限默认最小（permissions: contents: read）、'
                 'fork 的 PR 不接触 secrets（if 判断仓库归属）、'
                 '部署凭据用 OIDC 换短期令牌而不是长期 AK。'
                 'persist-credentials: false 也很重要——checkout 默认会把 token 写进 .git/config，'
                 '后续任何脚本都能读到，不该给的时候别给。'),
                ('TABLE', None, '流水线安全要点',
                 '| 风险 | 防护 | 说明 |\n'
                 '| --- | --- | --- |\n'
                 '| fork PR 偷 secrets | 判断仓库归属 | 外部 PR 只跑只读任务 |\n'
                 '| 长期密钥泄露 | OIDC 短期令牌 | 不落地、自动过期 |\n'
                 '| 权限过大 | permissions 最小化 | 默认只读 |\n'
                 '| 第三方 action 被投毒 | 固定到 commit SHA | 不用 @main |\n'
                 '| 日志泄露敏感值 | 用 secrets 并掩码 | 别 echo 出来 |\n'
                 '| 构建产物被替换 | 签名与校验 | provenance + sha256 |'),
                ('TIP', None, '第三方 action 要固定到 SHA',
                 'uses: some/action@v1 的 v1 是可变标签，作者改了这个标签，你的流水线就跑上了新代码——'
                 '这是供应链攻击的常见路径。'
                 '正确做法是固定到完整 commit SHA（uses: some/action@a1b2c3d...），'
                 '再用 Dependabot 之类的工具在需要时提醒升级。麻烦一点，但这是唯一能防的手段。'),
            ],
        },
    ],
})

COURSE = {
    'slug': 'git-ci-basics',
    'name': 'Git 协作与 CI 流水线',
    'source_url': 'https://docs.github.com/en/actions',
    'license': '演示内容·基于公开文档重写的示例·仅供训练',
    'renames': [('协作与流水线', '提交与分支')],
    'chapters': CHAPTERS,
}
