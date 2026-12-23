---
name: carrier-mobility
description: Calculate phonon-limited electron and hole mobility of crystalline materials using VASP 6.6+ or Quantum ESPRESSO and EPW. Use for DFT electron-phonon coupling, transport, convergence, mobility tensors, carrier density conversion, and reproducing or adapting the validated monolayer MoS2 examples.
---

# First-principles carrier mobility

从用户给定的结构出发，计算指定温度、载流子类型和浓度下的声子限制漂移迁移率。根据现有软件、赝势和用户需求选择 VASP 或 QE/EPW，保留实际输入、提交脚本、结果与收敛证据。

## 选择方法

- VASP 6.6.1：优先用于已有 VASP 环境中的常规半导体筛选。读取 [VASP 操作流程](references/vasp.md)。
- QE 7.2 + EPW 5.7：适合 Wannier 插值、独立交叉验证、研究电子声子散射。读取 [QE/EPW 操作流程](references/qe-epw.md)。
- 两者共通的浓度、方向、收敛与判断规范见 [物理与验证](references/validation.md)。

在包含本 Skill 的算例仓库中，上一层的 MoS2_VASP_6.6.1 和 MoS2_QE72_EPW 是实际计算过的示范输入及输出。Skill 本身含关键参数和完整步骤，并在 assets/vasp 与 assets/qe-epw 中提供实际成功算例的输入模板；即使未取得完整算例也可建立新目录。模板附带各阶段的真实文本输出与结果表、QE 示例赝势及 VASP POTCAR 标识；VASP 的实际 POTCAR 在上一层原始算例中。没有打包大型二进制数据。新材料应使用匹配且有授权的赝势。大型中间文件需要重新计算或从原计算目录取得。准备新任务时只复制输入文件、重新选取材料参数并保留参考输出供对照。具体模板/输出清单及运行脚本使用方法见 [复现算例和运行助手](references/example-usage.md)。

## 执行顺序

1. 读取给定结构、元素、维度、晶格、磁性/SOC、温度与目标电子或空穴浓度。已有优化结构先核对与所选赝势、泛函和计算设置一致；必要时重新优化。缺省测试可以采用 300 K、二维 1e12 cm^-2、SERTA，并明确这是初始选择。
2. 检查当前环境实际可用的版本、可执行程序、赝势库、MPI/Slurm 配置和资源。由目标结构生成输入；MoS2 的元素、晶格、投影、截断能及网格不可直接用于任意结构。
3. 执行所选软件的电子声子耦合与输运步骤。每步确认成功退出并生成下一步所需的文件，再进入下一步。记录任务号和目录。已完成且与目标结构和参数兼容的耦合数据可复用。
4. 检查声子谱以及 Wannier 插值质量（QE）。先用较小的输运网格试算，随后按数值收敛加密；检查实际浓度、迁移率张量、单位和物理近似。
5. 汇总温度、电子/空穴类型、二维面浓度或三维体浓度、网格、超胞或粗网格、散射近似、展宽、长程处理、结果及耗时。以对应条件的文献和算例做验证，不强行追求特定数值。

如仅被要求准备输入，生成可提交目录及说明即可；如用户要求实际计算，按授权提交并核对结果。保持先前计算目录独立，避免覆盖已完成的数据。集群账户、预约、软件路径取当前环境，勿嵌入凭据。


