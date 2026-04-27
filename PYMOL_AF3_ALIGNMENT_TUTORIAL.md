# PyMOL 手动对齐 AlphaFold 3 预测结构教程

这份教程教你在 PyMOL 里手动完成 `scripts/align_af3_to_3cg1.pml` 做的事情：

- 打开 AlphaFold 3 预测结构。
- 下载实验晶体结构 `3CG1`。
- 清理非蛋白部分。
- 选择可靠残基区间。
- 对齐两个结构并读取 RMSD。
- 调整显示效果，观察预测结构和实验结构的差异。

建议第一次学习时一行一行输入命令，不要直接运行 `.pml` 脚本。这样更容易理解每一步为什么让画面发生变化。

## 1. 打开 PyMOL

如果你在 Windows 上使用 PyMOL，而文件在 WSL 里，可以从这个路径找到当前项目：

```text
\\wsl.localhost\Ubuntu-24.04\home\yutongwang\project_2026\alphafold3\
```

要打开的 AlphaFold 3 预测结构文件是：

```text
fold_2026_04_25_21_19/fold_2026_04_25_21_19_model_0.cif
```

在 PyMOL 菜单中选择：

```text
File > Open
```

然后选中：

```text
fold_2026_04_25_21_19_model_0.cif
```

打开后，右侧对象列表里会出现一个结构对象。

如果它的名字比较长，可以在 PyMOL 命令行里把它改名为 `af3`：

```pymol
set_name fold_2026_04_25_21_19_model_0, af3
```

如果这条命令报错，说明对象实际名字不是 `fold_2026_04_25_21_19_model_0`。这时看右侧对象列表中的真实名字，把命令里的旧名字替换掉即可。

## 2. 下载实验结构 3CG1

在 PyMOL 底部命令行输入：

```pymol
fetch 3cg1, xtal, type=cif, async=0
```

含义：

- `3cg1` 是 PDB 结构编号。
- `xtal` 是下载后在 PyMOL 里的对象名。
- `type=cif` 表示下载 mmCIF 格式。
- `async=0` 表示等待下载完成后再继续。

现在右侧对象列表里应该有两个对象：

```text
af3
xtal
```

其中：

- `af3` 是 AlphaFold 3 预测结构。
- `xtal` 是实验晶体结构。

## 3. 清理非蛋白部分

为了只比较蛋白主体，先去掉水、离子和小分子等非蛋白成分：

```pymol
remove solvent
remove af3 and not polymer.protein
remove xtal and not polymer.protein
```

这三条命令的作用：

- `remove solvent` 去掉水分子。
- `remove af3 and not polymer.protein` 在 AF3 预测结构中只保留蛋白。
- `remove xtal and not polymer.protein` 在实验结构中只保留蛋白。

## 4. 选择用于对齐的核心区域

不要直接用全长结构对齐。这个例子里，AF3 的 N 端 1-25 位残基置信度较低，而且对应信号肽/N 端区域，所以更适合用稳定核心区域做对齐。

输入：

```pymol
select af3_core, af3 and chain A and resi 26-317 and name CA
select xtal_core, xtal and chain A and resi 32-323 and name CA
```

含义：

- `af3_core` 选择 AF3 结构中 A 链的 26-317 位残基。
- `xtal_core` 选择实验结构中 A 链的 32-323 位残基。
- `name CA` 表示只选择 alpha carbon，也就是蛋白主链的 CA 原子。

这里只选 CA 原子，是因为主链 CA 常用于比较两个蛋白整体折叠是否重合。

## 5. 执行结构对齐

输入：

```pymol
align af3_core, xtal_core, cycles=0
```

PyMOL 会在命令输出里打印对齐结果。重点看 `RMSD`。

粗略理解：

- `< 1 A`：两个结构非常接近。
- `1-2 A`：比较接近。
- `2-4 A`：有明显差异，但整体可能仍相似。
- `> 4 A`：差异较大，需要进一步检查结构域或局部区域。

这里的 `cycles=0` 表示不做离群点剔除，严格按照前面指定的残基范围对齐。

## 6. 调整显示效果

先隐藏所有显示：

```pymol
hide everything
```

显示两个结构的 cartoon：

```pymol
show cartoon, af3 or xtal
```

给两个结构上色：

```pymol
color cyan, af3
color gray70, xtal
```

现在：

- 青色是 AlphaFold 3 预测结构。
- 灰色是实验晶体结构。

把 AF3 的 N 端 1-25 位残基标成橙色，并显示为 sticks：

```pymol
color orange, af3 and chain A and resi 1-25
show sticks, af3 and chain A and resi 1-25
```

这段橙色区域是预测结构里需要特别留意的 N 端区域。

让 AF3 cartoon 稍微透明，方便比较两个结构：

```pymol
set cartoon_transparency, 0.35, af3
```

缩放到两个结构：

```pymol
zoom af3 or xtal
```

## 7. 可选：显示用于对齐的 CA 原子

如果你想看到刚才到底用了哪些原子做对齐，可以输入：

```pymol
show spheres, af3_core or xtal_core
set sphere_scale, 0.18, af3_core or xtal_core
```

这些小球就是参与对齐的 CA 原子。

## 8. 一键运行现成脚本

手动练习熟悉之后，可以直接让 PyMOL 执行现成脚本。

如果在 Linux/WSL 里的 PyMOL 中运行：

```pymol
run /home/yutongwang/project_2026/alphafold3/scripts/align_af3_to_3cg1.pml
```

如果在 Windows PyMOL 中运行，路径可以写成：

```pymol
run \\wsl.localhost\Ubuntu-24.04\home\yutongwang\project_2026\alphafold3\scripts\align_af3_to_3cg1.pml
```

## 9. 你需要掌握的核心思路

PyMOL 里做结构比较，通常就是这几步：

```text
加载预测结构
加载实验结构
清理不想比较的部分
选择可靠残基区间
align 对齐并查看 RMSD
调整显示方式观察差异
```

对应的核心命令是：

```pymol
load ...
fetch ...
remove ...
select ...
align ...
show ...
color ...
zoom ...
```

如果你能理解这些命令，就已经掌握了用 PyMOL 做 AF3 预测结构和实验结构比较的基本方法。

