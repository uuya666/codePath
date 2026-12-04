"""端到端验判题：错答案必须 WA，三种语言的对答案必须 AC（真实执行器 + V103 修复后的用例）。"""
import json
import time
import urllib.request

BASE = "http://localhost:8080/api/v1"


def req(path, method="GET", body=None, token=None):
    data = json.dumps(body).encode() if body is not None else None
    r = urllib.request.Request(BASE + path, data=data, method=method)
    r.add_header("Content-Type", "application/json")
    if token:
        r.add_header("Authorization", "Bearer " + token)
    with urllib.request.urlopen(r, timeout=30) as resp:
        return json.loads(resp.read().decode())


token = req("/auth/login", "POST", {"username": "demo", "password": "demo123"})["data"]["token"]
problem = req("/problems/sum-two-numbers", token=token)["data"]
pid = problem["id"]
print(f"PROBLEM {problem['slug']} id={pid}")

RUNS = [
    ("错答案 / python", "python", "print(1)\n"),
    ("对答案 / python", "python", "a, b = map(int, input().split())\nprint(a + b)\n"),
    ("对答案 / java", "java", """import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner in = new Scanner(System.in);
        long a = in.nextLong();
        long b = in.nextLong();
        System.out.println(a + b);
    }
}
"""),
    ("对答案 / javascript", "javascript", """const nums = require("fs").readFileSync(0, "utf8").match(/-?[0-9]+/g).map(Number)
console.log(nums[0] + nums[1])
"""),
]

for label, lang, code in RUNS:
    sub = req("/submissions", "POST", {"problemId": pid, "language": lang, "code": code}, token)["data"]
    sid = sub["submissionId"]
    detail = {}
    for _ in range(60):
        time.sleep(0.5)
        detail = req(f"/submissions/{sid}", token=token)["data"]
        if detail.get("status") not in ("PENDING", "JUDGING", "RUNNING"):
            break
    cases = detail.get("cases") or []
    verdicts = [c.get("verdict") for c in cases]
    print(
        f"{label:18} verdict={detail.get('verdictSummary')!s:12} "
        f"{detail.get('passedCount')}/{detail.get('totalCount')} cases={verdicts}"
    )
    if detail.get("systemError"):
        print("    systemError:", detail["systemError"])
    for c in cases:
        if c.get("verdict") not in ("AC", None):
            print(f"    case{c.get('index')} {c.get('verdict')}: {(c.get('message') or '')[:90]}")
