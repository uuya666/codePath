import type { PluginLang } from '../stores/plugins'

/** 各语言起步模板 */
export function languageTemplate(lang: string): string {
  switch (lang) {
    case 'java':
      return `import java.util.*;
public class Main {
  public static void main(String[] args) {
    Scanner in = new Scanner(System.in);
    // 从 stdin 读取，向 stdout 打印
    System.out.println("hello sandbox");
  }
}
`
    case 'cpp':
      return `#include <bits/stdc++.h>
using namespace std;
int main() {
  ios::sync_with_stdio(false);
  cin.tie(nullptr);
  cout << "hello sandbox" << endl;
  return 0;
}
`
    case 'javascript':
      return `const fs = require('fs');
const data = fs.readFileSync(0, 'utf8').trim();
console.log(data || 'hello sandbox');
`
    case 'typescript':
      return `// TypeScript 示例（当前仅编辑预览）
function main(): void {
  const msg: string = "hello sandbox";
  console.log(msg);
}
main();
`
    case 'go':
      return `package main

import (
\t"bufio"
\t"fmt"
\t"os"
)

func main() {
\tin := bufio.NewReader(os.Stdin)
\tline, _ := in.ReadString('\\n')
\tif line == "" {
\t\tfmt.Println("hello sandbox")
\t\treturn
\t}
\tfmt.Print(line)
}
`
    case 'rust':
      return `use std::io::{self, BufRead};

fn main() {
    let stdin = io::stdin();
    let mut lines = stdin.lock().lines();
    match lines.next() {
        Some(Ok(line)) if !line.is_empty() => println!("{}", line),
        _ => println!("hello sandbox"),
    }
}
`
    case 'sql':
      return `-- SQL 示例（当前仅编辑预览）
SELECT 'hello sandbox' AS message;
`
    case 'csharp':
      return `using System;

class MainClass {
  static void Main() {
    var line = Console.ReadLine();
    Console.WriteLine(string.IsNullOrEmpty(line) ? "hello sandbox" : line);
  }
}
`
    case 'kotlin':
      return `fun main() {
    val line = readLine()
    println(if (line.isNullOrBlank()) "hello sandbox" else line)
}
`
    case 'php':
      return `<?php
echo "hello sandbox\\n";
`
    case 'ruby':
      return `puts "hello sandbox"
`
    case 'swift':
      return `print("hello sandbox")
`
    case 'python':
    default:
      return `import sys

def main():
    # data = sys.stdin.read()
    print("hello sandbox")

if __name__ == "__main__":
    main()
`
  }
}

/** 常用片段（插入到光标处） */
export function languageSnippets(lang: string): { id: string; label: string; body: string }[] {
  switch (lang as PluginLang | string) {
    case 'python':
      return [
        { id: 'py-for', label: 'for 循环', body: 'for i in range(n):\n    ' },
        { id: 'py-read', label: '读入全部', body: 'data = sys.stdin.read().split()\n' },
        { id: 'py-def', label: '函数', body: 'def solve():\n    pass\n' },
      ]
    case 'java':
      return [
        { id: 'java-for', label: 'for 循环', body: 'for (int i = 0; i < n; i++) {\n    \n}\n' },
        { id: 'java-arr', label: '读 int', body: 'int n = in.nextInt();\n' },
      ]
    case 'cpp':
      return [
        { id: 'cpp-for', label: 'for 循环', body: 'for (int i = 0; i < n; ++i) {\n  \n}\n' },
        { id: 'cpp-fast', label: '快读头', body: 'ios::sync_with_stdio(false);\ncin.tie(nullptr);\n' },
      ]
    case 'javascript':
    case 'typescript':
      return [
        { id: 'js-fn', label: '函数', body: 'function solve() {\n  \n}\n' },
        { id: 'js-map', label: 'map', body: 'const out = arr.map((x) => x);\n' },
      ]
    case 'go':
      return [
        { id: 'go-for', label: 'for 循环', body: 'for i := 0; i < n; i++ {\n\t\n}\n' },
        { id: 'go-scan', label: '读入', body: 'var n int\nfmt.Scan(&n)\n' },
      ]
    case 'rust':
      return [
        { id: 'rs-for', label: 'for 循环', body: 'for i in 0..n {\n    \n}\n' },
        { id: 'rs-vec', label: 'Vec', body: 'let mut a: Vec<i32> = Vec::new();\n' },
      ]
    case 'csharp':
      return [
        { id: 'cs-for', label: 'for 循环', body: 'for (int i = 0; i < n; i++) {\n  \n}\n' },
        { id: 'cs-read', label: '读行', body: 'string line = Console.ReadLine();\n' },
      ]
    case 'kotlin':
      return [
        { id: 'kt-for', label: 'for 循环', body: 'for (i in 0 until n) {\n    \n}\n' },
        { id: 'kt-read', label: '读入', body: 'val n = readLine()!!.toInt()\n' },
      ]
    case 'php':
      return [
        { id: 'php-for', label: 'for 循环', body: 'for ($i = 0; $i < $n; $i++) {\n  \n}\n' },
      ]
    case 'ruby':
      return [
        { id: 'rb-each', label: 'each', body: 'arr.each do |x|\n  \nend\n' },
      ]
    case 'swift':
      return [
        { id: 'sw-for', label: 'for 循环', body: 'for i in 0..<n {\n  \n}\n' },
      ]
    case 'sql':
      return [
        { id: 'sql-sel', label: 'SELECT', body: 'SELECT *\nFROM table_name\nWHERE 1 = 1;\n' },
        { id: 'sql-join', label: 'JOIN', body: 'SELECT a.*, b.*\nFROM a\nJOIN b ON a.id = b.a_id;\n' },
      ]
    default:
      return []
  }
}

/** Monaco 语言 id；未内置的回退到接近语言或 plaintext */
export function monacoLanguageId(lang: string): string {
  const map: Record<string, string> = {
    python: 'python',
    java: 'java',
    cpp: 'cpp',
    javascript: 'javascript',
    typescript: 'typescript',
    go: 'go',
    rust: 'rust',
    sql: 'sql',
    csharp: 'csharp',
    kotlin: 'java', // Monaco 无 kotlin，用 java 着色近似
    php: 'php',
    ruby: 'ruby',
    swift: 'swift',
  }
  return map[lang] || 'plaintext'
}

/** 轻量格式化：去行尾空白、压缩空行、统一换行 */
export function lightFormat(src: string): string {
  return src
    .replace(/\r\n/g, '\n')
    .replace(/[ \t]+$/gm, '')
    .replace(/\n{3,}/g, '\n\n')
    .replace(/^\n+/, '')
    .replace(/\n*$/, '\n')
}

/** 按语言做一点缩进整理（空格缩进） */
export function formatByLanguage(src: string, lang: string): string {
  let out = lightFormat(src)
  if (lang === 'python') {
    // 保持现有缩进，仅规范化 Tab → 4 spaces
    out = out.replace(/^\t+/gm, (m) => '    '.repeat(m.length))
  } else if (lang === 'go') {
    out = out.replace(/^ {4}/gm, '\t')
  }
  return out
}
