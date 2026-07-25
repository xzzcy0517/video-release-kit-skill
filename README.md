# Video Release Kit Skill

一个 Kimi Code / AI Agent 技能（Skill）：从一个 `.srt` 字幕文件，一键生成视频剪辑与多平台发布的全套素材。

## 能生成什么

输入一个字幕文件，产出：

```
slides.html                  标题式章节幻灯片（深色科技风，供截图与预览）
章节命名.txt                  每行一页的「mm-ss 标题」映射
每页截图/NN_mm-ss_标题.png    每页全屏截图，文件名带章节时间点（剪辑时按时间对轨、整屏覆盖插入）
cover-horizontal.png         横版封面 3840×2160（16:9，B站等横屏平台）
cover-vertical.png           竖版封面 2160×3840（9:16，手机端）
各平台文案/                   哔哩哔哩、抖音、微信视频号、小红书发布文案
                             + 抖音章节要点 + 哔哩哔哩评论时间轴
```

## 环境要求

- macOS
- Google Chrome（无头模式截图用；缺 Chrome 时技能会明确提示，不会静默失败）

## 安装

把整个目录复制到你的 Agent 技能目录：

```bash
git clone https://github.com/xzzcy0517/video-release-kit-skill.git
cp -r video-release-kit-skill ~/.agents/skills/video-release-kit
```

## 使用

在支持 Skill 的 AI Agent（如 Kimi Code CLI）中，直接给一个 `.srt` 字幕文件并说明要为视频生成发布素材即可，例如：

> 这是我把录屏转出的字幕 video.srt，帮我生成章节截图、封面和各平台发布文案

Agent 会按 `SKILL.md` 中的流程执行：

1. 读字幕、按视频时长规划章节（章节卡在话题自然切换处）
2. 基于 `templates/slides-template.html` 生成深色科技风幻灯片
3. 用 `scripts/screenshot.sh` 逐页全屏截图（自动适配本机屏幕物理分辨率）
4. 逐张读图自检（标题不溢出、竖版封面主标题单行且足够大）
5. 生成 B站 / 抖音 / 微信视频号 / 小红书文案、抖音章节要点、B站评论时间轴
6. 按交付清单自检后交付，并附剪辑对轨提示

也可以只单独用截图脚本：

```bash
bash scripts/screenshot.sh slides.html 输出目录 章节命名.txt
```

不传 `章节命名.txt` 时截图命名为 `slide-NN.png`；传入后命名为 `NN_mm-ss_标题.png`，方便在剪辑软件里按时间对轨插入。

## 目录结构

```
├── SKILL.md                        技能定义与完整工作流程
├── scripts/
│   └── screenshot.sh               无头 Chrome 全屏截图脚本
└── templates/
    └── slides-template.html        深色科技风幻灯片模板
```

## 设计要点

- 章节页只有标题，是给视频插入目录用的；截图尺寸保证不小于屏幕物理分辨率，剪辑时可整屏覆盖
- 竖版封面针对手机端优化，内置竖屏加大字号媒体查询
- 所有文案必须基于字幕实际内容，不编造功能、数据或结论
