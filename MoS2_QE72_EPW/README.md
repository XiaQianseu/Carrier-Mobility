# 单层 1H-MoS₂ 的 QE + EPW 迁移率算例

软件：Quantum ESPRESSO 7.2、EPW 5.7、Wannier90 3.1.0。
原始目录：/data/home/qc119/workspace/xiaqian_AI/MoS2_QE72_EPW

本算例使用 VASP 优化的原胞（无 SOC，PBE），QE 下未重新优化，硫原子残余力约 0.29 eV/Å。此为软件对照测试。

## 计算步骤

| 顺序 | 文件夹 | 输入文件 | 原始提交脚本 | 主要输出 |
|---|---|---|---|---|
| 01 | phonons | scf.in, ph.in | ph.sh | scf.out, ph.out, mos.dyn*, save/ |
| 02 | coarse | scf.in, nscf.in | ns.sh | scf.out, nscf.out |
| 03 | coarse | wann.in | coarse/wann.sh | wann.out, mos.ukk, mos.chk, mos_hr.dat, mos_band.dat |
| 04 | coarse | epc.in | epc.sh | epc.out, crystal.fmt, epwdata.fmt, vmedata.fmt, mos.epmatwp, mos.ukk |
| 05 | n10 / n11 / n12 | epw.in | mobility.sh n10 / n11 / n12 | epw.out, mos_elcond_e, mos_elcond_h |
| 补充 | spectrum | q2r.in, matdyn.in | spectrum.sh | mos.fc, mos.freq, matdyn.modes |

Mo.UPF 和 S.UPF 是实际计算使用的赝势。原始目录名及相对路径保留。

## 最后一步复算

coarse 中原先生成五个 EPW 重启文件（crystal.fmt、epwdata.fmt、vmedata.fmt、mos.epmatwp、mos.ukk）。为便于 GitHub 归档，这些大型或可再生中间文件已省略。需先按 01–04 步重算或从原集群复制这些文件；上传到 Linux 后，原始 mobility.sh 自动建立软链接。例如在根目录运行 sbatch mobility.sh n12。先检查提交脚本中的分区、预约和 QE 环境路径。为保护历史输出，可复制 epw.in 到新的输运目录再运行 mobility.sh。

GitHub 精简归档保留赝势、SCF/DFPT/NSCF/Wannier/EPW 的原始输入与主要文本输出、动力学矩阵、声子谱、输运结果及提交脚本。省略 phonons/save/、_ph0、波函数、重启矩阵、散射率及 q 点筛选中间文件。从头复算时使用新目录与原始输入，原 epc.sh 会在 DFPT 完成后创建 phonons/save 并准备势导数文件。

## 已完成结果

300 K，SERTA，360×360×1 精细 k/q 网格，5 meV 散射展宽，真空方向晶胞高度 20 Å。二维面内迁移率取两个非零主值，而非 EPW 输出的三维 avg。

| 目标电子/空穴面浓度 cm^-2 | 电子迁移率 cm²/(V·s) | 空穴迁移率 cm²/(V·s) |
|---|---:|---:|
| 1e10 | 226.291 | 20.770 |
| 1e11 | 226.041 | 20.7676 |
| 1e12 | 223.572 | 20.743 |

同样 1e12 cm^-2 条件的 VASP 6.6.1 结果为 208.015 cm²/(V·s)。参考 Poncé et al. (2023), https://arxiv.org/pdf/2207.10190。

