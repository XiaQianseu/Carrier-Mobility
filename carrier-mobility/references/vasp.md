# VASP 6.6+ 原生电子声子迁移率

## 目录和前提

- relax：原胞弛豫，得到 CONTCAR。采用目标材料的 POTCAR、收敛后的截断能和 k 网格；需要磁性或 SOC 时在所有兼容阶段保持一致。
- elph：超胞有限位移，生成 phelel_params.hdf5 和 CONTCAR_ELPH。
- mobility_N：用 CONTCAR_ELPH 作 POSCAR，计算原胞的迁移率。各输运网格可并行，使用同一个兼容的 phelel_params.hdf5。
- 软件须具备 VASP 电子声子功能和 HDF5 支持；验证实际二进制版本。以下为实测 VASP 6.6.1 路线。

## 1. 生成超胞和耦合

从优化后的原胞生成超胞。二维材料起步可用 3×3×1，三维材料例如 2×2×2 或按晶格长度选取，最终需收敛超胞。使用 ASE、phonopy 或可靠结构工具，核对元素排序与 POTCAR 一致。例如 ASE：

    from ase.io import read, write
    atoms = read("relax/CONTCAR", format="vasp")
    write("elph/POSCAR", atoms.repeat((3,3,1)), format="vasp", direct=True, sort=True)

sort=True 会重排元素，必须根据输出 POSCAR 重建 POTCAR 顺序。也可保持原先元素分组。注意超胞的 k 点密度应对应原胞密度，二维真空方向为 1。

MoS2 实际 elph 输入：

    ENCUT = 520
    PREC = Accurate
    EDIFF = 1E-8
    ISMEAR = 0
    SIGMA = 0.05
    LREAL = .FALSE.
    LWAVE = .FALSE.
    LCHARG = .FALSE.
    IBRION = 6
    NSW = 1
    ISIF = 2
    POTIM = 0.01
    ELPH_POT_GENERATE = .TRUE.

MoS2 3×3×1 超胞采用 Gamma 6×6×1 KPOINTS；原胞等效 18×18×1。ENCUT、POTIM、超胞和网格是起点，按体系验证。ELPH_POT_LATTICE 可显式指定正确原胞晶格；一般使用自动映射后检查 CONTCAR_ELPH。

在 elph 目录提交 VASP。结束检查：

    grep 'General timing' OUTCAR
    test -s phelel_params.hdf5
    test -s CONTCAR_ELPH

检查 phelel_params.hdf5 中力常数、原胞、超胞映射等数据，条件允许画声子谱。不要忽略明显不稳定声子。复算迁移率无需重复有限位移，前提是结构、赝势、泛函、磁性、SOC、相关数值设置和电声数据仍兼容。

## 2. 原胞输运

创建新目录，准备六个文件：

    cp ../elph/CONTCAR_ELPH POSCAR
    cp ../elph/POTCAR POTCAR
    ln -s ../elph/phelel_params.hdf5 .
    
另建 INCAR、KPOINTS 与 KPOINTS_ELPH。POTCAR 顺序须与 CONTCAR_ELPH 相同，必要时重新拼接。MoS2 实际输运 INCAR：

    ENCUT = 520
    PREC = Accurate
    EDIFF = 1E-8
    ISMEAR = 0
    SIGMA = 0.05
    LREAL = .FALSE.
    LWAVE = .FALSE.
    LCHARG = .FALSE.
    ELPH_MODE = TRANSPORT
    ELPH_SCATTERING_APPROX = SERTA
    ELPH_SELFEN_TEMPS = 300
    ELPH_SELFEN_CARRIER_DEN = 5E18
    ELPH_ISMEAR = -1
    ELPH_SIGMA = 0.04
    TRANSPORT_NEDOS = 501

MoS2 KPOINTS：

    Gamma
    0
    Gamma
    18 18 1
    0 0 0

KPOINTS_ELPH（示例 180 网格）：

    Gamma
    0
    Gamma
    180 180 1
    0 0 0

先从 60 或 120 网格试算，再测试 180、240、360，网格比例按实际倒格矢长度调整。参数 ELPH_ISMEAR=-1 为 Fermi–Dirac 化学势求解；0 为 Gaussian 方法。与电子声子散射的能量积分展宽不是同一参数，不能把 ELPH_SIGMA=0.04 直接称为 40 meV 散射展宽。需要研究散射能量守恒展宽时，根据版本检查 ELPH_SELFEN_DELTA 和积分方法（0 对应四面体积分，有限值使用 Lorentzian）。用官方文档确认当前版本。温度列表例如 100 200 300 400；浓度列表例如 5E18 -5E18，正为电子，负为空穴，单位 cm^-3。多浓度/温度会增加累计器及资源开销。

在输运目录运行 vasp_std；集群例子使用 Slurm 48 核配额、24 MPI ranks，仅可参考。先检查可用配额再选择并行；检查 OUTCAR 和 run.log。

## 3. 读取结果

    grep -A 9 'Transport for self-energy accumulator' OUTCAR
    grep 'General timing' OUTCAR

mob cm^2/(V.s) 为该累计器输出的标量迁移率。通过输入 ELPH_SELFEN_CARRIER_DEN 的符号和 OUTCAR 的化学势/累计器信息对应电子或空穴。mu eV 是化学势，不是迁移率。半导体中多数载流子占优时可解释为相应载流子迁移率。低净浓度、窄带隙和双极输运时必须检查实际电子/空穴密度及定义。

vaspout.h5 可提取完整输运张量（用 h5py/py4vasp 先检查实际数据路径）；各向异性材料报告面内 xx, yy, xy 和主轴，不单凭 OUTCAR 标量判断方向。保留计算中的 HDF5；若只上传 GitHub，省略可再生 HDF5 并记录复算方法。

MoS2 经验证 300 K、n2D=1e12、3×3×1 超胞，Fermi–Dirac 60/120/180/240/360 网格结果分别 254.33/223.54/209.54/200.39/208.02 cm²/(V·s)。240→360 变化 +3.8%，180 与 360 相差 0.73%，仍需按目标精度验证。Gaussian 60/120/180 为 241.09/215.13/203.21。勿把该收敛结论推广到其他材料。

官方：
- https://vasp.at/wiki/ELPH_POT_GENERATE
- https://vasp.at/wiki/CONTCAR_ELPH
- https://vasp.at/wiki/ELPH_SELFEN_CARRIER_DEN
- https://vasp.at/wiki/ELPH_ISMEAR
- https://vasp.at/wiki/ELPH_SELFEN_DELTA
- https://vasp.at/wiki/Transport_coefficients_including_electron-phonon_scattering
