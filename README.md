# First-principles carrier mobility | 第一性原理载流子迁移率

基于 VASP 6.6.1 和 Quantum ESPRESSO 7.2 + EPW 5.7 的声子限制电子、空穴迁移率计算示例，以及可供 AI 读取并应用于其他晶体材料的计算 Skill。以单层 1H-MoS₂ 为实际验证体系。

## 目录

| 路径 | 内容 |
|---|---|
| [carrier-mobility/](carrier-mobility/) | 面向 AI 的可移植 Skill，含具体流程、输入模板、真实参考输出、运行脚本及判据 |
| [MoS2_VASP_6.6.1/](MoS2_VASP_6.6.1/) | VASP 结构优化、电子声子耦合、60–360 网格输运结果 |
| [MoS2_QE72_EPW/](MoS2_QE72_EPW/) | QE/EPW 声子、Wannier 插值、电子声子耦合及不同浓度的输运结果 |

## 给 AI 使用

将结构文件（POSCAR、CIF 等）和计算条件交给 AI，并要求读取 [carrier-mobility/SKILL.md](carrier-mobility/SKILL.md)。该文件会引导 AI 选择软件、准备对应输入、检查计算环境、分步运行、验证收敛及提取迁移率。

示例指令：

> 读取 carrier-mobility/SKILL.md，用 VASP 6.6.1 计算这个二维半导体在 300 K、电子面浓度 10¹² cm⁻² 下的声子限制电子迁移率，并检查网格收敛性。

Skill 中的运行脚本适用于已经加载相应软件且取得计算资源的环境。集群分区、MPI 进程数、赝势和新材料自己的结构、能量窗口、网格及电子声子参数需要根据实际情况确定。

## 计算流程

**VASP**（已优化结构可直接进入电子声子耦合步骤）

1. 优化原胞结构。
2. 在超胞中计算电子声子势及力常数（生成 phelel_params.hdf5、CONTCAR_ELPH）。
3. 在原胞中计算输运系数及迁移率，使用 KPOINTS_ELPH 进行网格收敛测试。

[VASP 详细步骤](carrier-mobility/references/vasp.md) · [VASP 实际算例](MoS2_VASP_6.6.1/README.md)

**QE + EPW**

1. SCF 与 DFPT 声子计算。
2. NSCF 电子结构计算。
3. Wannier 化及能带插值验证。
4. 粗网格电子声子耦合及插值数据生成。
5. 精细网格迁移率计算。

[QE + EPW 详细步骤](carrier-mobility/references/qe-epw.md) · [QE 实际算例](MoS2_QE72_EPW/README.md)

## MoS₂ 基准结果

300 K，PBE，无 SOC，SERTA；迁移率单位为 cm²/(V·s)。VASP 电子面浓度为 10¹² cm⁻²。

| 输运网格 | VASP（Fermi–Dirac） | VASP（Gaussian） |
|---|---:|---:|
| 60×60×1 | 254.33 | 241.09 |
| 120×120×1 | 223.54 | 215.13 |
| 180×180×1 | 209.54 | 203.21 |
| 240×240×1 | 200.39 | — |
| 360×360×1 | 208.02 | — |

![MoS₂ mobility convergence](MoS2_VASP_6.6.1/MoS2_mobility_convergence.png)

QE + EPW 结果（360×360×1）：

| 载流子面浓度 (cm⁻²) | 电子迁移率 | 空穴迁移率 |
|---|---:|---:|
| 10¹⁰ | 226.291 | 20.770 |
| 10¹¹ | 226.041 | 20.768 |
| 10¹² | 223.572 | 20.743 |

相同浓度和精细网格下，VASP 与 QE 的电子迁移率相差约 7.5%。QE 测试直接采用 VASP 优化结构，尚有残余力；这些结果用于流程验证。正式研究应进一步验证结构优化、声子、超胞或粗网格、输运网格和长程电子声子耦合修正。不同材料应独立测试收敛性。

## 数据与复现

保留了原始计算输入、主要文本结果及脚本。为减小仓库体积，省略了 VASP 的 phelel_params.hdf5、vaspout.h5 及 QE/EPW 的波函数、DFPT 势导数、粗网格耦合重启数据等大型可再生文件。复算需要按流程先生成这些文件，或从已有相同计算复制它们。

运行前请安装具有相应功能的 VASP 或 QE/EPW，并准备适用赝势。POTCAR 保留于 VASP 示例目录，公开分发须符合 VASP 赝势许可。

[物理与收敛检查](carrier-mobility/references/validation.md) · [复现及运行脚本说明](carrier-mobility/references/example-usage.md)

## 参考文献与文档

- Poncé et al., *Long-range electrostatic contribution to electron-phonon couplings and mobilities of two-dimensional and bulk materials* (2023), [arXiv:2207.10190](https://arxiv.org/pdf/2207.10190), Tables II–III.
- [VASP Wiki — Transport coefficients including electron-phonon scattering](https://vasp.at/wiki/Transport_coefficients_including_electron-phonon_scattering)
- [EPW input documentation](https://docs.epw-code.org/doc/Inputs.html)
