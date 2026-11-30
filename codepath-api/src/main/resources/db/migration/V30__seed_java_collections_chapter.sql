-- 「Java 集合与泛型」章节：8 节课时（数据结构 / 集合框架 / ArrayList / LinkedList / HashSet / HashMap / Iterator / 泛型）

INSERT INTO lesson (chapter_id, course_id, slug, title, sort_order,
                    source_url, license_info, content_version, reviewer, reviewed_at, verified_at, status)
SELECT ch.id, co.id, v.slug, v.title, v.sort_order, v.source_url,
       '演示内容·原创整理·仅供训练', '0.1.0', 'seed-reviewer',
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'PUBLISHED'
FROM (VALUES
  ('java-data-structure', 'Java 数据结构', 1, 'https://docs.oracle.com/javase/tutorial/collections/index.html'),
  ('java-collections-framework', 'Java 集合框架', 2, 'https://docs.oracle.com/javase/tutorial/collections/intro/index.html'),
  ('java-arraylist', 'Java ArrayList', 3, 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/util/ArrayList.html'),
  ('java-linkedlist', 'Java LinkedList', 4, 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/util/LinkedList.html'),
  ('java-hashset', 'Java HashSet', 5, 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/util/HashSet.html'),
  ('java-hashmap', 'Java HashMap', 6, 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/util/HashMap.html'),
  ('java-iterator', 'Java Iterator', 7, 'https://docs.oracle.com/javase/tutorial/collections/interfaces/collection.html'),
  ('java-generics', 'Java 泛型', 8, 'https://docs.oracle.com/javase/tutorial/java/generics/index.html')
) AS v(slug, title, sort_order, source_url)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN chapter ch ON ch.course_id = co.id AND ch.title = 'Java 集合与泛型'
WHERE NOT EXISTS (SELECT 1 FROM lesson l WHERE l.course_id = co.id AND l.slug = v.slug);

INSERT INTO content_block (lesson_id, block_type, sort_order, language, title, body_md, external_url)
SELECT l.id, v.block_type, v.sort_order, v.language, v.title, v.body_md, v.external_url
FROM (VALUES
  ('java-data-structure', 'PARAGRAPH', 1, NULL, NULL,
   '数据结构决定增删改查的代价：数组随机访问 O(1) 但中间插入要搬元素；链表插入 O(1) 但查找要遍历；哈希表平均 O(1) 但不保序；红黑树保证有序且 O(log n)。选型先看读写比例，再看要不要排序。', NULL),
  ('java-data-structure', 'TABLE', 2, NULL, '四种基础结构的复杂度',
   '| 结构 | 访问 | 插入 | 有序 | 典型实现 |
| --- | --- | --- | --- | --- |
| 数组 | O(1) | O(n) | 支持 | ArrayList |
| 链表 | O(n) | O(1) | 支持 | LinkedList |
| 哈希表 | 平均 O(1) | 平均 O(1) | 不支持 | HashMap |
| 红黑树 | O(log n) | O(log n) | 支持 | TreeMap |', NULL),
  ('java-data-structure', 'TIP', 3, NULL, '别为了理论性能提前优化',
   '先按接口选（List / Set / Map），再按规模与读写模式定实现。八成场景 ArrayList 配 HashMap 就够，跳表、并发容器等要等真出现瓶颈再换。', NULL),
  ('java-data-structure', 'LINK', 4, NULL, 'Java Collections 教程',
   '集合体系与各实现的复杂度说明', 'https://docs.oracle.com/javase/tutorial/collections/index.html'),

  ('java-collections-framework', 'PARAGRAPH', 1, NULL, NULL,
   '集合框架分两条线：Collection（List 有序可重复、Set 不重复、Queue 队列）与 Map（键值对）。接口与实现分离，排序、查找等算法放在 Collections 与 Stream 上。', NULL),
  ('java-collections-framework', 'CODE', 2, 'java', '三种容器的基本写法',
   'List<String> list = new ArrayList<>();
Set<String> tags = new HashSet<>();
Map<String, Integer> counter = new HashMap<>();

counter.merge("java", 1, Integer::sum);   // 计数惯用法
List<String> fixed = List.of("a", "b");   // JDK 9+ 不可变列表', NULL),
  ('java-collections-framework', 'TIP', 3, NULL, '不可变与并发修改',
   'List.of / Map.of 返回不可变集合，add 会抛 UnsupportedOperationException，需要可变副本用 new ArrayList<>(List.of(...))。遍历中删除元素用 removeIf 或 iterator.remove，别在 foreach 里直接 remove。', NULL),
  ('java-collections-framework', 'LINK', 4, NULL, 'Collections Framework 概述',
   '接口层次、通用实现与包装实现', 'https://docs.oracle.com/javase/tutorial/collections/intro/index.html'),

  ('java-arraylist', 'PARAGRAPH', 1, NULL, NULL,
   'ArrayList 底层是 Object 数组，首次添加时分配默认容量 10，满了按 1.5 倍扩容并复制数组。随机访问快，中间插入删除要移动后续元素，适合读多写少。', NULL),
  ('java-arraylist', 'CODE', 2, 'java', '容量预估与批量删除',
   'List<Order> orders = new ArrayList<>(1000);   // 预知规模就指定容量
orders.add(new Order(1));
orders.removeIf(o -> o.status().equals("CANCELLED"));
Order first = orders.get(0);', NULL),
  ('java-arraylist', 'TIP', 3, NULL, '两个性能陷阱',
   'contains 是 O(n)，频繁判断存在性改用 HashSet；预计上万条时构造就给定容量，避免反复扩容复制。元素类型固定且长度不变时直接用数组更省内存。', NULL),
  ('java-arraylist', 'LINK', 4, NULL, 'ArrayList 类文档',
   'ensureCapacity、subList 与迭代器行为', 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/util/ArrayList.html'),

  ('java-linkedlist', 'PARAGRAPH', 1, NULL, NULL,
   'LinkedList 是双向链表，同时实现 List 与 Deque：头尾增删 O(1)，按下标访问要从近端遍历，get(i) 是 O(n)。做栈或队列比 ArrayList 合适，但通常还有更优选择。', NULL),
  ('java-linkedlist', 'CODE', 2, 'java', '栈与队列',
   'Deque<String> stack = new ArrayDeque<>();   // 栈/队列首选 ArrayDeque
stack.push("a");
stack.push("b");
System.out.println(stack.pop());            // b

LinkedList<String> list = new LinkedList<>();
list.addFirst("x");
list.addLast("y");', NULL),
  ('java-linkedlist', 'TIP', 3, NULL, 'ArrayDeque 通常更快',
   '栈和队列优先用 ArrayDeque：它内存更紧凑、没有链表节点的指针开销。LinkedList 只在「已持有节点位置、需要频繁插入」时才有优势，日常业务几乎用不到。', NULL),
  ('java-linkedlist', 'LINK', 4, NULL, 'LinkedList 类文档',
   'Deque 接口与首尾操作方法', 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/util/LinkedList.html'),

  ('java-hashset', 'PARAGRAPH', 1, NULL, NULL,
   'HashSet 内部用 HashMap 存键，元素唯一性由 hashCode 与 equals 共同决定。它不保证顺序，扩容后遍历顺序可能变化；需要保序用 LinkedHashSet，需要排序用 TreeSet。', NULL),
  ('java-hashset', 'CODE', 2, 'java', '去重的常见用法',
   'Set<String> emails = new HashSet<>();
emails.add("a@x.com");
emails.add("a@x.com");           // 重复，被忽略
System.out.println(emails.size());   // 1

Set<String> ordered = new LinkedHashSet<>();   // 按插入顺序遍历', NULL),
  ('java-hashset', 'TIP', 3, NULL, '可变字段不能参与哈希',
   '自定义对象放进 HashSet 必须正确重写 equals 与 hashCode，且参与哈希的字段不要可变——改了字段就再也找不回这个元素，还会造成内存泄漏式的「幽灵元素」。', NULL),
  ('java-hashset', 'LINK', 4, NULL, 'HashSet 类文档',
   '基于 HashMap 的去重实现与构造参数', 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/util/HashSet.html'),

  ('java-hashmap', 'PARAGRAPH', 1, NULL, NULL,
   'HashMap 用数组加链表加红黑树实现：链表长度超过 8 且容量不小于 64 时转红黑树；默认负载因子 0.75，元素数超过阈值就扩容两倍。key 为 null 时固定放在 0 号桶。', NULL),
  ('java-hashmap', 'CODE', 2, 'java', '合并与遍历',
   'Map<String, Integer> stock = new HashMap<>(16);
stock.put("apple", 10);
stock.merge("apple", -3, Integer::sum);        // 10 -> 7
stock.computeIfAbsent("pear", k -> 0);

for (Map.Entry<String, Integer> e : stock.entrySet()) {
    System.out.println(e.getKey() + "=" + e.getValue());
}', NULL),
  ('java-hashmap', 'TIP', 3, NULL, '并发场景必须换容器',
   '多线程读写用 ConcurrentHashMap，HashMap 并发扩容可能死循环或丢数据。key 用不可变对象（String、枚举、record），遍历删除用 entrySet().removeIf 或 iterator。', NULL),
  ('java-hashmap', 'LINK', 4, NULL, 'HashMap 类文档',
   '哈希策略、扩容机制与视图方法', 'https://docs.oracle.com/en/java/javase/17/docs/api/java.base/java/util/HashMap.html'),

  ('java-iterator', 'PARAGRAPH', 1, NULL, NULL,
   'Iterator 是集合的统一遍历协议：hasNext / next / remove。foreach 语法糖底层就是它，所以在遍历中直接调集合的 remove 会触发 ConcurrentModificationException。', NULL),
  ('java-iterator', 'CODE', 2, 'java', '边遍历边删除',
   'Iterator<String> it = list.iterator();
while (it.hasNext()) {
    if (it.next().startsWith("tmp")) {
        it.remove();       // 唯一安全的边遍历边删除写法
    }
}
list.removeIf(s -> s.startsWith("tmp"));   // 等价且更简洁', NULL),
  ('java-iterator', 'TIP', 3, NULL, 'fail-fast 不是并发安全',
   'fail-fast 只是尽力检测结构性修改，不保证一定抛异常，不能当作线程安全手段。并发场景用 CopyOnWriteArrayList 或 ConcurrentHashMap 的弱一致迭代器。', NULL),
  ('java-iterator', 'LINK', 4, NULL, 'Collection 接口与迭代',
   'Iterator、forEach 与 Stream 的关系', 'https://docs.oracle.com/javase/tutorial/collections/interfaces/collection.html'),

  ('java-generics', 'PARAGRAPH', 1, NULL, NULL,
   '泛型把类型检查提前到编译期，运行时被擦除。T 表示任意类型；? extends T 只能读（生产者），? super T 只能写（消费者），这就是 PECS 原则。', NULL),
  ('java-generics', 'CODE', 2, 'java', '泛型方法与通配符',
   'public <T extends Comparable<T>> T max(List<T> items) {
    T best = items.get(0);
    for (T item : items) if (item.compareTo(best) > 0) best = item;
    return best;
}

void copy(List<? extends Number> src, List<? super Number> dst) {
    dst.addAll(src);
}', NULL),
  ('java-generics', 'TIP', 3, NULL, '擦除带来的限制',
   '类型参数不能用基本类型，要用包装类；不能 new T[]，也不能 instanceof List<String>。静态方法上的类型参数要单独声明 <T>，它和类上的 T 没有关系。', NULL),
  ('java-generics', 'LINK', 4, NULL, 'Generics 教程',
   '泛型类型、通配符与类型擦除', 'https://docs.oracle.com/javase/tutorial/java/generics/index.html')
) AS v(lesson_slug, block_type, sort_order, language, title, body_md, external_url)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN lesson l ON l.course_id = co.id AND l.slug = v.lesson_slug
WHERE NOT EXISTS (
  SELECT 1 FROM content_block b WHERE b.lesson_id = l.id AND b.sort_order = v.sort_order
);

INSERT INTO knowledge_point (code, name, category_code, description)
SELECT 'java.generics', '泛型与类型擦除', 'backend', '泛型方法、通配符与 PECS 原则'
WHERE NOT EXISTS (SELECT 1 FROM knowledge_point WHERE code = 'java.generics');

INSERT INTO lesson_knowledge (lesson_id, knowledge_point_id)
SELECT l.id, k.id
FROM (VALUES
  ('java-data-structure', 'java.collection'),
  ('java-collections-framework', 'java.collection'),
  ('java-arraylist', 'java.collection'),
  ('java-linkedlist', 'java.collection'),
  ('java-hashset', 'java.collection'),
  ('java-hashmap', 'java.collection'),
  ('java-iterator', 'java.collection'),
  ('java-generics', 'java.generics')
) AS v(slug, code)
JOIN course co ON co.slug = 'java-backend-basics'
JOIN lesson l ON l.course_id = co.id AND l.slug = v.slug
JOIN knowledge_point k ON k.code = v.code
WHERE NOT EXISTS (
  SELECT 1 FROM lesson_knowledge lk WHERE lk.lesson_id = l.id AND lk.knowledge_point_id = k.id
);
