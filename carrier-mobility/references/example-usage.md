# 独立算例和脚本使用

本 Skill 内的 assets 保存实际完成的 MoS2 输入和精选输出。原仓库的兄弟目录保留更完整的算例与 POTCAR。任何新材料计算均应在独立目录重建输入，避免覆盖实际参考结果。

| 路径 | 输入与输出的用途 |
|---|---|
| assets/vasp/relax | 结构优化 INCAR、POSCAR、KPOINTS、CONTCAR 和 OUTCAR |
| assets/vasp/elph | 超胞 INCAR、POSCAR、KPOINTS；CONTCAR_ELPH、DYNMAT 和原始 OUTCAR 末段 |
| assets/vasp/fd180、fd360 | 典型输运输入、完整 OUTCAR、result.txt |
| assets/vasp/POTCAR-reference.txt | 实际赝势 TITEL 与 SHA256，原 POTCAR 保留于兄弟算例 |
| assets/vasp/mobility_summary.csv | 60–360 网格迁移率实际汇总 |
| assets/qe-epw/phonons | SCF、DFPT 输入、完成日志及动力学矩阵 |
| assets/qe-epw/coarse | SCF、NSCF、Wannier、粗网格耦合输入、输出及 Wannier 能带 |
| assets/qe-epw/n12 | 1e12 cm^-2 的 EPW 输运输入、完整 epw.out、电导输出 |
| assets/qe-epw/spectrum | 声子谱输入、输出及谱数据 |
| assets/qe-epw/Mo.UPF、S.UPF | QE MoS2 示例使用的赝势 |
| assets/qe-epw/mobility_summary.csv | 三组浓度实际电子和空穴密度与迁移率 |

## 正确用法

1. 在工作目录构建项目，将对应 assets 中的实际输入作为模板，切勿把示例 OUTCAR、epw.out 等旧输出当作新材料的计算结果。填入真实结构、POTCAR/UPF、参数、前一步所需数据。VASP 的 POTCAR 需要匹配该材料，QE 的示例 Mo.UPF/S.UPF 仅适用于相同元素和适当的物理设置。
2. 根据 vasp.md 或 qe-epw.md 准备各阶段，修改实际输入的 prefix、温度、浓度、k/q 网格和其他材料相关参数。
3. 在已加载相应软件且有计算资源的环境中，可调用 scripts 下的 Bash 运行助手。Slurm 环境将命令写入本地集群的 sbatch 脚本；助手不自动提交任务。可设置 MPIEXEC、RANKS、POOLS、EPW_POOLS、VASP_EXE、PW_EXE、PH_EXE、EPW_EXE，QE 的 PREFIX 必须与各输入一致。

VASP：

    RANKS=24 bash /path/to/carrier-mobility/scripts/run-vasp.sh relax /path/to/project
    RANKS=48 bash /path/to/carrier-mobility/scripts/run-vasp.sh elph /path/to/project
    # 将 elph/CONTCAR_ELPH 和合适的 POTCAR 放进 fd180 目录，准备其他输入文件。
    RANKS=24 bash /path/to/carrier-mobility/scripts/run-vasp.sh transport /path/to/project fd180

QE + EPW：

    PREFIX=mos RANKS=48 POOLS=6 bash /path/to/carrier-mobility/scripts/run-qe-epw.sh phonons /path/to/project
    PREFIX=mos RANKS=24 POOLS=12 bash /path/to/carrier-mobility/scripts/run-qe-epw.sh nscf /path/to/project
    PREFIX=mos RANKS=24 EPW_POOLS=24 bash /path/to/carrier-mobility/scripts/run-qe-epw.sh wannier /path/to/project
    PREFIX=mos RANKS=24 EPW_POOLS=24 bash /path/to/carrier-mobility/scripts/run-qe-epw.sh epc /path/to/project
    PREFIX=mos RANKS=24 EPW_POOLS=24 bash /path/to/carrier-mobility/scripts/run-qe-epw.sh transport /path/to/project n12

phonons 与 NSCF 可以独立运行；Wannier 需要 NSCF；epc 需要 Wannier 和 DFPT。助手依据实测 QE 7.2 / EPW 5.7 的文件布局整理 dvscf，其他版本需要根据实际布局调整。已有历史输出时可以用新运行目录、归档旧结果或按参考流程手动复算。

最后对照 assets 的历史结果，检查新计算的完成标志、实际浓度、迁移率定义与收敛。参考输出用于判断数据格式和成功标志，不用于强制新材料的物理结果。
