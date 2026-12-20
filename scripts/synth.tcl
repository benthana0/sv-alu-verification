read_verilog -sv rtl/alu.sv

synth_design -top alu -part xc7a35tcpg236-1 -mode out_of_context

report_utilization