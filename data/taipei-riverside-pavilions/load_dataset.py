"""讀取臺北市河濱休憩點原始 CSV；不修改原檔。"""
import csv
import io
import math
import sys
from pathlib import Path

import pandas as pd


def load_dataset(path):
    raw = Path(path).read_bytes()
    candidates = []
    for encoding in ('utf-8-sig', 'utf-8', 'cp950', 'big5'):
        try:
            raw.decode(encoding, errors='strict')
            candidates.append(encoding)
        except UnicodeError:
            pass
    if not candidates:
        raise UnicodeError('無法以候選編碼嚴格解碼')
    encoding = 'utf-8-sig' if 'utf-8-sig' in candidates else candidates[0]
    rows = list(csv.reader(io.StringIO(raw.decode(encoding), newline=''), strict=True))
    if not rows:
        raise ValueError('CSV 為空')
    original = rows[0]
    names = [s.replace('\ufeff', '').replace('\u200b', '').strip() for s in original]
    if len(set(names)) != len(names):
        raise ValueError('清理後欄名重複')
    expected = ['Riverside_Park', 'Location', 'Latitude', 'Longitude', 'Type']
    if names != expected or any(len(row) != len(names) for row in rows[1:]):
        raise ValueError('欄名或資料列長度與規格不符')
    df = pd.DataFrame(rows[1:], columns=names, dtype='string')
    print('候選編碼:', candidates, '採用:', encoding, '欄名對照:', list(zip(original, names)))
    for col, lo, hi in [('Latitude', -90, 90), ('Longitude', -180, 180)]:
        s = df[col].str.strip()
        nums = pd.to_numeric(s.mask(s.eq('')), errors='coerce')
        bad = s.ne('') & (nums.isna() | ~nums.map(lambda x: pd.notna(x) and math.isfinite(x)))
        if bad.any():
            raise ValueError(f'{col}: {bad.sum()} 筆轉換失敗，例：{s[bad].head().tolist()}')
        if ((nums < lo) | (nums > hi)).any():
            raise ValueError(f'{col}: 座標超出一般經緯度範圍')
        df[col] = nums
    # 本快照未發現彙整或其他列；不將設施名稱中的文字模糊匹配為彙整列。
    aggregate = df['Riverside_Park'].isin(['合計', '總計', '小計'])
    other = df['Riverside_Park'].eq('其他') & ~aggregate
    details, totals, others = df[~aggregate & ~other].copy(), df[aggregate].copy(), df[other].copy()
    assert len(details) + len(totals) + len(others) == len(df)
    print(f'共 {len(df)} 筆、{len(df.columns)} 欄；明細 {len(details)}、彙整 {len(totals)}、其他 {len(others)}')
    print('座標缺漏:', df[['Latitude', 'Longitude']].isna().sum().to_dict())
    return details, totals, others


if __name__ == '__main__':
    path = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).with_name('taipei-riverside-pavilions.csv')
    details, totals, others = load_dataset(path)
    print(details.head().to_string(index=False))
