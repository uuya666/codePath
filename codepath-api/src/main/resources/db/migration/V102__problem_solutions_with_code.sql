-- 演示题的「参考答案」补齐完整可运行代码（V87 当时刻意只给思路，用户反馈看不到代码）
-- 每种语言给一份完整源码，判题时类名必须是 Main（Java 文件 Main.java）

UPDATE problem SET solution_md = '读入一行里的两个整数，直接输出和。用 64 位整型可以避开大数相加的溢出。

**Python**
```python
a, b = map(int, input().split())
print(a + b)
```

**Java**（类名必须是 Main）
```java
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner in = new Scanner(System.in);
        long a = in.nextLong();
        long b = in.nextLong();
        System.out.println(a + b);
    }
}
```

**JavaScript**
```javascript
const nums = require("fs").readFileSync(0, "utf8").match(/-?[0-9]+/g).map(Number)
console.log(nums[0] + nums[1])
```'
WHERE slug = 'sum-two-numbers';

UPDATE problem SET solution_md = '两个整数比较大小即可，不必排序。

**Python**
```python
a, b = map(int, input().split())
print(max(a, b))
```

**Java**（类名必须是 Main）
```java
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner in = new Scanner(System.in);
        long a = in.nextLong();
        long b = in.nextLong();
        System.out.println(Math.max(a, b));
    }
}
```

**JavaScript**
```javascript
const nums = require("fs").readFileSync(0, "utf8").match(/-?[0-9]+/g).map(Number)
console.log(Math.max(nums[0], nums[1]))
```'
WHERE slug = 'max-of-two';

UPDATE problem SET solution_md = 'n = 0 单独看，答案是 1；其余情况不断除以 10 并计数，除到 0 为止。

**Python**
```python
n = int(input())
count = 0
if n == 0:
    count = 1
while n > 0:
    n //= 10
    count += 1
print(count)
```

**Java**（类名必须是 Main）
```java
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner in = new Scanner(System.in);
        long n = in.nextLong();
        int count = 0;
        if (n == 0) {
            count = 1;
        }
        while (n > 0) {
            n /= 10;
            count++;
        }
        System.out.println(count);
    }
}
```

**JavaScript**
```javascript
const n = Number(require("fs").readFileSync(0, "utf8").trim())
console.log(String(Math.abs(n)).length)
```'
WHERE slug = 'count-digits';

UPDATE problem SET solution_md = '读入整行后反转字符序列。不要顺手 trim 行内空格，答案里空格也要参与反转。

**Python**
```python
s = input()
print(s[::-1])
```

**Java**（类名必须是 Main）
```java
import java.io.BufferedReader;
import java.io.InputStreamReader;

public class Main {
    public static void main(String[] args) throws Exception {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        String s = br.readLine();
        if (s == null) {
            s = "";
        }
        System.out.println(new StringBuilder(s).reverse().toString());
    }
}
```

**JavaScript**
```javascript
const s = require("fs").readFileSync(0, "utf8").trimEnd()
console.log(Array.from(s).reverse().join(""))
```'
WHERE slug = 'reverse-string';

UPDATE problem SET solution_md = '1..n 逐个判断：先看是不是 15 的倍数，再看 3、5，最后才输出数字本身。

**Python**
```python
n = int(input())
for i in range(1, n + 1):
    if i % 15 == 0:
        print("FizzBuzz")
    elif i % 3 == 0:
        print("Fizz")
    elif i % 5 == 0:
        print("Buzz")
    else:
        print(i)
```

**Java**（类名必须是 Main）
```java
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner in = new Scanner(System.in);
        int n = in.nextInt();
        StringBuilder out = new StringBuilder();
        for (int i = 1; i <= n; i++) {
            if (i % 15 == 0) {
                out.append("FizzBuzz");
            } else if (i % 3 == 0) {
                out.append("Fizz");
            } else if (i % 5 == 0) {
                out.append("Buzz");
            } else {
                out.append(i);
            }
            out.append(System.lineSeparator());
        }
        System.out.print(out);
    }
}
```

**JavaScript**
```javascript
const n = Number(require("fs").readFileSync(0, "utf8").trim())
for (let i = 1; i <= n; i++) {
  if (i % 15 === 0) console.log("FizzBuzz")
  else if (i % 3 === 0) console.log("Fizz")
  else if (i % 5 === 0) console.log("Buzz")
  else console.log(i)
}
```'
WHERE slug = 'fizzbuzz-n';

UPDATE problem SET solution_md = '两数相减再取绝对值即可；用 64 位整型避免相减时溢出。

**Python**
```python
a, b = map(int, input().split())
print(abs(a - b))
```

**Java**（类名必须是 Main）
```java
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner in = new Scanner(System.in);
        long a = in.nextLong();
        long b = in.nextLong();
        System.out.println(Math.abs(a - b));
    }
}
```

**JavaScript**
```javascript
const nums = require("fs").readFileSync(0, "utf8").match(/-?[0-9]+/g).map(Number)
console.log(Math.abs(nums[0] - nums[1]))
```'
WHERE slug = 'abs-diff';

UPDATE problem SET solution_md = '用等差数列求和公式 n*(n+1)/2 一步算出，不要循环累加。

**Python**
```python
n = int(input())
print(n * (n + 1) // 2)
```

**Java**（类名必须是 Main）
```java
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner in = new Scanner(System.in);
        long n = in.nextLong();
        System.out.println(n * (n + 1) / 2);
    }
}
```

**JavaScript**
```javascript
const n = Number(require("fs").readFileSync(0, "utf8").trim())
console.log((n * (n + 1)) / 2)
```'
WHERE slug = 'sum-1-to-n';

UPDATE problem SET solution_md = '对 2 取模判断即可；负数取模的结果不为 0，同样判为奇数。

**Python**
```python
x = int(input())
print("even" if x % 2 == 0 else "odd")
```

**Java**（类名必须是 Main）
```java
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner in = new Scanner(System.in);
        long x = in.nextLong();
        System.out.println(x % 2 == 0 ? "even" : "odd");
    }
}
```

**JavaScript**
```javascript
const x = Number(require("fs").readFileSync(0, "utf8").trim())
console.log(x % 2 === 0 ? "even" : "odd")
```'
WHERE slug = 'parity-check';

UPDATE problem SET solution_md = '整行读入后取长度，不要按空白切分；空行也算 0 个字符。

**Python**
```python
print(len(input()))
```

**Java**（类名必须是 Main）
```java
import java.io.BufferedReader;
import java.io.InputStreamReader;

public class Main {
    public static void main(String[] args) throws Exception {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        String line = br.readLine();
        if (line == null) {
            line = "";
        }
        System.out.println(line.length());
    }
}
```

**JavaScript**
```javascript
const line = require("fs").readFileSync(0, "utf8").trimEnd()
console.log(Array.from(line).length)
```'
WHERE slug = 'char-count';

UPDATE problem SET solution_md = '三个数两两比较，或直接用语言内置的最小值函数。

**Python**
```python
nums = list(map(int, input().split()))
print(min(nums))
```

**Java**（类名必须是 Main）
```java
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner in = new Scanner(System.in);
        long a = in.nextLong();
        long b = in.nextLong();
        long c = in.nextLong();
        System.out.println(Math.min(a, Math.min(b, c)));
    }
}
```

**JavaScript**
```javascript
const nums = require("fs").readFileSync(0, "utf8").match(/-?[0-9]+/g).map(Number)
console.log(Math.min(...nums))
```'
WHERE slug = 'min-of-three';

UPDATE problem SET solution_md = '转成字符串后双指针向中间比；数字反转的写法要单独处理 0 和前导零。

**Python**
```python
s = input()
print("YES" if s == s[::-1] else "NO")
```

**Java**（类名必须是 Main）
```java
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner in = new Scanner(System.in);
        String s = in.next();
        String r = new StringBuilder(s).reverse().toString();
        System.out.println(s.equals(r) ? "YES" : "NO");
    }
}
```

**JavaScript**
```javascript
const s = require("fs").readFileSync(0, "utf8").trim()
const r = Array.from(s).reverse().join("")
console.log(s === r ? "YES" : "NO")
```'
WHERE slug = 'is-palindrome-digits';
