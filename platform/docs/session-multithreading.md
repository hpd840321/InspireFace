# A.5 — 多线程跟踪 + 提特征：Session 结论模板

## 参考实现

仓库示例 [`cpp/sample/api/sample_cpp_multithreading.cpp`](../../cpp/sample/api/sample_cpp_multithreading.cpp)：一线程执行跟踪并投递 token，另一线程消费 token并提特征；token 需 `HFCopyFaceBasicToken` 深拷贝。

## 待实测结论（在板上填写）

| 问题 | 结论 |
|------|------|
| 多线程 **共享** 同一 `HFSession` 是否安全？ | **默认建议：否** — 在未做权威压测前，按 **每路独立 `HFSession`** 或 **单线程串行算法** 设计；若必须共享，须以 `sample_cpp_multithreading` 为基线做 ≥30min 压测并在此填「是」 |
| 推荐模型 | **每进程/每路独立 `HFSession`**（与 [00-deployment-shape](../decisions/00-deployment-shape.md) 多子进程一致） |

## 压测记录

- 时长：  
- 崩溃 / 死锁：  
- 特征与单线程对照一致性：  

## 闭环 A.5

上述表格有明确结论 + 至少 **30min** 连续压测无异常，或记录已知缺陷与规避策略。
