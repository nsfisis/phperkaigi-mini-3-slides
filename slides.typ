#import "@preview/touying:0.6.3": *
#import "@preview/cjk-unbreak:0.2.0": remove-cjk-break-space
#import "@preview/cetz:0.5.2"
#import "@preview/cetz-plot:0.1.4": plot
#import "setoka.typ": *

#show: remove-cjk-break-space

#show: setoka-theme.with(
  aspect-ratio: "16-9",
  config-info(
    title: [
      最近作っている\
      Rust 製 Composer の進捗
    ],
    subtitle: [PHPerKaigi mini \#3],
    author: [nsfisis (いまむら)],
    date: datetime(year: 2026, month: 7, day: 27),
  ),
)

#set text(font: "BIZ UDPGothic", lang: "ja")
#show raw: set text(font: "UDEV Gothic 35")

#let color-composer = rgb("#3b82f6")
#let color-shirabe = rgb("#e2682b")

#let bench-panel(cols, vals, errs, texts, ymax, yticks, size: (5.4, 6.4)) = {
  let n = vals.len()
  plot.plot(
    size: size,
    axis-style: "left",
    x-min: 0,
    x-max: n,
    y-min: 0,
    y-max: ymax,
    x-tick-step: none,
    x-minor-tick-step: none,
    x-ticks: ((0, none),),
    y-tick-step: none,
    y-ticks: yticks.map(v => (v, text(size: 9pt)[#v s])),
    y-grid: true,
    x-label: none,
    y-label: none,
    legend: none,
    {
      for i in range(n) {
        plot.add-bar(
          ((i + 0.5, vals.at(i)),),
          bar-width: 0.62,
          style: (fill: cols.at(i), stroke: none),
        )
      }
      plot.annotate({
        for i in range(n) {
          let x = i + 0.5
          let v = vals.at(i)
          let e = errs.at(i)
          cetz.draw.line((x, v - e), (x, v + e), stroke: black + 1pt)
          cetz.draw.line(
            (x - 0.09, v + e),
            (x + 0.09, v + e),
            stroke: black + 1pt,
          )
          cetz.draw.line(
            (x - 0.09, v - e),
            (x + 0.09, v - e),
            stroke: black + 1pt,
          )
          cetz.draw.content(
            (x, v + e + ymax * 0.06),
            text(size: 11pt)[#texts.at(i)],
          )
        }
      })
    },
  )
}

#let bench-legend(items, y) = {
  for (col, label, x) in items {
    cetz.draw.rect(
      (x, y - 0.22),
      (x + 0.44, y + 0.22),
      fill: col,
      stroke: none,
    )
    cetz.draw.content((x + 0.6, y), text(size: 15pt)[#label], anchor: "west")
  }
}

#title-slide()

#[
  #set align(horizon)

  前回までのあらすじ\
  ここから
]

---

#[
  #set align(center + horizon)
  #set text(size: 60pt)

  biome oxc esbuild\
  uv bun......
]

---

#[
  #set align(center + horizon)

  #grid(
    columns: (auto, auto, auto),
    column-gutter: 0.6em,
    align: horizon,
    text(size: 64pt)[世は大],
    text(size: 22pt)[
      その言語で書かれた\
      ツールチェーンを\
      速そうな別言語で\
      書き直して生産性を\
      引き上げていけたら\
      いいんじゃないか
    ],
    text(size: 64pt)[時代],
  )
]

---

#[
  #set align(center + horizon)

  Rust 製 Composer

  #v(0.5em)

  Mozart
]

---

#[
  #set align(horizon)

  より高い互換性を目指して\
  書き直し中

  → Shirabe
]

---

#[
  #set align(horizon)

  前回までのあらすじ\
  ここまで
]

---

#[
  #set align(center + horizon)

  どのくらい動くのか
]

---

#[
  #set align(center + horizon)
  #set text(size: 40pt)

  self-update, archive 以外の\
  コマンドはおおよそ動く

  #set text(size: 36pt)
  ※plugin/scripts 機能を除く
]

---

#[
  #set align(center + horizon)

  本家のテストをそのまま移植

  #v(0.5em)
  #set text(size: 56pt)
  1,096 / 1,221 件
]

---

#[
  #set align(center + horizon)
  #set text(size: 9pt, fill: black)

  // hyperfine による計測結果。スクリプトは bench/ を参照
  //   require        : 10 runs / monolog/monolog
  //   create-project :  5 runs / laravel/laravel
  #let cols = (color-composer, color-shirabe)

  #cetz.canvas({
    import cetz.draw: *

    rect((-1.9, -0.9), (19.6, 9.6), fill: white, stroke: none)

    set-style(
      axes: (
        stroke: black,
        tick: (stroke: black),
        grid: (stroke: rgb("#cccccc") + 0.5pt),
      ),
    )

    let panels = (
      (
        [require\ #text(size: 11pt)[(--no-install)]],
        (0.851, 0.462),
        (0.120, 0.077),
        ([0.85], [0.46]),
        1.15,
        (0.0, 0.25, 0.5, 0.75, 1.0),
      ),
      (
        [create-project\ #text(size: 11pt)[(キャッシュあり)]],
        (5.574, 5.660),
        (0.321, 0.754),
        ([5.6], [5.7]),
        9.5,
        (0, 2, 4, 6, 8),
      ),
      (
        [create-project\ #text(size: 11pt)[(キャッシュなし)]],
        (22.19, 25.31),
        (0.75, 0.51),
        ([22], [25]),
        30,
        (0, 10, 20, 30),
      ),
    )

    for (i, p) in panels.enumerate() {
      let (title, vals, errs, texts, ymax, yticks) = p
      group({
        translate((i * 7.2, 0))
        bench-panel(cols, vals, errs, texts, ymax, yticks)
        content((2.7, 7.3), text(size: 15pt)[#title])
      })
    }

    // 凡例
    let ly = 9.0
    bench-legend(
      (
        (color-composer, [Composer], 0.4),
        (color-shirabe, [Shirabe], 4.4),
      ),
      ly,
    )
  })
]

---

#[
  #set align(center + horizon)

  100%の互換性に向けて
]

---

#[
  #set align(top)
  #v(0.3em)

  PHP 処理系との連携#pause

  #set text(size: 30pt)
  #v(0.5em)

  - `php` / `ext-*` の要求判定には*本物の*\
    PHP が要る#pause
  - `php` コマンドを子プロセスで起動
  - Unix domain socket で RPC
]

---

#[
  #set align(top)
  #v(0.3em)

  Pluginの仕組み (予定)#pause

  #set text(size: 30pt)
  #v(0.5em)

  - RPC を双方向に拡張#pause
  - それぞれのクラスに Rust 側へ処理を投げる \
    プロキシを用意#pause
  - プロキシのコードは本家ソースから自動生成
]

---

#[
  #set align(top)
  #v(0.3em)

  まとめ

  #set text(size: 30pt)
  #v(0.5em)

  - Rust 製 Composer、Shirabe を開発中
  - Plugin を含めた *100%* 互換を目指す
  - コマンドはおおよそ動く / テスト移植 9割
  - 速度は Composer よりやや遅い、\
    場合によっては 2 倍弱速い
  - Plugin は「PHP 子プロセス + RPC」で
]

---

#[
  #set align(horizon + center)

  PHP カンファレンス愛媛2026\
  10月3日 (土)

  チケット販売中！！！
]
