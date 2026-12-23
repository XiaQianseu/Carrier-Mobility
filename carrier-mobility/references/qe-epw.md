# Quantum ESPRESSO + EPW

## 目录及准备

实测 QE 7.2 / EPW 5.7 / Wannier90 3.1.0。确认 pw.x、ph.x、q2r.x、matdyn.x、epw.x 的版本、MPI 兼容和赝势路径。新材料使用匹配泛函的赝势；确认是否使用 SOC、半芯态以及合适的 ecutwfc/ecutrho。QE 下用自身赝势优化原胞；二维材料保持真空方向。

算例目录结构：

    MoS2_QE72_EPW/
      Mo.UPF  S.UPF
      ph.sh  ns.sh  epc.sh  mobility.sh  spectrum.sh
      phonons/scf.in  phonons/ph.in
      coarse/scf.in  coarse/nscf.in  coarse/wann.in  coarse/epc.in
      n10/epw.in  n11/epw.in  n12/epw.in
      spectrum/q2r.in  spectrum/matdyn.in

新目录用自己的 prefix 与赝势、元素质量、原胞、电子数、能带数和轨道投影。保持同一 prefix、晶胞/坐标和粗网格在各阶段一致，注意 ./outdir 相对于运行目录。

## 01 SCF 和 DFPT

在 phonons 目录先计算 SCF，再计算声子及势导数。MoS2 的 SCF 示例：

    &control
     calculation='scf',prefix='mos',outdir='./',pseudo_dir='../',
     tstress=.true.,tprnfor=.true.
    /
    &system
     ibrav=4,A=3.18147628136803,C=20.0,nat=3,ntyp=2,
     ecutwfc=85,ecutrho=340,occupations='fixed'
    /
    &electrons
     conv_thr=1.0d-11,mixing_beta=0.45
    /
    ATOMIC_SPECIES
    Mo 95.95 Mo.UPF
    S 32.06 S.UPF
    ATOMIC_POSITIONS crystal
    Mo 0 0 0
    S 0.33333333333333 0.66666666666667 0.0780533039336241
    S 0.33333333333333 0.66666666666667 -0.0780533039336241
    K_POINTS automatic
    12 12 1 0 0 0

对低对称结构可用 ibrav=0 和 CELL_PARAMETERS angstrom，更换 nat、ntyp 和原子列表。只在能带有隙时直接用 occupations='fixed'；金属/半金属应测试合适的 smearing 与占据。

ph.in：

    MoS2 DFPT
    &inputph
     prefix='mos',outdir='./',tr2_ph=1.0d-12,ldisp=.true.,
     nq1=6,nq2=6,nq3=1,epsil=.false.,fildyn='mos.dyn',fildvscf='dvscf'
    /

    mpirun -np 48 pw.x -nk 6 -in scf.in > scf.out 2>&1
    mpirun -np 48 ph.x -nk 6 -in ph.in > ph.out 2>&1

以计算节点实际资源决定 MPI。检查 scf 收敛及 ph.out 的 JOB DONE、不可约 q 点及对应的 mos.dyn*。极性材料需根据维度、软件版本和所选长程修正处理 Born 有效电荷及介电数据，MoS2 示例 epsil=false 仅是基准设置。声子不稳定时检查优化、真空、q 网格、收敛和 ASR。

可另建 spectrum 目录用 q2r.x + matdyn.x 从 mos.dyn* 生成声子谱，按结构对称性设计 q 路径，检查声学支与虚频。

## 02 NSCF 的粗 k 网格

在 coarse 目录以相同原胞 SCF，再做 NSCF。原算例粗 k=12×12×1、粗 q=6×6×1，精细网格 360×360×1。粗 k/q 网格需彼此相容；各方向的粗 k 取粗 q 的整数倍作为起始选项。检查 EPW 对完整均匀 k 网格和 wavefunction 的要求。

从 SCF 输入复制结构与赝势设置，修改 calculation='nscf'、nbnd（覆盖目标能量窗口）、nosym=.true.、noinv=.true.（按 EPW 的完整网格需要），使用全均匀 crystal k 点列表，避免自动不可约网格。示例网格坐标 (i/Nx,j/Ny,k/Nz)，索引从 0 开始，权重为 1/(Nx Ny Nz)，与 EPW 的 nk1,nk2,nk3 一致。以算例的 coarse/nscf.in 为可核查模板。

    mpirun -np 24 pw.x -nk 12 -in scf.in > scf.out 2>&1
    mpirun -np 24 pw.x -nk 12 -in nscf.in > nscf.out 2>&1

保留同目录内 QE 波函数和 mos.save 供后续 Wannier、电子声子计算使用。实际峰值内存与 k pools 取决于能带和系统大小。

## 03 Wannier 化

从目标材料能带确定参与输运的轨道成分、数目、能量窗口和排除能带。MoS2 使用 Mo:d、S:p 共 11 个轨道，排除最底部 2 条带；该选择不能直接套用其他元素/赝势。检查冻结窗口包含目标带边及散射可达的邻近能带；用 Wannier 插值与 DFT 能带对比，尤其带边位置、谷、带隙、有效质量和速度。

实测 coarse/wann.in 的核心参数（其他如 bands_plot 路径与能量窗口按目标修改）：

    MoS2 non-SOC PBE
    &inputepw
     prefix='mos',outdir='./',amass(1)=95.95,amass(2)=32.06,
     elph=.false.,epbwrite=.false.,epbread=.false.,
     epwwrite=.true.,epwread=.false.,wannierize=.true.,
     nbndsub=11,num_iter=600,
     bands_skipped='exclude_bands = 1:2'
     proj(1)='Mo:d'
     proj(2)='S:p'
     dis_win_max=6.0,dis_froz_min=-9.0,dis_froz_max=2.6,
     dvscf_dir='../phonons/save',filukk='./mos.ukk'
     asr_typ='crystal'
     nk1=12,nk2=12,nk3=1,nq1=6,nq2=6,nq3=1
     nkf1=360,nkf2=360,nkf3=1,nqf1=360,nqf2=360,nqf3=1
    /

    mpirun -np 24 epw.x -npool 24 -in wann.in > wann.out 2>&1

确认 wann.out 正常结束、mos.ukk 存在、收敛与插值质量。原输入另有 wdata 的能带路径（G–M–K–G）和 write_hr；实际路径应按结构修改。

## 04 构造粗网格电子声子耦合

DFPT 完成后按实际不可约 q 点数整理 phonons/save。以下为此版本的原算例规则（推荐优先使用该版本 EPW 附带的 pp.py，输出格式必须与 EPW 匹配）：

    cd phonons
    mkdir save
    cp -r _ph0/mos.phsave save/
    for i in $(seq 1 $(awk 'NR==2{print $1}' mos.dyn0)); do
      cp mos.dyn$i save/mos.dyn_q$i
      d=_ph0
      if test $i -gt 1; then d=_ph0/mos.q_$i; fi
      test -s "$d/mos.dvscf1" || exit 1
      cp "$d/mos.dvscf1" "save/mos.dvscf_q$i"
    done

不同 QE 版本、并行配置或自旋计算可能改变文件名；根据 QE 实际文件布局核对。不要在已存在 save 的旧任务里盲目重建。

复制 wann.in 得 epc.in，保持同一 Wannier 参数和粗网格，改：

    elph=.true.,epwwrite=.true.,epwread=.false.,wannierize=.false.,
    nkf1=24,nkf2=24,nkf3=1,nqf1=24,nqf2=24,nqf3=1
    efermi_read=.true.,fermi_energy=-0.7505367,fsthick=1.3,

fermi_energy 为 MoS2 的参考能量（eV），必须依据实际计算得到的带边/费米能级重设。此步在 coarse 中运行：

    mpirun -np 24 epw.x -npool 24 -in epc.in > epc.out 2>&1

查 Total program execution。确保 crystal.fmt、epwdata.fmt、vmedata.fmt、mos.epmatwp、mos.ukk 均非空。它们供输运复用。

## 05 输运

新建 n12（或其他条件目录），从 coarse 链接这五个文件：

    for f in crystal.fmt epwdata.fmt vmedata.fmt mos.epmatwp mos.ukk; do
      test -s "../coarse/$f" || exit 1
      ln -s "../coarse/$f" .
    done

epw.in 从 epc.in 派生，保持前面完全相容的 prefix、投影、粗网格和电子声子数据，修改参数：

    elph=.true.,epwwrite=.false.,epwread=.true.,wannierize=.false.,
    nkf1=360,nkf2=360,nkf3=1,nqf1=360,nqf2=360,nqf3=1
    efermi_read=.true.,fermi_energy=-0.7505367,fsthick=1.3,
    scattering=.true.,scattering_serta=.true.,int_mob=.true.,carrier=.true.,
    ncarrier=5.0d18,temps=300,degaussw=0.005,mp_mesh_k=.true.,

ncarrier 在此 EPW 版本以 cm^-3 输入，采用 20 Å 高度时 5e18 对应 1e12 cm^-2。int_mob 与 carrier 启用时分别求电子与空穴的准费米能级，输出两类结果；核对版本和实际浓度。degaussw=0.005 eV 是实测 5 meV 散射展宽，须收敛。fsthick 控制参考费米能量附近的态筛选；过宽会计算大量 q 点、过窄会漏散射通道。若分别算电子或空穴，可以考虑适应带边的参考能量和窗口，但必须检查目标浓度、散射可达态、结果与更宽窗口的一致性。

    mpirun -np 24 epw.x -npool 24 -in epw.in > epw.out 2>&1
    grep -A 6 'Elec density' epw.out
    grep -A 6 'Hole density' epw.out

确认完成日志、实际浓度、迁移率和方向。EPW 可能按主值大小排序，打印的 x/y/z 标签未必对应实际晶向。二维体系不采用三维 avg（会受真空方向零分量影响），检查 mos_elcond_e / mos_elcond_h 和实际晶轴张量。坐标转换见 validation.md。保持真实运行结果，不手工用目标浓度修正未知问题。

MoS2 360×360、300 K 浓度 1e10/1e11/1e12 cm^-2 的电子迁移率为 226.291/226.041/223.572，空穴为 20.770/20.7676/20.743 cm²/(V·s)。约 11 小时，此次全部 129600 q 点参与。VASP 的 360 网格为 208.015，约 1h47m；用时依赖参数、态筛选、并行等，不能类推所有体系。

EPW 文档：https://docs.epw-code.org/doc/Inputs.html
QE 文档：https://www.quantum-espresso.org/Doc/
