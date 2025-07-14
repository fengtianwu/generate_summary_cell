# Cadence Summary Cell Generation Scripts

This project contains Cadence SKILL scripts designed to automatically generate a summary cell layout named "ALL_CELLS" within a specified library. This summary cell provides a visual overview by instantiating other qualifying cells from the same library.

The scripts are written to be compatible with Cadence version 6.1.6 and adhere to a strict, classic Lisp coding style.

## Files

- **`generate_summary_cell.lisp`**:
  This script selects qualifying cells and arranges them in a compact **matrix/grid** format within the "ALL_CELLS" layout. The grid is calculated to be as close to a square as possible.

- **`generate_summary_cell_row.lisp`**:
  This script selects the same qualifying cells but arranges them in a single **horizontal row**.

- **`cadence_skill_preferences.md`**:
  A markdown file that documents the specific coding conventions and style constraints that all SKILL scripts in this project must follow. This ensures compatibility and consistency.

- **`generate_summary_cell.prompt`**:
  The detailed prompt or specification that was used to generate the `generate_summary_cell.lisp` script. It outlines the core requirements, logic, and technical constraints.

## Core Logic

### Cell Selection Criterion
A cell named `X` is considered "qualifying" and will be included in the summary if and only if another cell named `Xc` (the original name with a "c" appended) also exists in the same library.

### How to Use
1.  Load the desired script into your Cadence CIW (Command Interpreter Window).
    ```lisp
    (load "generate_summary_cell.lisp")
    ```
2.  Call the top-level function with your library name.
    ```lisp
    (generate_all_cells_in_lib "your_library_name")
    ```
This will create or update the "ALL_CELLS" layout in the specified library.

---

# Cadence 摘要单元格生成脚本

本项目包含 Cadence SKILL 脚本，用于在指定库中自动生成一个名为 “ALL_CELLS” 的摘要单元格（summary cell）版图。该摘要单元格通过实例化库中其他符合条件的单元格，提供一个直观的视觉概览。

所有脚本均按照兼容 Cadence 6.1.6 版本的要求编写，并遵循严格的、经典的 Lisp 编码风格。

## 文件说明

- **`generate_summary_cell.lisp`**:
  此脚本筛选出符合条件的单元格，并将它们以紧凑的**矩阵/网格**格式排列在 “ALL_CELLS” 版图中。网格的尺寸经计算后尽可能接近正方形。

- **`generate_summary_cell_row.lisp`**:
  此脚本筛选逻辑相同，但将单元格排列在一个**水平单行**中。

- **`cadence_skill_preferences.md`**:
  一个 Markdown 文件，详细记录了本项目中所有 SKILL 脚本必须遵守的特定编码约定和风格限制，以确保兼容性和一致性。

- **`generate_summary_cell.prompt`**:
  用于生成 `generate_summary_cell.lisp` 脚本的详细提示或规范。它概述了核心需求、逻辑和技术约束。

## 核心逻辑

### 单元格筛选标准
一个名为 `X` 的单元格被视为“符合条件”并被包含在摘要中的充要条件是：在同一个库中同时存在另一个名为 `Xc`（即原名称后附加一个 “c”）的单元格。

### 如何使用
1.  将所需的脚本加载到 Cadence CIW（命令解释器窗口）中。
    ```lisp
    (load "generate_summary_cell.lisp")
    ```
2.  使用您的库名调用顶层函数。
    ```lisp
    (generate_all_cells_in_lib "your_library_name")
    ```
执行后，脚本将在指定的库中创建或更新 “ALL_CELLS” 版图。
