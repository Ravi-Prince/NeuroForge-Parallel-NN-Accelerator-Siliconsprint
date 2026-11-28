NeuroForge Complete Offline Package
===================================
Project: Parallel Neural Network Inference Accelerator
Tool: Xilinx Vivado, Verilog HDL
AI task: Handwritten digit classification (0-9), 8x8 grayscale inputs

START HERE:
1. Read docs/18_STEP_GUIDE.txt
2. Keep this directory structure; weights/ must remain under project root for $readmemh.
3. Add RTL files under rtl/ as Design Sources.
4. Add simulation files under simulation/ as Simulation Sources.
5. Run the standalone MAC test first, then integrated neuroforge_tb.
6. See docs/PROJECT_REPORT.txt and docs/MODEL_METRICS.txt for honest results/limitations.

Package includes pre-exported fixed-point weights. Internet is not required for RTL work.
The optional training script requires Python, numpy and scikit-learn installed locally; it uses sklearn's bundled digits dataset.

IMPORTANT VALIDATION STATUS:
RTL was prepared for this offline package but has NOT been compiled or simulated with Vivado here. Local Vivado compile/simulation/synthesis are required before claiming the design works. The integrated testbench uses 12 held-out examples as a smoke test, not a full accuracy test.

Structure:
rtl/                  Verilog modules
simulation/             testbenches
weights/                fixed-point trained weights and biases
docs/                  step guide, model training/export, report, metrics, test cases
