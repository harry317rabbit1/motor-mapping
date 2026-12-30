import os
import re
import numpy as np
import pandas as pd
import tkinter as tk
from tkinter import filedialog
from openpyxl import Workbook

# =========================
# 1. 用户选择 output.xlsx
# =========================

root = tk.Tk()
root.withdraw()

input_file = filedialog.askopenfilename(
    title="请选择需要分析的 output.xlsx",
    filetypes=[("Excel files", "*.xlsx")]
)

if not input_file:
    raise ValueError("未选择文件，程序已停止。")

# 输出目录：放在所选 output.xlsx 的同一目录下
base_dir = os.path.dirname(input_file)
save_dir = os.path.join(base_dir, "output_analysis_results")
if os.path.exists(save_dir):
    raise FileExistsError('结果目录已存在，请先备份并移走该目录，或在新的工作副本中运行。')

print("读取文件:", input_file)
print("输出目录:", save_dir)


# =========================
# 2. 需要创建的8个Excel文件
# =========================

excel_names = [
    '右掌指.xlsx',
    '右腕.xlsx',
    '右肘.xlsx',
    '右肩.xlsx',
    '左掌指.xlsx',
    '左腕.xlsx',
    '左肘.xlsx',
    '左肩.xlsx'
]

row_coords = [3200, 2800, 2400, 2000, 1600, 1200, 800, 400, 0, -400, -800, -1200, -1600]
col_coords = [0, 400, 800, 1200, 1600, 2000, 2400, 2800, 3200, 3600]

col_to_excel = {
    "B": "右掌指.xlsx",
    "C": "右腕.xlsx",
    "D": "右肘.xlsx",
    "E": "右肩.xlsx",
    "G": "左掌指.xlsx",
    "H": "左腕.xlsx",
    "I": "左肘.xlsx",
    "J": "左肩.xlsx"
}

excel_col_to_idx = {
    "B": 1,
    "C": 2,
    "D": 3,
    "E": 4,
    "G": 6,
    "H": 7,
    "I": 8,
    "J": 9
}


# =========================
# 3. 创建8个Excel模板
# =========================

workbooks = {}

for name in excel_names:
    wb = Workbook()
    ws = wb.active
    ws.title = "Sheet1"

    # A2:A14
    for i, value in enumerate(row_coords, start=2):
        ws.cell(row=i, column=1, value=value)

    # B1:K1
    for j, value in enumerate(col_coords, start=2):
        ws.cell(row=1, column=j, value=value)

    workbooks[name] = wb


# 坐标映射到 Excel 单元格位置
row_coord_to_excel_row = {
    value: i for i, value in enumerate(row_coords, start=2)
}

col_coord_to_excel_col = {
    value: j for j, value in enumerate(col_coords, start=2)
}


# =========================
# 4. 读取用户选择的 output.xlsx
# =========================

df = pd.read_excel(input_file, header=None)


# =========================
# 5. 工具函数
# =========================

def extract_coord_from_csv_path(text):
    """
    从类似：
    -400-000_1DLC_model.csv

    提取：
    row_coord = -400
    col_coord = 000
    """
    text = str(text)

    match = re.search(
        r'(?:^|[\\/])(?P<coord>-?\d+-\d+)_.*?\.csv',
        text,
        flags=re.IGNORECASE
    )

    if match is None:
        return None, None

    coord_text = match.group("coord")

    match2 = re.match(r'(?P<row>-?\d+)-(?P<col>\d+)$', coord_text)

    if match2 is None:
        return None, None

    row_coord = int(match2.group("row"))
    col_coord = int(match2.group("col"))

    return row_coord, col_coord


def mean_of_majority_sign(values):
    """
    统计正数和负数数量。
    取数量较多的一类，计算其平均值。
    如果正负数量相等，默认取正数平均值。
    """
    numeric_values = pd.to_numeric(values, errors="coerce")

    positives = numeric_values[numeric_values > 0]
    negatives = numeric_values[numeric_values < 0]

    n_pos = len(positives)
    n_neg = len(negatives)

    if n_pos == 0 and n_neg == 0:
        return np.nan

    if n_pos >= n_neg:
        return float(positives.mean()) if n_pos > 0 else np.nan
    else:
        return float(negatives.mean()) if n_neg > 0 else np.nan


def has_non_numeric(values):
    """
    检查是否存在非数字。
    空白 NaN 不算非数字。
    """
    original = pd.Series(values)
    not_empty = original.notna()

    converted = pd.to_numeric(original, errors="coerce")
    non_numeric_mask = not_empty & converted.isna()

    return bool(non_numeric_mask.any())


# =========================
# 6. 主循环：查找A列包含.csv的行
# =========================

bad_csv_rows = []

for row_idx in range(len(df)):

    cell_value = df.iloc[row_idx, 0]

    if pd.isna(cell_value):
        continue

    cell_text = str(cell_value)

    if ".csv" not in cell_text.lower():
        continue

    row_coord, col_coord = extract_coord_from_csv_path(cell_text)

    if row_coord is None or col_coord is None:
        bad_csv_rows.append({
            "csv_name": cell_text,
            "reason": "无法解析坐标"
        })
        continue

    if row_coord not in row_coord_to_excel_row or col_coord not in col_coord_to_excel_col:
        bad_csv_rows.append({
            "csv_name": cell_text,
            "reason": f"坐标不在模板范围内: row={row_coord}, col={col_coord}"
        })
        continue

    # .csv 行以下五行
    sub_df = df.iloc[row_idx + 1: row_idx + 6, :]

    # 逐列检查和写入
    for col_letter, target_excel in col_to_excel.items():

        col_idx = excel_col_to_idx[col_letter]

        if col_idx >= df.shape[1]:
            bad_csv_rows.append({
                "csv_name": cell_text,
                "reason": f"原始表格缺少 {col_letter} 列"
            })
            continue

        values = sub_df.iloc[:, col_idx]

        if has_non_numeric(values):
            bad_csv_rows.append({
                "csv_name": cell_text,
                "reason": f"以下五行的 {col_letter} 列包含非数字"
            })

        result_value = mean_of_majority_sign(values)

        wb = workbooks[target_excel]
        ws = wb.active

        target_row = row_coord_to_excel_row[row_coord]
        target_col = col_coord_to_excel_col[col_coord]

        ws.cell(row=target_row, column=target_col, value=result_value)


# =========================
# 7. 保存8个Excel文件
# =========================

os.makedirs(save_dir, exist_ok=False)
for name, wb in workbooks.items():
    save_path = os.path.join(save_dir, name)
    wb.save(save_path)


# =========================
# 8. 保存非数字记录
# =========================

bad_df = pd.DataFrame(bad_csv_rows)

bad_save_path = os.path.join(save_dir, "包含非数字的csv行记录.xlsx")
bad_df.to_excel(bad_save_path, index=False)


print("处理完成。")
print(f"8个Excel文件已保存到: {save_dir}")
print(f"非数字记录已保存到: {bad_save_path}")
print(bad_df.head())
