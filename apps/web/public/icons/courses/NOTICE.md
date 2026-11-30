# 课程图标来源

`apps/web/public/icons/courses/*.svg` 取自 [Devicon](https://devicon.dev)（仓库：https://github.com/devicons/devicon），
按 MIT License 使用，版权归 Devicon 及各品牌所有者所有。图标仅用于标识对应技术/工具的课程，不代表官方合作。

图标与课程的对应关系登记在 `apps/web/src/utils/courseIcons.ts`。新增课程时先在该文件登记，
未登记的课程会自动回落到 `public/icons/categories` 的内容域图标。

更新方式：从 Devicon 取 `icons/<name>/<name>-original.svg`（Jest 用 `jest-plain.svg`），
保持文件名与映射一致即可，不需要改动构建配置。
