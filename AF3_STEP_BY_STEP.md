# AlphaFold 3 从零开始使用指南

这份说明面向第一次使用 AlphaFold 3 的蛋白质研究人员。当前目录是一个工作区，不是 AlphaFold 3 源码目录；后续建议把官方源码放在 `source/`，把输入放在 `inputs/`，把输出放在 `outputs/`。模型权重和数据库不要放进本目录，因为数据库很大，会让 Docker 构建和备份非常慢。

官方资料：

- AlphaFold 3 GitHub: https://github.com/google-deepmind/alphafold3
- 安装说明: https://github.com/google-deepmind/alphafold3/blob/main/docs/installation.md
- 输入 JSON 格式: https://github.com/google-deepmind/alphafold3/blob/main/docs/input.md
- 输出文件说明: https://github.com/google-deepmind/alphafold3/blob/main/docs/output.md

## 0. 你需要先确认的资源

完整本地运行 AlphaFold 3 通常需要：

- Linux 系统。
- NVIDIA GPU。官方文档建议 Compute Capability 8.0 或更高；A100/H100 这类 80 GB GPU 可处理更大的体系。
- 至少 64 GB RAM，长序列或复合物建议更多。
- 数据库磁盘空间：下载约 252 GB，解压后约 630 GB；官方建议准备接近 1 TB 空间并优先使用 SSD。
- Docker + NVIDIA Container Toolkit，或者在 HPC 上用管理员提供的容器/模块。
- AlphaFold 3 model parameters。权重需要从 Google DeepMind 申请，不能从第三方随意下载。

我刚才在这个环境中没有看到 `docker` 或 `nvidia-smi`，所以这台机器当前可能还不能直接跑完整推理；也可能是当前 shell 没加载 GPU/Docker 环境。

## 1. 推荐目录结构

建议最终整理成这样：

```text
/home/yutongwang/project_2026/alphafold3/
  AF3_STEP_BY_STEP.md
  inputs/
    my_protein.json
    2pv7_test.json
  outputs/
  scripts/
    check_environment.sh
    run_af3_docker.sh
  source/
    ... official google-deepmind/alphafold3 repository ...

/path/outside/this/repo/af3_models/
  af3.bin.zst or extracted model files

/path/outside/this/repo/public_databases/
  bfd-first_non_consensus_sequences.fasta
  mgy_clusters_2022_05.fa
  mmcif_files/
  pdb_seqres_2022_09_28.fasta
  uniprot_all_2021_04.fa
  uniref90_2022_05.fa
  nt_rna_2023_02_23_clust_seq_id_90_cov_80_rep_seq.fasta
  rfam_14_9_clust_seq_id_90_cov_80_rep_seq.fasta
  rnacentral_active_seq_id_90_cov_80_linclust.fasta
```

模型权重目录和数据库目录应放在项目目录之外，例如 `/data/alphafold3/models` 和 `/data/alphafold3/public_databases`。

## 2. 获取官方源码

在本目录执行：

```bash
git clone https://github.com/google-deepmind/alphafold3.git source
```

之后源码路径就是：

```bash
cd /home/yutongwang/project_2026/alphafold3/source
```

如果你希望我直接帮你克隆，需要允许网络访问。

## 3. 获取模型权重

AlphaFold 3 的模型参数需要从 Google DeepMind 官方申请。申请通过后，把模型参数放到一个独立目录，例如：

```bash
mkdir -p /data/alphafold3/models
```

后续运行脚本中把这个路径填到：

```bash
MODEL_DIR=/data/alphafold3/models
```

注意：权重只能按官方条款使用，不能使用来源不明的权重。

## 4. 下载遗传数据库

官方仓库提供 `fetch_databases.sh`。源码下载后运行：

```bash
cd /home/yutongwang/project_2026/alphafold3/source
./fetch_databases.sh /data/alphafold3/public_databases
```

这个步骤会下载并解压多个数据库，耗时和网络/磁盘速度有关。建议在 `tmux` 或 `screen` 中运行，避免 SSH 断开导致任务中断。

## 5. 构建 Docker 镜像

在源码目录中运行：

```bash
cd /home/yutongwang/project_2026/alphafold3/source
docker build -t alphafold3 -f docker/Dockerfile .
```

如果遇到 file descriptor 相关错误，可改用：

```bash
docker build --ulimit nofile=65535:65535 -t alphafold3 -f docker/Dockerfile .
```

## 6. 准备输入 JSON

最简单的单条蛋白输入如下。把 `sequence` 替换成你的氨基酸序列，只保留 20 种标准氨基酸单字母代码，通常不要包含空格、换行、数字或 FASTA 的 `>` 标题行。

```json
{
  "name": "my_protein",
  "sequences": [
    {
      "protein": {
        "id": "A",
        "sequence": "MSEQUENCEHERE"
      }
    }
  ],
  "modelSeeds": [1],
  "dialect": "alphafold3",
  "version": 1
}
```

如果是同源二聚体，常见写法是一个 protein 实体对应两个链 ID：

```json
{
  "name": "my_homodimer",
  "sequences": [
    {
      "protein": {
        "id": ["A", "B"],
        "sequence": "MSEQUENCEHERE"
      }
    }
  ],
  "modelSeeds": [1],
  "dialect": "alphafold3",
  "version": 1
}
```

如果是异源复合物，就在 `sequences` 列表中放多个 protein 实体，每个实体一个链 ID 和自己的序列。

## 7. 运行预测

编辑 `scripts/run_af3_docker.sh`，把这三个变量改成你的真实路径：

```bash
MODEL_DIR=/path/to/af3_models
DB_DIR=/path/to/public_databases
JSON_PATH=/home/yutongwang/project_2026/alphafold3/inputs/my_protein.json
```

然后运行：

```bash
bash scripts/check_environment.sh
bash scripts/run_af3_docker.sh
```

AlphaFold 3 的运行分两部分：

- `--run_data_pipeline=true`：CPU 阶段，做 MSA 和模板搜索，耗时较长。
- `--run_inference=true`：GPU 阶段，生成结构模型。

第一次完整运行通常两个阶段都开。以后如果已经生成过数据管线结果，可以视情况只跑推理，但初学阶段先不要拆开。

## 8. 看输出结果

输出会写到 `outputs/<job_name>/`。重点看：

- `*_model.cif` 或每个 seed/sample 目录下的 `.cif`：预测结构。
- `*_summary_confidences.json`：整体置信度、排名相关分数。
- `*_confidences.json`：更详细的残基/原子级置信度。
- `*_ranking_scores.csv`：不同 seed/sample 的排名分数。

结构可用 ChimeraX、PyMOL、UCSF Chimera、VMD 等打开 `.cif` 文件。

解读时建议重点关注：

- pLDDT：局部结构置信度。低 pLDDT 区域通常代表柔性、无序或预测不确定。
- PAE：结构域之间或链间相对位置的误差估计。复合物界面和多结构域排列尤其要看 PAE。
- ranking score：AlphaFold 3 给出的候选模型排序指标，不等同于实验验证。

## 9. 常见输入场景

单蛋白：

- 一个 `protein`，`id` 为 `"A"`。

同源多聚体：

- 一个 `protein`，`id` 为 `["A", "B"]` 或更多链 ID。

异源复合物：

- 多个 `protein` 条目，例如 A 链和 B 链分别写。

蛋白-小分子：

- 加一个 `ligand` 条目。简单常见配体可用 CCD code；自定义小分子可用 SMILES，但涉及共价连接时需要更谨慎，通常要用 CCD mmCIF。

蛋白-DNA/RNA：

- 在 `sequences` 中加入 `dna` 或 `rna` 条目。

## 10. 下一步我需要你的信息

要带你完成第一次真实预测，请给我：

- 你的蛋白序列，FASTA 或纯氨基酸序列都可以。
- 是单体、同源多聚体、异源复合物，还是蛋白-配体/核酸复合物。
- 你是否已经有 AlphaFold 3 model parameters。
- 你是否已经有数据库目录。
- 你准备在本机、服务器/HPC，还是云 GPU 上运行。

