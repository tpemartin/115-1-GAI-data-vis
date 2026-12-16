# 臺灣食物類消費者物價指數（大類與中類）

**讀取提示**　`food-cpi-major-middle.csv` 有 3,154 筆資料、6 欄，使用逗號分隔，編碼為 UTF-8（含 BOM）。Python 請以 `utf-8-sig` 讀取，直接以 `utf-8` 讀取可能使首欄變成 `\ufeffdate`。R 可用 `readr::read_csv()`，並將 `item_code` 指定為字串。

## 1. 標題與概述

- 【官方已說明】上游為行政院主計總處「消費者物價基本分類暨項目群指數」，資料集識別碼 9158。資料集聯絡人為陳小姐（02-23803462）。[政府資料開放平臺](https://data.gov.tw/dataset/9158)
- 【檔案觀察】本子集收錄食物類整體及其 18 個直屬中類，供課堂比較月度價格變動、季節性與年增率。每個月有 19 條數列各一筆。
- 【檔案觀察】本次整理日期為 2026-12-09。資料期為 2013 年 1 月至 2026 年 10 月。平臺頁面所列詮釋資料更新時間為 2026-08-06 17:42，此為頁面資訊更新時間。
- 【未查得】原始 XML 的下載日期與官方檔案版號。

## 2. 資料蒐集方法

【官方已說明】統計對象為臺灣地區一般家庭為消費需要所購買的商品與服務。新鮮蔬果及水產品等，以每旬逢 2、5、8 日之價格為準，其餘以每旬逢 5 日為準。上游資料每月更新。[政府資料開放平臺](https://data.gov.tw/dataset/9158)

【未查得】本次核對的資料集頁面未詳載各中類查價樣本數、抽樣機制、查價工具及人工複核流程。

【檔案觀察】本檔為月度縱貫資料，共 166 個月。「食物類」本身為官方公布的大類彙整指數，共 166 筆。下列中類各有 166 筆，共 2,988 筆。

| `item_code` | `item_name` | `item_code` | `item_name` |
|---|---|---|---|
| F-1 | 穀類及其製品 | F-10 | 加工水果 |
| F-2 | 肉類 | F-11 | 乳類 |
| F-3 | 肉類製品 | F-12 | 食用油 |
| F-4 | 蛋類 | F-13 | 調味品 |
| F-5 | 水產品 | F-14 | 酒 |
| F-6 | 加工水產品 | F-15 | 非酒精性飲料及材料 |
| F-7 | 蔬菜 | F-16 | 調理食品 |
| F-8 | 加工蔬菜 | F-17 | 外食費 |
| F-9 | 水果 | F-18 | 其他食品 |

「其他食品」為官方命名的中類，與其他 17 個中類採相同口徑保留。

## 3. 資料清洗與前處理血統

- **機關端**　【官方已說明】本資料來自主計總處發布的 XML。[資料集來源頁](https://data.gov.tw/dataset/9158) 【未查得】機關端上游快照、去重鍵、缺漏與離群值處理、詳細加權與銜接程序、編算程式版本及管線。此公開檔為指數彙整值，逐筆查價資料的隱私處理程序亦未查得。
- **前次整理**　【檔案觀察】`pr0101a3m.xml` 的原始指數與年增率依月份及項目對應到同一列，產出 `food-cpi.csv`。原檔項目基期標籤為民國 110 年（2021 年）平均＝100，平臺概述文字另列民國 100 年。解讀本檔以 XML 的數列標籤為準。
- **本次整理**　【檔案觀察】使用 Python 3.11 的 `csv` 模組，以 UTF-8-sig 嚴格讀取 `food-cpi.csv`，篩選 `level` 為「大類」或「中類」，保留 6 欄。來源檔維持原樣。原有 `category` 可由保留的中類名稱識別，原有 `subcategory` 在篩選後皆空白，因此移除兩欄。指數及年增率均保留來源值，無插補、離群值處置、重新定基或重算。核對 `(date, item_code)` 唯一且各欄無空白，無去重刪列。

## 4. 資料字典

每列為一條數列在一個月份的觀察值。`date` 與 `item_code` 合用可識別每列。以下範圍與缺漏為全檔檢查結果。

| 欄名 | 定義 | 讀取型態 | 單位／本檔格式 | 全檔範圍與缺漏 | 官方可空及合法值規格／證據 |
|---|---|---|---|---|---|
| `date` | 觀察月份，以當月首日編碼 | 日期 | `YYYY-MM-01` | 2013-01-01 至 2026-10-01，缺漏 0 | 本地格式，官方規格【不適用】。日期範圍【檔案觀察】 |
| `item_code` | 前次整理建立的數列識別碼 | 字串 | `F` 為大類，`F-1` 至 `F-18` 為中類 | 19 個代碼，缺漏 0 | 本地代碼，官方規格【不適用】。【檔案觀察】 |
| `item_name` | 分類名稱，移除原始標籤的編號與基期註記 | 字串 | 食物類及上表 18 個中類 | 19 種，缺漏 0 | 官方可空規格【未查得】。清單【檔案觀察】 |
| `level` | 分類階層 | 字串 | `大類`、`中類` | 2 種，缺漏 0 | 本地編碼，官方規格【不適用】。【檔案觀察】 |
| `cpi` | 官方公布的當月指數 | 小數 | 2021 年平均＝100 | 49.70 至 163.85，缺漏 0 | 官方可空與數值範圍規格【未查得】。基期與範圍【檔案觀察】 |
| `yoy_pct` | 官方公布的當月相對於上年同月的年增率 | 小數 | % | −38.34 至 80.79，缺漏 0 | 官方可空與數值範圍規格【未查得】。來源與範圍【檔案觀察】 |

## 5. 使用限制與授權

【官方已說明】上游資料為公開資訊，採政府資料開放授權條款第 1 版。使用、改作及散布時請依條款標示來源。[資料集頁](https://data.gov.tw/dataset/9158) · [授權條款](https://data.gov.tw/license)

【檔案觀察】本檔僅有彙整指數、統計月份與分類欄位。【未查得】上游個別查價紀錄的同意程序與個資法適用說明。

## 6. 已知限制與外推邊界

- 【檔案觀察】來源檔僅涵蓋 2013 年 1 月至 2026 年 10 月。本檔可分析此期間內的月度變化。
- 【檔案觀察】本檔保留到中類。分析雞蛋、豬肉等個別項目須使用項目群資料。
- 【檔案觀察】「食物類」與中類分屬上下層。跨中類比較時可先篩選 `level == "中類"`，食物類整體趨勢使用 `F`，避免將不同層級的指數重複納入。若要分解整體 CPI 漲幅，還須查得相應權數及官方編算方式。
- 【官方已說明】統計範圍為臺灣地區一般家庭。【未查得】本檔無地區、所得別或家庭觀察值。全體指數的變化可用於描述整體價格趨勢，個別家庭的實際購買價格與支出變動須另有資料支持。[統計範圍](https://data.gov.tw/dataset/9158)

## Python 讀取與檢查

在 CSV 所在資料夾執行，使用 Python 3.9 以上標準函式庫。`food` 與 `middle` 分別為食物類整體及中類紀錄，「其他食品」亦可單獨取用。

```python
import csv
from collections import Counter
from datetime import date
from decimal import Decimal, InvalidOperation
from pathlib import Path

path = Path('food-cpi-major-middle.csv')
expected = ['date', 'item_code', 'item_name', 'level', 'cpi', 'yoy_pct']
with path.open(encoding='utf-8-sig', errors='strict', newline='') as stream:
    reader = csv.reader(stream, strict=True)
    original = next(reader)
    headers = [name.strip().strip('\ufeff\u200b').strip() for name in original]
    header_map = list(zip(original, headers))
    if len(set(headers)) != len(headers) or headers != expected:
        raise ValueError(f'欄名不符或重複：{header_map}')
    rows = []
    for line, values in enumerate(reader, 2):
        if len(values) != len(headers):
            raise ValueError(f'第 {line} 列欄數不符')
        row = dict(zip(headers, values))
        row['date'] = date.fromisoformat(row['date'])
        for field in ('cpi', 'yoy_pct'):
            try:
                value = Decimal(row[field])
                if not value.is_finite():
                    raise InvalidOperation
            except InvalidOperation as error:
                raise ValueError(f'第 {line} 列 {field} 數值異常：{row[field]!r}') from error
            row[field] = value
        rows.append(row)

food = [r for r in rows if r['level'] == '大類' and r['item_code'] == 'F']
other_food = [r for r in rows if r['level'] == '中類' and r['item_name'] == '其他食品']
non_other = [r for r in rows if r['level'] == '中類' and r['item_name'] != '其他食品']
middle = non_other + other_food
assert len(rows) == len(food) + len(other_food) + len(non_other) == 3154
assert len({(r['date'], r['item_code']) for r in rows}) == len(rows)
counts = Counter(r['item_code'] for r in rows)
assert len(counts) == 19 and set(counts.values()) == {166}
print(len(food), len(middle), len(other_food))  # 166 2988 166
```

## 證據與待查修訂表

| 待查項目 | 標籤 | 已檢視範圍 | 待補證據與查證方式 |
|---|---|---|---|
| 官方版號與下載日期 | 【未查得】 | 原始資料標籤、資料集頁 | 查原始下載紀錄與官方發布公告 |
| 抽樣、查價與人工複核 | 【未查得】 | 資料集頁 | 查官方物價統計調查方法與抽樣說明 |
| 去重、缺漏、離群處理、編算與管線 | 【未查得】 | 來源檔及資料集頁 | 查主計總處編布方法、權數表或詢問聯絡人 |
| 官方欄位可空與數值範圍規格 | 【未查得】 | 資料集頁及全檔分布 | 查官方資料交換格式規格 |
| 查價紀錄隱私與同意程序 | 【未查得】 | 公開彙整資料 | 查官方調查說明或詢問聯絡人 |

## 快捷追問

| 指令 | 用途 |
|---|---|
| `/audit [欄名]` | 核對欄位分布、缺漏、轉換失敗與極端值 |
| `/export` | 匯出完整 Markdown 說明書 |
