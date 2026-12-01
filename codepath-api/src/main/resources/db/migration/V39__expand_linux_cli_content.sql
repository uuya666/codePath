-- 「Linux 与命令行实战」内容扩充：沿用 V34 / V36 / V37 / V38 的教程式结构
-- 概念 → 最小可运行示例 → 逐层解释 → 速查表 → 进阶示例 → 常见错误 → 动手练习。
-- 说明：本脚本整体可重复执行（先按 slug 清空旧块，再重新写入），不影响其他课程。
-- 注意：命令示例刻意不写反斜杠续行与转义，所有命令都能单行直接执行。

DELETE FROM content_block
WHERE lesson_id IN (
    SELECT id FROM lesson WHERE slug IN
        ('linux-fs-commands', 'linux-permissions', 'linux-process',
         'linux-network', 'linux-pipe-script', 'linux-troubleshoot')
);

-- ============================================================
-- 第 1 课：目录结构与文件命令
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'Linux 的目录结构有固定约定（FHS 标准）：/etc 放配置、/var 放会增长的数据（日志、缓存、数据库）、/usr 放程序与库、/home 放用户文件、/tmp 放临时文件、/proc 和 /sys 是内核暴露的虚拟文件系统。/ 之下的路径是一棵唯一的树，没有 Windows 的盘符，插上 U 盘也是挂到某个目录下。'
FROM lesson WHERE slug = 'linux-fs-commands';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', '把最常用的十个命令过一遍',
'# 我在哪、有什么
pwd                              # 当前目录
ls -lah                          # 详细列表：权限、属主、大小（人类可读）、隐藏文件
cd /var/log && cd -              # 进入目录，再回到上一个目录

# 看内容
cat /etc/os-release              # 整个文件打出来
head -20 /var/log/syslog         # 前 20 行
tail -f /var/log/syslog          # 持续跟踪新增行，Ctrl+C 退出
less /etc/nginx/nginx.conf       # 分页查看，q 退出，/ 搜索

# 找东西
find /var/log -name "*.log" -size +100M
grep -rn "timeout" /etc/nginx    # 递归搜内容并显示行号

# 空间
du -sh /var/log/*                # 每个子项占多少
df -h                            # 各分区使用率

# 增删改
mkdir -p /data/app/logs          # 递归建目录
cp -a src/ backup/               # 保留权限与时间戳复制
mv old.txt new.txt               # 重命名或移动
rm -i file.txt                   # 删前确认（生产环境务必带 -i 或先 ls）'
FROM lesson WHERE slug = 'linux-fs-commands';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'几个必须分清的细节：ls -l 第一列的第一个字符是类型（d 目录、- 普通文件、l 符号链接），后面九位才是权限。find 的每个条件都是一个「谓词」，可以串联，默认对当前目录递归。du 统计的是真实占用，df 统计的是文件系统层面，两者对不上通常是有被删除但仍被进程占用的文件。rm 没有回收站，删掉就是删掉，所以破坏性操作前先 ls 或 find 预览一遍。'
FROM lesson WHERE slug = 'linux-fs-commands';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '文件命令速查',
'| 目的 | 命令 | 常用参数 |
| --- | --- | --- |
| 看目录 | ls | -l 详情、-a 隐藏、-h 人类可读、-t 按时间 |
| 看文件 | cat / less / head / tail | tail -f 跟踪、-n 行数 |
| 找文件 | find | -name、-type、-size、-mtime、-delete |
| 找内容 | grep | -r 递归、-n 行号、-i 忽略大小写、-c 计数 |
| 磁盘占用 | du / df | du -sh 目录汇总、df -h 分区 |
| 复制移动 | cp / mv | cp -a 保留属性、-r 递归 |
| 删除 | rm | -i 确认、-r 递归、绝不用 -rf 配变量 |
| 链接 | ln | -s 软链接（可跨分区）、默认硬链接 |
| 打包 | tar | -czf 压缩、-xzf 解压、-tzf 查看 |'
FROM lesson WHERE slug = 'linux-fs-commands';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'bash', '一次安全的批量清理',
'# 目标：清掉 30 天前的日志，但先看清楚要删什么
find /var/log/app -name "*.log" -mtime +30 -print

# 确认无误后再删（-delete 只能删空目录和文件，不能删非空目录）
find /var/log/app -name "*.log" -mtime +30 -delete

# 找出大于 100MB 的文件，按大小排序
find /var/log -type f -size +100M -exec du -h {} + | sort -rh | head -10

# 压缩归档而不是直接删：留一周的余量
tar -czf /backup/logs-$(date +%F).tar.gz /var/log/app
find /var/log/app -name "*.log" -mtime +30 -delete

# 统计某类文件总大小
find /data -name "*.tar.gz" -type f -printf "%s" | awk ''{s+=$1} END {print s/1024/1024, "MB"}'''
FROM lesson WHERE slug = 'linux-fs-commands';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '文件操作的四个致命习惯',
'① rm -rf $DIR 而 DIR 为空：命令变成 rm -rf，当前目录被清空；变量一律加引号并先判断非空。② 用 find -delete 前不 -print：条件写错就误删，养成先打印再删的两步习惯。③ 用 mv 或 cp 覆盖同名文件：默认静默覆盖，加 -i 或 -n 明确意图。④ 对符号链接用 rm -r：删的是链接指向的内容还是链接本身容易搞混，删链接用 rm 不加 -r。'
FROM lesson WHERE slug = 'linux-fs-commands';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 在 /tmp 下造 5 个不同大小的文件，用 find 找出大于 1MB 的并按大小排序。② 写一条命令，统计 /var/log 下所有 .log 文件的总行数。③ 用 tar 把一个目录打包，再解压到另一个位置，对比两者的文件权限是否一致。'
FROM lesson WHERE slug = 'linux-fs-commands';

-- ============================================================
-- 第 2 课：权限、属主与 chmod
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'Linux 的每个文件都有属主（user）、属组（group）和其他人（other）三类身份，每类各有读（r=4）、写（w=2）、执行（x=1）三种权限。对普通文件，x 表示可执行；对目录，x 表示「能进入」，r 表示「能列出内容」，w 表示「能在里面增删文件」—— 目录的权限语义经常被误解。'
FROM lesson WHERE slug = 'linux-permissions';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', '读懂 ls -l 并改权限',
'ls -l /etc/nginx/nginx.conf
# -rw-r--r-- 1 root root 1482 Nov 30 10:00 nginx.conf
#  │└┬┘└┬┘└┬┘   │    │
#  │ │  │  └── other: r--
#  │ │  └───── group: r--
#  │ └──────── user:  rw-
#  └────────── 类型：- 文件，d 目录，l 链接

# 数字写法：r=4 w=2 x=1，三位相加
chmod 644 app.conf        # 属主读写，其他人只读（配置文件常用）
chmod 755 deploy.sh       # 属主可读写执行，其他人可读执行（脚本常用）
chmod 600 id_rsa          # 只有属主能读写（私钥必须这样）
chmod 700 ~/.ssh          # 目录只有属主能进

# 符号写法：u/g/o/a 加 - 或 =
chmod u+x deploy.sh       # 给属主加执行
chmod go-w app.conf       # 去掉组和其他人的写
chmod a+r public.txt      # 所有人可读

# 改属主与属组
chown app:app /data/app
chown -R app:app /data/app    # 递归，慎用'
FROM lesson WHERE slug = 'linux-permissions';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'umask 决定新建文件的默认权限：文件默认 666、目录默认 777，再减去 umask。常见 umask 是 022，于是新文件是 644、新目录是 755；如果设成 027，新文件变 640、目录变 750，同组之外的人完全看不到。另外三个特殊位值得知道：粘滞位（1777，/tmp 就是）让用户只能删自己的文件；setgid（2775，用在共享目录）让新建文件继承目录的属组；setuid 让程序以属主身份运行，风险最高，能不用就不用。'
FROM lesson WHERE slug = 'linux-permissions';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '常用权限组合',
'| 权限 | 数字 | 典型用途 |
| --- | --- | --- |
| rw-r--r-- | 644 | 普通文件、配置文件、网页 |
| rwxr-xr-x | 755 | 目录、可执行脚本 |
| rw------- | 600 | 私钥、含密码的配置 |
| rwx------ | 700 | 用户主目录、.ssh |
| rwxrwxr-x | 775 | 团队共享目录 |
| rwxrwxrwx | 777 | 几乎永远不该出现 |
| rwxrwxrwt | 1777 | /tmp 这类公共可写目录 |
| rwxrwsr-x | 2775 | 共享目录，新建文件继承属组 |

检查顺序：先看是不是属主，再看是不是属组成员，最后按 others 判定。root 不受权限限制（除执行位）。'
FROM lesson WHERE slug = 'linux-permissions';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'bash', '三个真实场景',
'# 场景 1：Web 上传目录，程序要能写，但不能执行脚本
chown -R www-data:www-data /var/www/uploads
find /var/www/uploads -type d -exec chmod 755 {} +
find /var/www/uploads -type f -exec chmod 644 {} +

# 场景 2：团队共享目录，同组可读写，新文件自动继承属组
mkdir -p /srv/shared
chown :devteam /srv/shared
chmod 2775 /srv/shared
# 目录用 setgid 后，组内成员新建的文件属组自动是 devteam

# 场景 3：SSH 私钥权限不对，ssh 直接拒绝使用
chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_rsa
chmod 644 ~/.ssh/id_rsa.pub
chmod 600 ~/.ssh/authorized_keys'
FROM lesson WHERE slug = 'linux-permissions';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '权限的四个错误做法',
'① 出问题就 chmod 777：等于把写权限开放给所有人，Web 目录被传马就是这么来的。② chown -R 用错目录：递归改属主会把系统文件也改掉，先 ls 确认路径，再决定是否加 -R。③ 忘了 umask：脚本里 touch 出来的文件权限和交互式登录时不一样，cron 任务的 umask 尤其要注意。④ 用 sudo 跑整个脚本：脚本里任意一行被改就能拿到 root，正确做法是只对必要命令提权，或配置精确的 sudoers 规则。'
FROM lesson WHERE slug = 'linux-permissions';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 建一个文件，分别用 644、600、755 设置权限，用另一个用户尝试读写执行，记录每一步的结果。② 建一个共享目录设成 2775，让两个同组用户各建一个文件，检查属组是否自动继承。③ 把 /tmp 的粘滞位去掉，用两个用户互相删对方的文件，再改回来，理解 1777 里那个 t 的作用。'
FROM lesson WHERE slug = 'linux-permissions';

-- ============================================================
-- 第 3 课：进程与资源：ps、top、kill
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'进程是运行中的程序实例，用 PID 标识，有父子关系。服务起不来、机器变慢、内存被打满，最后都会落到「哪个进程在干什么」这个问题上。ps 是拍快照，top 是实时监控，kill 是发信号 —— 注意 kill 的本意是「给进程发一个信号」，-9 只是其中最强硬的一种。'
FROM lesson WHERE slug = 'linux-process';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', '看进程的四种视角',
'# 1. 一次性快照，按 CPU 排序取前 10
ps aux --sort=-%cpu | head -11

# 2. 进程树，看清父子关系
ps -ef --forest | head -30

# 3. 实时监控：按 P 排 CPU、M 排内存、q 退出
top -b -n 1 | head -20        # 批处理模式，适合脚本采样

# 4. 按名字找 PID
pgrep -af java                # -a 显示完整命令行
pidof nginx

# 某个端口被谁占着（详见网络那一课）
ss -lntp | grep 8080

# 看某个进程打开了哪些文件
lsof -p 12345 | head -20'
FROM lesson WHERE slug = 'linux-process';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'读 top 要抓三个数：load average 是「过去 1、5、15 分钟处于可运行和不可中断状态的进程数」，超过 CPU 核数就说明在排队，但 I/O 阻塞也会推高它，所以 load 高不等于 CPU 忙。%CPU 是单核百分比，多线程进程可以超过 100。内存看 RSS（真实占用的物理内存）而不是 VSZ（虚拟地址空间，通常大得离谱）。进程状态码里，R 是运行、S 是可中断睡眠、D 是不可中断的 I/O 等待（kill 不掉）、Z 是僵尸。'
FROM lesson WHERE slug = 'linux-process';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '信号与状态速查',
'| 信号 | 编号 | 含义 | 用途 |
| --- | --- | --- | --- |
| SIGHUP | 1 | 挂起 | 传统上让守护进程重载配置 |
| SIGINT | 2 | 中断 | Ctrl+C |
| SIGKILL | 9 | 强制杀死 | 不能捕获，进程无机会清理 |
| SIGTERM | 15 | 请求终止 | 默认信号，应优先用 |
| SIGSTOP | 19 | 暂停 | 不能捕获，用 SIGCONT 恢复 |

| 状态 | 含义 | 说明 |
| --- | --- | --- |
| R | 运行中 | 正在用 CPU |
| S | 可中断睡眠 | 等事件，最常见 |
| D | 不可中断 | 等 I/O，kill 无效 |
| Z | 僵尸 | 已退出但父进程没回收 |
| T | 已停止 | 被 SIGSTOP 或调试器暂停 |'
FROM lesson WHERE slug = 'linux-process';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'bash', '定位占用最高的进程并安全终止',
'# 1. 找到吃 CPU 最多的进程
ps aux --sort=-%cpu | head -5

# 2. 看它到底是什么、启动参数是什么
ps -p 12345 -o pid,ppid,user,etime,cmd

# 3. 先发 TERM，给进程清理资源的机会（关连接、刷盘、写日志）
kill -TERM 12345

# 4. 等 5 秒确认是否退出
sleep 5 && ps -p 12345

# 5. 还在才用 KILL 强制结束
kill -9 12345

# 批量处理：按名字杀，先确认再执行
pgrep -af "node server.js"
pkill -TERM -f "node server.js"

# 僵尸进程：kill 不掉，要找父进程
ps -eo pid,ppid,stat,cmd | awk "$3 ~ /Z/ {print}"'
FROM lesson WHERE slug = 'linux-process';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '进程管理的四个误区',
'① 上来就 kill -9：进程没机会写完日志、没机会回滚事务、没机会释放锁，等于拔电源，先 TERM 再 KILL。② 想 kill 僵尸进程：僵尸已经死了，信号发不进去，只能让父进程 wait 回收，或者重启父进程。③ 用 load 判断 CPU 忙不忙：load 高也可能是大量进程卡在 D 状态等磁盘，此时 top 里 CPU 空闲但系统极慢。④ 用 pkill -f 匹配过宽的字符串：可能连带杀掉自己的 shell 或其他服务，先 pgrep -af 看清楚再动手。'
FROM lesson WHERE slug = 'linux-process';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 用 ps aux --sort=-%cpu 找出当前最耗 CPU 的进程，说出它的 PID、父进程和启动时长。② 启动一个 sleep 300，分别用 SIGTERM 和 SIGKILL 结束，观察有什么区别。③ 制造一个僵尸进程（父进程不 wait），用 ps 确认状态是 Z，再说明为什么 kill 不掉它。'
FROM lesson WHERE slug = 'linux-process';

-- ============================================================
-- 第 4 课：端口与连通性：ss、curl
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'「服务连不上」的排查有个固定顺序：进程在不在 → 有没有监听端口 → 监听在哪个地址 → 防火墙放没放行 → DNS 解析对不对 → 链路上有没有代理。按这个顺序走，通常三分钟就能定位，而不是盲目重启服务。'
FROM lesson WHERE slug = 'linux-network';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', '从进程看到端口',
'# 1. 谁在监听哪些端口（-l 监听、-n 数字、-t TCP、-p 显示进程）
ss -lntp

# 2. 只看 8080
ss -lntp | grep 8080

# 3. 所有已建立的连接
ss -tnp state established

# 4. 统计各状态连接数，看有没有堆积
ss -s

# 5. 测试端口通不通（没有 telnet 就用 nc）
nc -zv 127.0.0.1 8080
nc -zv db.internal 3306

# 6. 名字解析
dig api.example.com +short
getent hosts api.example.com'
FROM lesson WHERE slug = 'linux-network';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'关键区分 0.0.0.0:8080 和 127.0.0.1:8080：前者监听所有网卡，外部能连；后者只接受本机连接，从别的机器访问一定超时 —— 这是「本地 curl 通、远程连不上」最常见的原因。TIME_WAIT 是主动关闭方保留的状态，属于正常现象，但数量特别大说明短连接太多，应该考虑连接复用。'
FROM lesson WHERE slug = 'linux-network';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '网络工具速查',
'| 目的 | 命令 | 说明 |
| --- | --- | --- |
| 看监听端口 | ss -lntp | 替代 netstat，更快 |
| 看连接状态 | ss -tn state established | 排查连接堆积 |
| 测端口 | nc -zv host port | 只测 TCP 握手，不发业务数据 |
| 测 HTTP | curl -i url | -i 显示响应头与状态码 |
| 测耗时 | curl -w | 分阶段打印 DNS、连接、首字节时间 |
| 查 DNS | dig / getent hosts | getent 走系统解析器，更贴近应用行为 |
| 抓包 | tcpdump -i any port 8080 | 需要 root，定位协议层问题 |
| 路由 | ip route / traceroute | 看流量走哪条路 |'
FROM lesson WHERE slug = 'linux-network';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'bash', '一条能定位问题的 curl',
'# 打印 DNS、TCP 连接、TLS 握手、首字节各阶段耗时
curl -o /dev/null -s -w "dns:%{time_namelookup} connect:%{time_connect} tls:%{time_appconnect} first:%{time_starttransfer} total:%{time_total} code:%{http_code}" https://api.example.com/health

# 只看响应头，不下载正文
curl -I https://api.example.com/health

# 带上业务请求头，模拟真实调用
curl -i -X POST https://api.example.com/orders -H "Content-Type: application/json" -H "Authorization: Bearer token" -d ''{"userId":1}''

# 绕过 DNS 直连某个 IP，验证是不是解析问题
curl -k --resolve api.example.com:443:10.0.0.12 https://api.example.com/health

# 看完整握手过程
curl -v https://api.example.com/health 2>&1 | head -30'
FROM lesson WHERE slug = 'linux-network';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '网络排查的四个盲点',
'① 只看 curl 有没有输出，不看状态码：服务返回 500 也算「通了」，必须 -i 或 -w 看 http_code。② 服务只监听 127.0.0.1：本机测都正常，远程一律超时，配置里绑 0.0.0.0 或具体网卡地址才行。③ 忽略防火墙与安全组：端口在监听但包被拦在外面，ss 看着正常，实际连不上。④ 用 telnet 测 HTTPS 端口：能连上只说明 TCP 通，TLS 或证书有问题照样失败，要往下用 curl -v 看握手。'
FROM lesson WHERE slug = 'linux-network';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 起一个本地服务，分别绑 127.0.0.1 和 0.0.0.0，用 ss 观察差异，再从另一台机器访问验证。② 用 curl -w 给一个接口做一次分阶段计时，说出时间主要花在 DNS、连接还是服务处理上。③ 故意把域名解析指向一个不存在的 IP，用 --resolve 绕过，验证请求是否恢复正常。'
FROM lesson WHERE slug = 'linux-network';

-- ============================================================
-- 第 5 课：管道、重定向与 shell 脚本
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'每个进程都有三个标准流：标准输入 0、标准输出 1、标准错误 2。管道把前一个进程的输出接到后一个的输入，重定向把流指向文件。shell 脚本就是把这些命令按顺序写进文件，加上变量、条件、循环和错误处理，变成可重复执行的东西 —— 运维里 80% 的自动化都是这个形态。'
FROM lesson WHERE slug = 'linux-pipe-script';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', '一条命令统计访问量最高的接口',
'# 从 nginx 日志里取出 path，排序去重取前 10
awk "{print $7}" /var/log/nginx/access.log | sort | uniq -c | sort -rn | head -10

# 只看 5xx 的请求
awk "$9 >= 500 {print $7}" /var/log/nginx/access.log | sort | uniq -c | sort -rn | head

# 按小时统计请求量
awk "{print substr($4, 2, 14)}" /var/log/nginx/access.log | sort | uniq -c

# 实时看错误日志里包含 timeout 的行，同时写入文件
tail -f /var/log/nginx/error.log | grep --line-buffered "timeout" | tee -a /tmp/timeout.log'
FROM lesson WHERE slug = 'linux-pipe-script';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 3, 'bash', '一个能上生产的脚本骨架',
'#!/usr/bin/env bash
set -euo pipefail        # 出错即停、未定义变量报错、管道任一环失败即失败

APP_DIR="/data/app"
LOG="/var/log/deploy.log"

log() {
  echo "[$(date "+%F %T")] $*" | tee -a "$LOG"
}

main() {
  if [ ! -d "$APP_DIR" ]; then
    log "目录不存在：$APP_DIR"
    return 1
  fi

  cd "$APP_DIR"
  log "开始部署，当前版本 $(cat VERSION 2>/dev/null || echo unknown)"

  tar -xzf release.tar.gz || { log "解压失败"; return 1; }
  ./restart.sh
  log "部署完成"
}

main "$@"
echo "退出码：$?"'
FROM lesson WHERE slug = 'linux-pipe-script';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 4, NULL, NULL,
'set -euo pipefail 是脚本能不能放心用的分水岭：-e 让任意命令失败就退出，-u 让引用未定义变量直接报错（防止 rm -rf $DIR 变成 rm -rf），-o pipefail 让 a | b 中 a 失败也能被捕获（默认只看最后一个命令的退出码）。另外注意 > 会清空文件、>> 才是追加，2>&1 表示把错误流合并到输出流，顺序不能反：先 2>&1 再 > 文件才是对的。'
FROM lesson WHERE slug = 'linux-pipe-script';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 5, NULL, '重定向与常用写法',
'| 写法 | 含义 |
| --- | --- |
| cmd > file | 标准输出覆盖写入文件 |
| cmd >> file | 标准输出追加 |
| cmd 2> err.log | 只把错误写进文件 |
| cmd > out.log 2>&1 | 输出和错误都写进同一个文件 |
| cmd < input.txt | 从文件读标准输入 |
| cmd1 | cmd2 | 管道，前者的输出给后者 |
| cmd1 && cmd2 | 前者成功才执行后者 |
| cmd1 || cmd2 | 前者失败才执行后者 |
| $(cmd) | 命令替换，用输出当参数 |
| ${VAR:-default} | 变量为空时用默认值 |

特殊变量：$? 上一条命令退出码、$# 参数个数、$@ 全部参数、$$ 当前 PID。'
FROM lesson WHERE slug = 'linux-pipe-script';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 6, 'bash', '定时任务与备份脚本',
'# 备份脚本：/usr/local/bin/backup-db.sh
#!/usr/bin/env bash
set -euo pipefail

DAY=$(date +%F)
DEST="/backup/mysql"
KEEP=7

mkdir -p "$DEST"
mysqldump --single-transaction shop | gzip > "$DEST/shop-$DAY.sql.gz"

# 只保留最近 7 天
find "$DEST" -name "shop-*.sql.gz" -mtime +$KEEP -delete

echo "$DAY backup done: $(du -h "$DEST/shop-$DAY.sql.gz" | cut -f1)"

# 加到 crontab：每天 03:10 执行，日志追加
# 10 3 * * * /usr/local/bin/backup-db.sh >> /var/log/backup.log 2>&1
# 编辑：crontab -e    查看：crontab -l
# 五个字段依次是：分 时 日 月 周'
FROM lesson WHERE slug = 'linux-pipe-script';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 7, NULL, '脚本的四个常见错误',
'① 变量不加引号："$DIR/file" 在路径含空格时会裂成两个参数，一律写成 "$DIR/file"。② 用 sh 跑 bash 脚本：sh 在多数发行版是 dash，set -o pipefail 直接报错，首行写 #!/usr/bin/env bash 并用 ./script.sh 执行。③ set -e 下管道失败不退出：默认只看最后一个命令，必须同时开 pipefail。④ 脚本里相对路径：cron 的工作目录不是你登录的目录，所有路径用绝对路径，或开头统一 cd 到脚本所在目录。'
FROM lesson WHERE slug = 'linux-pipe-script';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 8, NULL, NULL,
'动手练习：① 写一条管道，统计一个日志文件里出现次数最多的 5 个 IP。② 写一个脚本，接收一个目录参数，统计其中 .log 文件数量与总大小，参数缺失时打印用法并返回非零退出码。③ 给脚本加上日志函数，把执行过程追加到 /var/log 下，再用 crontab 每小时跑一次，第二天检查日志确认执行成功。'
FROM lesson WHERE slug = 'linux-pipe-script';

-- ============================================================
-- 第 6 课：日志、磁盘与内存排查
-- ============================================================

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 1, NULL, NULL,
'线上最常见的三类故障：磁盘满（服务写不了日志、数据库起不来）、内存不足（进程被 OOM killer 杀掉，表现为「莫名其妙重启」）、服务起不来（端口占用、配置错、依赖没启动）。这一课把症状和命令对应起来，练成一个可以照着走的排查流程。'
FROM lesson WHERE slug = 'linux-troubleshoot';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 2, 'bash', '三件套：磁盘、内存、日志',
'# 1. 磁盘：先看分区，再往下钻
df -h
df -i                                   # inode 也会满，小文件特别多时常见
du -sh /* 2>/dev/null | sort -rh | head  # 哪个一级目录最大
du -sh /var/* | sort -rh | head

# 2. 内存
free -h
ps aux --sort=-%mem | head -10
# 看有没有被 OOM 杀掉
dmesg -T | grep -i "killed process"

# 3. 日志
journalctl -u myapp --since "1 hour ago" --no-pager
journalctl -u myapp -p err -n 100 --no-pager
tail -n 200 /var/log/nginx/error.log
tail -F /var/log/app/app.log            # 持续跟踪，日志轮转后仍跟随'
FROM lesson WHERE slug = 'linux-troubleshoot';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 3, NULL, NULL,
'两个最容易浪费时间的地方。第一，df 显示满但 du 加起来对不上：通常是有文件被删除了、但仍有进程持有句柄，空间没释放；用 lsof +L1 找出来，重启那个进程才会真正释放。第二，inode 满：df -h 看着还有空间，但新建文件报 No space left on device，df -i 会显示 IUse% 100%，常见于大量小文件（session、缓存、邮件队列）。另外 free 里的 available 才是「还能给新进程用多少」，buff/cache 是缓存，不是被吃掉了。'
FROM lesson WHERE slug = 'linux-troubleshoot';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TABLE', 4, NULL, '症状对应命令',
'| 症状 | 先看什么 | 命令 |
| --- | --- | --- |
| 服务 502 | 后端端口有没有监听 | ss -lntp、curl -i 127.0.0.1:8080 |
| 写文件失败 | 磁盘与 inode | df -h、df -i |
| 空间不释放 | 被进程占用的已删文件 | lsof +L1 |
| 进程莫名重启 | OOM 记录 | dmesg -T、journalctl -k |
| 服务起不来 | 单元状态与日志 | systemctl status、journalctl -u |
| 系统极慢 | load 与 D 状态进程 | top、ps -eo stat,cmd |
| 连接数暴涨 | 连接状态分布 | ss -s、ss -tn state |
| 日志太大 | 目录占用 | du -sh /var/log/*、journalctl --disk-usage |'
FROM lesson WHERE slug = 'linux-troubleshoot';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'CODE', 5, 'bash', '一次完整的 502 排查',
'# 现象：网关返回 502，用户访问不了

# 1. 后端进程在不在
systemctl status myapp --no-pager

# 2. 端口有没有监听，监听在哪个地址
ss -lntp | grep 8080

# 3. 本机直连，绕开网关看真实响应
curl -i http://127.0.0.1:8080/health

# 4. 看应用日志最近的错误
journalctl -u myapp -p err --since "10 min ago" --no-pager | tail -50

# 5. 看资源：是不是磁盘满导致写日志失败
df -h / /var
df -i /

# 6. 是不是被 OOM 杀过
dmesg -T | grep -i -E "oom|killed process" | tail

# 7. 确认网络层：网关到后端通不通
nc -zv 10.0.0.12 8080

# 8. 逐个排除后重启，但先记下结论
systemctl restart myapp
journalctl -u myapp -f'
FROM lesson WHERE slug = 'linux-troubleshoot';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'TIP', 6, NULL, '排障的四个坏习惯',
'① 只看 df 不看 df -i：空间够但 inode 满，照样写不进文件。② rm 之后以为空间回来了：被进程持有的文件不会释放，得 lsof +L1 找到并重启进程。③ 不看时间范围就翻日志：journalctl 不加 --since 会刷出几万行，先按时间和服务过滤。④ 重启当作修复：不定位根因，下次还会复发，重启前至少把日志和 top 的结果存一份。'
FROM lesson WHERE slug = 'linux-troubleshoot';

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md)
SELECT id, 'PARAGRAPH', 7, NULL, NULL,
'动手练习：① 在 /tmp 下造 10 万个小文件，用 df -i 观察 inode 使用率，再全部删掉看它回落。② 用 dd 造一个 1GB 的文件并删掉，同时用 tail -f 打开它，观察 df 与 du 的差异，再用 lsof +L1 找出占用者。③ 给一个 systemd 服务写排查清单：从状态、端口、日志、资源四个维度各列一条命令。'
FROM lesson WHERE slug = 'linux-troubleshoot';

-- 内容版本号同步
UPDATE lesson
SET content_version = '0.2.0'
WHERE slug IN ('linux-fs-commands', 'linux-permissions', 'linux-process',
               'linux-network', 'linux-pipe-script', 'linux-troubleshoot');
