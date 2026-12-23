# 单层 1H-MoS₂ 载流子迁移率算例（VASP 6.6.1）

原始计算目录：/data/home/qc119/workspace/xiaqian_AI/MoS2_1H_mobility_661

## 计算顺序

1. relax：优化原胞，使用 CONTCAR 作为后续结构。已有优化结构可直接进入下一步。
2. elph：3×3×1 超胞电子声子耦合计算。输入 INCAR、POSCAR、POTCAR、KPOINTS，关键输出 phelel_params.hdf5 和 CONTCAR_ELPH。根目录 make_supercell.py 为生成超胞的原脚本。
3. fd60、fd120、fd180、fd240、fd360：原胞输运计算，Fermi–Dirac 化学势求解（ELPH_ISMEAR = -1）。transport、transport120、transport180 为 Gaussian 方法的对照计算（ELPH_ISMEAR = 0）。

输运步骤的 POSCAR、POTCAR、INCAR、KPOINTS、KPOINTS_ELPH 均为实际使用的原始文件。各组共享 elph/phelel_params.hdf5。为了便于 GitHub 归档，已省略该大文件。请先在 elph 中重新运行 VASP 生成它，或从原集群计算目录复制它，再在根目录执行：

    bash prepare_links.sh

然后进入目标输运目录，根据集群环境检查原始 run.sh 的分区、预约和 VASP 环境路径，再提交任务。pilot.sh 是原来的 elph + transport 联合提交脚本，保留供参考。已有耦合数据时无需重新执行 pilot.sh。POTCAR 已按要求保留，公开发布前请确认 VASP 赝势许可是否允许公开分发。

查结果：grep -A 3 'mob cm' OUTCAR，或查看 result.txt（有该文件的目录）。vaspout.h5 保存对应的张量和结构化输出，已从精简归档省略，复算时将重新生成。mesh_report.py 为原始提取脚本。

## 实际结果（cm²/(V·s)）

温度 300 K，电子面浓度 1e12 cm^-2，SERTA。

| 网格 | Fermi–Dirac | Gaussian |
|---|---:|---:|
| 60×60×1 | 254.33 | 241.09 |
| 120×120×1 | 223.54 | 215.13 |
| 180×180×1 | 209.54 | 203.21 |
| 240×240×1 | 200.39 | — |
| 360×360×1 | 208.02 | — |

文献对比图：MoS2_mobility_convergence.png / .pdf。
参考文献：Poncé et al. (2023), Long-range electrostatic contribution to electron-phonon couplings and mobilities of two-dimensional and bulk materials, Tables II–III. https://arxiv.org/pdf/2207.10190
文献使用 1e10 cm^-2。其 SERTA 无长程修正、偶极修正、含四极矩修正外推分别为 178.18、158.52、117.20 cm²/(V·s)。

GitHub 精简归档仅保存原始输入、POTCAR、主要 OUTCAR、结构和结果摘要、运行脚本及图像。空 WAVECAR/CHG、phelel_params.hdf5、vaspcheckfd.h5、vaspout.h5、vasprun.xml 及冗余日志均可重算生成或从原始集群目录取得。

