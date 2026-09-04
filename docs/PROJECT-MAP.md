# Project Map

本文件以树状方式速览项目信息(依赖、功能、构建)。供快速回顾使用。
配套阅读:[`CLAUDE.md`](../CLAUDE.md)(面向 Claude Code 的工程指引)。

## 仓库身份卡

```
jekyll-theme-mammut/            ← 本仓库(个人 fork,目录名/远程已改名)
├── 上游            cotes2020/jekyll-theme-chirpy
├── 版本            7.3.1 (gemspec + package.json 同步)
├── 双重角色         既是「主题源码」(打包成 RubyGem)
│                  又是「可运行演示站点」(_posts/_tabs 即是 Chirpy 官方 demo 文章)
├── 主分支          master  · 发布分支 origin/release(脚本里写 production)
├── 命名约定         一切上游标识仍为 jekyll-theme-chirpy,不要改
└── 提交规范         Conventional Commits(feat/fix/docs/style/ci…,commitlint+Husky 强制)
```

## 顶层结构树(带功能注释)

```
jekyll-theme-mammut/
│
├── _config.yml              ★ 站点核心配置(见下方「配置开关」节)
├── Gemfile  / *.gemspec     Ruby 依赖(RubyGems 打包定义)
├── package.json             前端依赖 + npm scripts + semantic-release 配置
├── rollup.config.js         JS 打包入口定义(见「构建管线」)
├── purgecss.js              Bootstrap 裁剪器(PurgeCSS)
├── eslint.config.js         扁平式 ESLint 配置(;  与 ' 强制)
├── .stylelintrc.json        SCSS 风格检查
├── index.html               → 重定向到 / 站点入口
│
├── _layouts/                ★ 页面骨架(每页由 front matter 拼装)
│   ├── compress.html           HTML 压缩(内嵌 penibelst/jekyll-compress-html v3.2.0)
│   ├── default.html            ★ 全局骨架:侧栏+顶栏+主区+右侧panel+底部tail+搜索弹层
│   ├── home.html               首页:置顶(pin)+分页
│   ├── post.html               文章页:panel→toc, tail→related-posts/post-nav, 脚本→comment
│   ├── page.html               普通页/标签页(Tab)
│   ├── category.html / categories.html / tag.html / tags.html / archives.html
│   └── ─────────────────────────────────────────────────────
│   ★ 组合机制:每个 layout 用 front matter 声明 panel_includes /
│     tail_includes / script_includes / refactor,由 default.html 动态 include
│
├── _includes/               ★ 主题核心(全部可复用片段,按功能分文件夹)
│   ├── head.html / favicons.html / lang.html / origin-type.html / js-selector.html
│   ├── sidebar.html / topbar.html / footer.html / notification.html
│   ├── search-loader.html / search-results.html    内置搜索(简版 Jekyll Search)
│   ├── refactor-content.html ★ 文章 HTML 后处理(表格/高亮/TOC锚点/checkbox图标)
│   ├── media-url.html        ★ 媒体 URL 解析(拼接 cdn/media_subpath/baseurl)
│   ├── datetime.html / read-time.html / post-sharing.html / related-posts.html / post-nav.html
│   ├── trending-tags.html / update-list.html / post-paginator.html
│   ├── toc-status.html / toc.html
│   ├── jsdelivr-combine.html  多个 CDN 库合并成一次请求
│   ├── embed/                ★ 媒体嵌入(通过 include 使用)
│   │   ├── youtube.html  ├── twitch.html  ├── bilibili.html
│   │   ├── spotify.html(新) ├── audio.html  └── video.html
│   ├── comments/             评论系统
│   │   ├── disqus.html  ├── utterances.html  └── giscus.html
│   ├── analytics/            Web 统计(6 家)
│   │   ├── google / goatcounter / umami / matomo / cloudflare / fathom
│   ├── pageviews/            goatcounter.html
│   └── 其他: post-description.html 等
│
├── _data/                   ★ 站点数据(主题的可配置内容)
│   ├── locales/               ★ i18n 文案,共 33 种语言(zh-CN/zh-TW/en/ja/…)
│   ├── origin/                ★ 第三方库 CDN/本地 双通道
│   │   ├── cors.yml            默认:jsDelivr CDN 地址表
│   │   └── basic.yml            自托管:assets/lib 本地路径表
│   ├── authors.yml / contact.yml(社交图标) / share.yml(分享平台) / media.yml(MIME 表)
│
├── _sass/                   ★ 样式系统
│   ├── main.scss             开发用入口(不含 Bootstrap)
│   ├── main.bundle.scss      生产用入口(先 @use vendors/bootstrap)
│   ├── abstracts/             变量 / mixins / placeholders / breakpoints
│   ├── base/                  reset / 排版 / 语法高亮主题
│   ├── components/            按钮 / 弹层
│   ├── layout/                sidebar / topbar / panel / footer
│   ├── pages/                 home / post / archives / categories / tags / search…
│   ├── themes/                _light.scss + _dark.scss(配色变量,深色模式核心)
│   └── vendors/               ⚠ 生成产物(PurgeCSS 输出 _bootstrap.scss,gitignore)
│
├── _javascript/             ★ 前端源码(Rollup 打包,按页面拆分)
│   ├── commons.js / home.js / categories.js / post.js / page.js / misc.js / theme.js
│   ├── modules/
│   │   ├── components/        back-to-top · clipboard · category-collapse ·
│   │   │                      img-loading(懒加载) · img-popup(GLightbox 弹窗) ·
│   │   │                      mermaid · mode-toggle(明暗切换) · locale-datetime(dayjs) ·
│   │   │                      search-display · tooltip-loader · toc/
│   │   └── layouts/           basic / sidebar / topbar
│   └── pwa/                   app.js + sw.js(Service Worker)
│
├── assets/
│   ├── css/jekyll-theme-chirpy.scss   ★ 唯一样式入口(按环境切 main / main.bundle)
│   ├── js/dist/*.min.js      ⚠ 生成产物(Rollup 输出,gitignore)
│   ├── js/data/               ★ Jekyll 液态生成的 JS 数据
│   │   ├── search.json(全站索引) · swconf.js(PWA 缓存配置) · mathjax.js(MathJax 配置)
│   ├── lib/                  ⚠ git submodule(cotes2020/chirpy-static-assets,自托管库,默认未 init)
│   ├── feed.xml(Atom) · 404.html · robots.txt · img/favicons
│
├── _posts/                  演示文章(测试主题用)
├── _tabs/                   about / archives / categories / tags
├── _plugins/posts-lastmod-hook.rb   ★ "最后修改时间":git log 取文件提交日期
├── tools/                   ★ 运维脚本
│   ├── run.sh      jekyll serve -l 开发预览(-p 生产模式)
│   ├── test.sh     生产构建 + htmlproofer 全站链接检查(CI 同款)
│   ├── release.sh  gem 打包/发布/合并(上游维护者用)
│   └── init.sh     用户初始化:重置到最近 release、转成个人站点
├── .github/workflows/       CI/CD
│   ├── ci.yml       多 Ruby(3.1-3.3)构建+测试
│   ├── lint-js.yml / lint-scss.yml / commitlint.yml / codeql.yml / stale.yml
│   ├── cd.yml / publish.yml / pr-filter.yml
│   └── starter/pages-deploy.yml   给用户部署 GitHub Pages 的模板
├── .devcontainer/           开发容器(自动 npm i + build)
└── docs/                    CHANGELOG / CONTRIBUTING / SECURITY / CODE_OF_CONDUCT / PROJECT-MAP(本文件)
```

## 依赖树

```
■ Ruby 运行时(Gemfile + gemspec)
├── jekyll ~> 4.3                     ★ 引擎
├── jekyll-paginate ~> 1.1            首页分页
├── jekyll-seo-tag ~> 2.8             SEO meta/OG 图
├── jekyll-archives ~> 2.2            分类/标签归档页生成
├── jekyll-sitemap ~> 1.4             sitemap.xml
├── jekyll-include-cache ~> 0.2       性能缓存(include_cached 底层)
├── html-proofer ~> 5.0   [test 组]   链接检查(tools/test.sh)
├── tzinfo / tzinfo-data  [Windows]   时区支持
├── wdm  ~> 0.2          [Windows]    文件监听
└── (内含:kramdown + rouge 语法高亮 · jekyll-compress-html 已在 _layouts 内嵌)
    所需 Ruby ≥ 3.1

■ Node 依赖(package.json)
├── dependencies
│   ├── bootstrap ^5.3.6              样式框架(生产时被 PurgeCSS 裁剪)
│   └── @popperjs/core ^2.11.8        Bootstrap 弹层依赖
└── devDependencies
    ├── rollup + @rollup/*            JS 打包(terser 压缩 / babel 转译 / node-resolve)
    ├── purgecss ^7                    裁掉用不到的 Bootstrap CSS
    ├── eslint ^9 + globals            静态检查
    ├── stylelint + config-standard-scss  SCSS 检查
    ├── husky + commitlint             Git 钩子 + 提交规范
    ├── semantic-release + 插件        自动化发版
    └── concurrently                   并行跑 build:css / build:js

■ 浏览器端第三方库(不进打包,由 _data/origin/*.yml 按 `type` 选择)
│   ╭─ cors.yml(默认 CDN) ──────────────┬─ basic.yml(自托管 assets/lib)──╮
│   Font Awesome 6.7 · tocbot · mermaid 11 · dayjs · simple-jekyll-search ·
│   GLightbox · MathJax · 网页字体(Lato/Source Sans Pro)
└── 切换逻辑:_includes/origin-type.html 依据 site.assets.self_host 设 type
```

## 配置开关树(`_config.yml` → 控制的功能)

```
_config.yml
├── lang / timezone                语言与时间(→ _data/locales 选 UI)
├── theme_mode: [light|dark|空]    明暗模式(mode-toggle.js 提供手动切换)
├── cdn / avatar / social_preview_image  资源地址
├── toc: true                      全局 TOC 开关(post front matter 可覆盖)
├── comments.provider              disqus | utterances | giscus(空=关)
├── analytics.{google,goatcounter,umami,matomo,cloudflare,fathom}
├── pageviews.provider             (目前仅 goatcounter)
├── assets.self_host.{enabled,env} CDN ↔ 自托管切换
├── pwa.{enabled,cache,deny_paths} PWA 可安装 + 离线缓存
├── paginate: 10                   首页分页
└── kramdown / compress_html       高亮 & HTML 压缩
```

## 功能 → 实现位置 一览

```
功能                                  实现入口
────────────────────────────────────────────────────────────
文章页/分页/置顶 pin            _layouts/home·post · jekyll-paginate
深色模式                        _sass/themes/{light,dark} + mode-toggle.js
i18n 33 种语言                  _data/locales + lang.html
目录 TOC                       tocbot + toc-status/toc.html (layout panel)
置顶/趋势标签                   trending-tags.html
层级分类/标签/归档页            _layouts/{categories,category,tag,tags,archives}+jekyll-archives
"最后更新"时间                  _plugins/posts-lastmod-hook.rb + update-list.html
代码高亮                        kramdown+rouge(内置于 Jekyll)
数学公式                        MathJax(page.math)
图表/流程图                     Mermaid(page.mermaid)
媒体嵌入                        _includes/embed/*(Youtube/Twitch/B站/Spotify/音视频)
内联图片放大/懒加载             img-popup(GLightbox)/img-loading
评论                            disqus/utterances/giscus
全文搜索                        simple-jekyll-search + search.json
Atom 订阅                       assets/feed.xml
分享到社交平台                   share.yml + post-sharing.html
阅读时间 / 上一篇下一篇 / 相关文章  read-time / post-nav / related-posts
PWA 离线可安装                  pwa/{app,sw}.js + swconf.js + notification.html
Web 统计 / 阅读数                analytics/*  + pageviews/*
SEO/性能                        jekyll-seo-tag + sitemap + 资源合并 + HTML压缩
置顶按钮/代码复制/轻提示/本地化时间  back-to-top·clipboard·tooltip-loader·locale-datetime
```

## 构建 & 发布流程

```
开发循环
├── npm run build ──┬── build:css → purgecss.js → _sass/vendors/_bootstrap.scss(gitignore)
│                   └── build:js  → rollup     → assets/js/dist/*.min.js(gitignore)
├── bash tools/run.sh        ← jekyll serve -l;dev 下 Bootstrap 走 CDN、CSS 只编 main.scss
├── npm test ── eslint + stylelint
├── bash tools/test.sh       ← JEKYLL_ENV=production 全量构建 + htmlproofer
│
生成产物注意:dist/ 与 vendors/ 不入库但运行时必需;PWA 两个文件由 rollup
注入 Jekyll front matter(permalink)供 Jekyll 处理;发布 gem 时 release.sh 会 force-add。
```
