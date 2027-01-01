# Time Since Page or Session Start

A Google Tag Manager **web variable template** that returns the time since a page opened or a session started. Add it to a GA4 event tag as an event parameter. It needs no delay on tags or links, because GTM calculates the value when the tag fires.

日本語の説明は[後半](#日本語)にあります。

## Settings

| Setting | Options |
|---|---|
| Measure time since | This page opened / GA4 session started / Custom session started |
| Return as | Seconds (`8.8`) / Milliseconds (`8750`) / Time range (`2. 5-10s`) |
| GA4 measurement ID | Optional. For sites with more than one GA4 property |
| Ignore values longer than | Optional, in minutes. Excludes tabs left open |

## Setup

1. Create a variable from this template and choose the settings.
2. In your GA4 event tag, add an event parameter such as `time_since_page_s` and select the variable.
3. In GA4, register the parameter: a number as a **custom metric**, a time range as an event-scoped **custom dimension**.

## Good to know

- The value is the time when GTM evaluates the variable, which can be slightly later than the user's action.
- **This page opened** starts when the GTM snippet runs (`gtm.start`), not when navigation begins. It is undefined on Initialization triggers, so use Page View or later.
- On single-page apps, page time does not reset on virtual page views.
- Time includes periods when the tab is hidden. It is not engagement time.
- **GA4 session** has one-second precision. It can be undefined before GA4 has set its cookie on a first visit, and can still show the previous session until GA4 starts a new one.
- Session options return undefined without `analytics_storage` consent.
- In BigQuery, seconds can appear in `double_value` or `int_value`. Use `COALESCE(value.double_value, value.int_value)`.

The template sends no data and writes no cookies.  
Tasuku Arai assumes no responsibility for any disadvantages arising from the use of this template, as such matters can be adjusted at the user's discretion.

---

## 日本語

ページを開いてから、またはセッションが始まってからの時間を返す、GTMの**ウェブ用変数テンプレート**です。GA4イベントタグのパラメータに設定して使います。タグの発火時に計算するので、タグやページ遷移を遅らせる必要はありません。

### 設定

| 項目 | 選択肢 |
|---|---|
| Measure time since | ページを開いた時点 / GA4のセッション開始 / 自分で決めたセッションの開始 |
| Return as | 秒（`8.8`）/ ミリ秒（`8750`）/ 時間帯（`2. 5-10s`） |
| GA4 measurement ID | 任意。GA4プロパティが複数あるサイト向け |
| Ignore values longer than | 任意（分）。放置されたタブを除外 |


### 使い方

1. このテンプレートから変数を作り、設定を選びます。
2. GA4イベントタグのパラメータ（例：`time_since_page_s`）に、その変数を指定します。
3. GA4の管理画面で登録します。数値は**カスタム指標**、時間帯はイベントスコープの**カスタムディメンション**です。

### 注意

- 値はGTMが変数を評価した時点のものです。実際の操作より少し遅れることがあります。
- ページの起点はGTMスニペットの実行時（`gtm.start`）です。Initializationトリガーでは取得できないので、ページビュー以降で使ってください。
- SPAでは、仮想ページ遷移をしてもページの時間はリセットされません。
- タブが非表示の時間も含みます。エンゲージメント時間ではありません。
- GA4セッションは1秒単位です。初回訪問でGA4がCookieを作る前は取得できません。また、GA4が新しいセッションを始めるまでは、前回のセッションの値が出ることがあります。
- セッション系は、`analytics_storage` の同意がないと値を返しません。
- BigQueryでは、秒の値が `double_value` と `int_value` に分かれることがあります。`COALESCE(value.double_value, value.int_value)` で取得してください。
- このテンプレートにより生じたデメリットに対しては、使用者の判断により調整できることから、Tasuku Araiは責任を負いません。

このテンプレートは、外部への送信もCookieの書き込みもしません。
