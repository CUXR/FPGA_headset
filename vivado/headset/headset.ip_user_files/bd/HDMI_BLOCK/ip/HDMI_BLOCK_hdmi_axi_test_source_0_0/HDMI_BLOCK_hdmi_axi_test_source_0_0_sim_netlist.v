// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2026 Advanced Micro Devices, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2026.1 (win64) Build 6511674 Tue Jun 16 11:02:23 MDT 2026
// Date        : Sun Nov 22 16:57:33 2026
// Host        : tomtpc running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode funcsim {c:/Users/miket/FPGA
//               Headset.gen/sources_1/bd/HDMI_BLOCK/ip/HDMI_BLOCK_hdmi_axi_test_source_0_0/HDMI_BLOCK_hdmi_axi_test_source_0_0_sim_netlist.v}
// Design      : HDMI_BLOCK_hdmi_axi_test_source_0_0
// Purpose     : This verilog netlist is a functional simulation representation of the design and should not be modified
//               or synthesized. This netlist cannot be used for SDF annotated simulation.
// Device      : xc7a35tftg256-2
// --------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CHECK_LICENSE_TYPE = "HDMI_BLOCK_hdmi_axi_test_source_0_0,hdmi_axi_test_source,{}" *) (* DowngradeIPIdentifiedWarnings = "yes" *) (* IP_DEFINITION_SOURCE = "module_ref" *) 
(* X_CORE_INFO = "hdmi_axi_test_source,Vivado 2026.1" *) 
(* NotValidForBitStream *)
module HDMI_BLOCK_hdmi_axi_test_source_0_0
   (aclk,
    aresetn,
    m_axis_video_tdata,
    m_axis_video_tvalid,
    m_axis_video_tready,
    m_axis_video_tlast,
    m_axis_video_tuser);
  (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 aclk CLK" *) (* X_INTERFACE_MODE = "slave" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME aclk, ASSOCIATED_BUSIF m_axis_video, ASSOCIATED_RESET aresetn, FREQ_HZ 25200000, FREQ_TOLERANCE_HZ 0, PHASE 0.0, CLK_DOMAIN /clk_wiz_0_clk_out1, INSERT_VIP 0" *) input aclk;
  (* X_INTERFACE_INFO = "xilinx.com:signal:reset:1.0 aresetn RST" *) (* X_INTERFACE_MODE = "slave" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME aresetn, POLARITY ACTIVE_LOW, INSERT_VIP 0" *) input aresetn;
  (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 m_axis_video TDATA" *) (* X_INTERFACE_MODE = "master" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME m_axis_video, TDATA_NUM_BYTES 3, TDEST_WIDTH 0, TID_WIDTH 0, TUSER_WIDTH 1, HAS_TREADY 1, HAS_TSTRB 0, HAS_TKEEP 0, HAS_TLAST 1, FREQ_HZ 25200000, PHASE 0.0, CLK_DOMAIN /clk_wiz_0_clk_out1, LAYERED_METADATA undef, INSERT_VIP 0" *) output [23:0]m_axis_video_tdata;
  (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 m_axis_video TVALID" *) output m_axis_video_tvalid;
  (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 m_axis_video TREADY" *) input m_axis_video_tready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 m_axis_video TLAST" *) output m_axis_video_tlast;
  (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 m_axis_video TUSER" *) output [0:0]m_axis_video_tuser;

  wire aclk;
  wire aresetn;
  wire [16:0]\^m_axis_video_tdata ;
  wire m_axis_video_tlast;
  wire m_axis_video_tready;
  wire [0:0]m_axis_video_tuser;

  assign m_axis_video_tdata[23] = \^m_axis_video_tdata [16];
  assign m_axis_video_tdata[22] = \^m_axis_video_tdata [16];
  assign m_axis_video_tdata[21] = \^m_axis_video_tdata [16];
  assign m_axis_video_tdata[20] = \^m_axis_video_tdata [16];
  assign m_axis_video_tdata[19] = \^m_axis_video_tdata [16];
  assign m_axis_video_tdata[18] = \^m_axis_video_tdata [16];
  assign m_axis_video_tdata[17] = \^m_axis_video_tdata [16];
  assign m_axis_video_tdata[16] = \^m_axis_video_tdata [16];
  assign m_axis_video_tdata[15] = \^m_axis_video_tdata [8];
  assign m_axis_video_tdata[14] = \^m_axis_video_tdata [8];
  assign m_axis_video_tdata[13] = \^m_axis_video_tdata [8];
  assign m_axis_video_tdata[12] = \^m_axis_video_tdata [8];
  assign m_axis_video_tdata[11] = \^m_axis_video_tdata [8];
  assign m_axis_video_tdata[10] = \^m_axis_video_tdata [8];
  assign m_axis_video_tdata[9] = \^m_axis_video_tdata [8];
  assign m_axis_video_tdata[8] = \^m_axis_video_tdata [8];
  assign m_axis_video_tdata[7] = \^m_axis_video_tdata [0];
  assign m_axis_video_tdata[6] = \^m_axis_video_tdata [0];
  assign m_axis_video_tdata[5] = \^m_axis_video_tdata [0];
  assign m_axis_video_tdata[4] = \^m_axis_video_tdata [0];
  assign m_axis_video_tdata[3] = \^m_axis_video_tdata [0];
  assign m_axis_video_tdata[2] = \^m_axis_video_tdata [0];
  assign m_axis_video_tdata[1] = \^m_axis_video_tdata [0];
  assign m_axis_video_tdata[0] = \^m_axis_video_tdata [0];
  assign m_axis_video_tvalid = aresetn;
  HDMI_BLOCK_hdmi_axi_test_source_0_0_hdmi_axi_test_source inst
       (.aclk(aclk),
        .aresetn(aresetn),
        .m_axis_video_tdata({\^m_axis_video_tdata [16],\^m_axis_video_tdata [8],\^m_axis_video_tdata [0]}),
        .m_axis_video_tlast(m_axis_video_tlast),
        .m_axis_video_tready(m_axis_video_tready),
        .m_axis_video_tuser(m_axis_video_tuser));
endmodule

(* ORIG_REF_NAME = "hdmi_axi_test_source" *) 
module HDMI_BLOCK_hdmi_axi_test_source_0_0_hdmi_axi_test_source
   (m_axis_video_tlast,
    m_axis_video_tdata,
    m_axis_video_tuser,
    m_axis_video_tready,
    aclk,
    aresetn);
  output m_axis_video_tlast;
  output [2:0]m_axis_video_tdata;
  output [0:0]m_axis_video_tuser;
  input m_axis_video_tready;
  input aclk;
  input aresetn;

  wire aclk;
  wire aresetn;
  wire [2:0]m_axis_video_tdata;
  wire m_axis_video_tdata1__23_carry__0_i_1_n_0;
  wire m_axis_video_tdata1__23_carry__0_i_2_n_0;
  wire m_axis_video_tdata1__23_carry__0_i_3_n_0;
  wire m_axis_video_tdata1__23_carry__0_i_4_n_0;
  wire m_axis_video_tdata1__23_carry__0_n_2;
  wire m_axis_video_tdata1__23_carry__0_n_3;
  wire m_axis_video_tdata1__23_carry_i_1_n_0;
  wire m_axis_video_tdata1__23_carry_i_2_n_0;
  wire m_axis_video_tdata1__23_carry_i_3_n_0;
  wire m_axis_video_tdata1__23_carry_i_4_n_0;
  wire m_axis_video_tdata1__23_carry_i_5_n_0;
  wire m_axis_video_tdata1__23_carry_i_6_n_0;
  wire m_axis_video_tdata1__23_carry_i_7_n_0;
  wire m_axis_video_tdata1__23_carry_n_0;
  wire m_axis_video_tdata1__23_carry_n_1;
  wire m_axis_video_tdata1__23_carry_n_2;
  wire m_axis_video_tdata1__23_carry_n_3;
  wire m_axis_video_tdata1_carry__0_i_1_n_0;
  wire m_axis_video_tdata1_carry__0_i_2_n_0;
  wire m_axis_video_tdata1_carry__0_i_3_n_0;
  wire m_axis_video_tdata1_carry__0_i_4_n_0;
  wire m_axis_video_tdata1_carry__0_n_0;
  wire m_axis_video_tdata1_carry__0_n_1;
  wire m_axis_video_tdata1_carry__0_n_2;
  wire m_axis_video_tdata1_carry__0_n_3;
  wire m_axis_video_tdata1_carry__1_i_1_n_0;
  wire m_axis_video_tdata1_carry__1_i_2_n_0;
  wire m_axis_video_tdata1_carry__1_i_3_n_0;
  wire m_axis_video_tdata1_carry__1_i_4_n_0;
  wire m_axis_video_tdata1_carry__1_n_1;
  wire m_axis_video_tdata1_carry__1_n_2;
  wire m_axis_video_tdata1_carry__1_n_3;
  wire m_axis_video_tdata1_carry__1_n_4;
  wire m_axis_video_tdata1_carry__1_n_5;
  wire m_axis_video_tdata1_carry__1_n_6;
  wire m_axis_video_tdata1_carry__1_n_7;
  wire m_axis_video_tdata1_carry_i_1_n_0;
  wire m_axis_video_tdata1_carry_i_2_n_0;
  wire m_axis_video_tdata1_carry_i_3_n_0;
  wire m_axis_video_tdata1_carry_n_0;
  wire m_axis_video_tdata1_carry_n_1;
  wire m_axis_video_tdata1_carry_n_2;
  wire m_axis_video_tdata1_carry_n_3;
  wire m_axis_video_tlast;
  wire m_axis_video_tlast_INST_0_i_1_n_0;
  wire m_axis_video_tready;
  wire [0:0]m_axis_video_tuser;
  wire \m_axis_video_tuser[0]_INST_0_i_1_n_0 ;
  wire \m_axis_video_tuser[0]_INST_0_i_2_n_0 ;
  wire \m_axis_video_tuser[0]_INST_0_i_3_n_0 ;
  wire p_0_in;
  wire [9:0]x;
  wire \x_reg_n_0_[0] ;
  wire \x_reg_n_0_[1] ;
  wire \x_reg_n_0_[2] ;
  wire \x_reg_n_0_[3] ;
  wire \x_reg_n_0_[4] ;
  wire \x_reg_n_0_[5] ;
  wire \x_reg_n_0_[6] ;
  wire \x_reg_n_0_[7] ;
  wire \x_reg_n_0_[8] ;
  wire \x_reg_n_0_[9] ;
  wire [8:0]y;
  wire \y[1]_i_2_n_0 ;
  wire \y[1]_i_3_n_0 ;
  wire \y[8]_i_1_n_0 ;
  wire \y[8]_i_3_n_0 ;
  wire \y_reg_n_0_[0] ;
  wire \y_reg_n_0_[1] ;
  wire \y_reg_n_0_[2] ;
  wire \y_reg_n_0_[3] ;
  wire \y_reg_n_0_[4] ;
  wire \y_reg_n_0_[5] ;
  wire \y_reg_n_0_[6] ;
  wire \y_reg_n_0_[7] ;
  wire \y_reg_n_0_[8] ;
  wire [3:0]NLW_m_axis_video_tdata1__23_carry_O_UNCONNECTED;
  wire [3:2]NLW_m_axis_video_tdata1__23_carry__0_CO_UNCONNECTED;
  wire [3:0]NLW_m_axis_video_tdata1__23_carry__0_O_UNCONNECTED;
  wire [3:0]NLW_m_axis_video_tdata1_carry_O_UNCONNECTED;
  wire [3:0]NLW_m_axis_video_tdata1_carry__0_O_UNCONNECTED;
  wire [3:3]NLW_m_axis_video_tdata1_carry__1_CO_UNCONNECTED;

  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 m_axis_video_tdata1__23_carry
       (.CI(1'b0),
        .CO({m_axis_video_tdata1__23_carry_n_0,m_axis_video_tdata1__23_carry_n_1,m_axis_video_tdata1__23_carry_n_2,m_axis_video_tdata1__23_carry_n_3}),
        .CYINIT(1'b0),
        .DI({m_axis_video_tdata1__23_carry_i_1_n_0,m_axis_video_tdata1__23_carry_i_2_n_0,m_axis_video_tdata1__23_carry_i_3_n_0,1'b0}),
        .O(NLW_m_axis_video_tdata1__23_carry_O_UNCONNECTED[3:0]),
        .S({m_axis_video_tdata1__23_carry_i_4_n_0,m_axis_video_tdata1__23_carry_i_5_n_0,m_axis_video_tdata1__23_carry_i_6_n_0,m_axis_video_tdata1__23_carry_i_7_n_0}));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 m_axis_video_tdata1__23_carry__0
       (.CI(m_axis_video_tdata1__23_carry_n_0),
        .CO({NLW_m_axis_video_tdata1__23_carry__0_CO_UNCONNECTED[3:2],m_axis_video_tdata1__23_carry__0_n_2,m_axis_video_tdata1__23_carry__0_n_3}),
        .CYINIT(1'b0),
        .DI({1'b0,1'b0,m_axis_video_tdata1__23_carry__0_i_1_n_0,m_axis_video_tdata1__23_carry__0_i_2_n_0}),
        .O(NLW_m_axis_video_tdata1__23_carry__0_O_UNCONNECTED[3:0]),
        .S({1'b0,1'b0,m_axis_video_tdata1__23_carry__0_i_3_n_0,m_axis_video_tdata1__23_carry__0_i_4_n_0}));
  LUT5 #(
    .INIT(32'h000017C0)) 
    m_axis_video_tdata1__23_carry__0_i_1
       (.I0(m_axis_video_tdata1_carry__1_n_7),
        .I1(m_axis_video_tdata1_carry__1_n_4),
        .I2(m_axis_video_tdata1_carry__1_n_6),
        .I3(m_axis_video_tdata1_carry__1_n_5),
        .I4(\x_reg_n_0_[8] ),
        .O(m_axis_video_tdata1__23_carry__0_i_1_n_0));
  LUT5 #(
    .INIT(32'h00009666)) 
    m_axis_video_tdata1__23_carry__0_i_2
       (.I0(m_axis_video_tdata1_carry__1_n_4),
        .I1(m_axis_video_tdata1_carry__1_n_6),
        .I2(m_axis_video_tdata1_carry__1_n_5),
        .I3(m_axis_video_tdata1_carry__1_n_7),
        .I4(\x_reg_n_0_[7] ),
        .O(m_axis_video_tdata1__23_carry__0_i_2_n_0));
  LUT6 #(
    .INIT(64'h0FA52DF0D20F5A0F)) 
    m_axis_video_tdata1__23_carry__0_i_3
       (.I0(\x_reg_n_0_[8] ),
        .I1(m_axis_video_tdata1_carry__1_n_7),
        .I2(\x_reg_n_0_[9] ),
        .I3(m_axis_video_tdata1_carry__1_n_5),
        .I4(m_axis_video_tdata1_carry__1_n_6),
        .I5(m_axis_video_tdata1_carry__1_n_4),
        .O(m_axis_video_tdata1__23_carry__0_i_3_n_0));
  LUT6 #(
    .INIT(64'h42D4BD2B2BD4D42B)) 
    m_axis_video_tdata1__23_carry__0_i_4
       (.I0(\x_reg_n_0_[7] ),
        .I1(m_axis_video_tdata1_carry__1_n_4),
        .I2(m_axis_video_tdata1_carry__1_n_6),
        .I3(m_axis_video_tdata1_carry__1_n_5),
        .I4(\x_reg_n_0_[8] ),
        .I5(m_axis_video_tdata1_carry__1_n_7),
        .O(m_axis_video_tdata1__23_carry__0_i_4_n_0));
  LUT3 #(
    .INIT(8'h6F)) 
    m_axis_video_tdata1__23_carry_i_1
       (.I0(m_axis_video_tdata1_carry__1_n_7),
        .I1(m_axis_video_tdata1_carry__1_n_5),
        .I2(\x_reg_n_0_[6] ),
        .O(m_axis_video_tdata1__23_carry_i_1_n_0));
  LUT2 #(
    .INIT(4'h2)) 
    m_axis_video_tdata1__23_carry_i_2
       (.I0(m_axis_video_tdata1_carry__1_n_6),
        .I1(\x_reg_n_0_[5] ),
        .O(m_axis_video_tdata1__23_carry_i_2_n_0));
  LUT2 #(
    .INIT(4'hB)) 
    m_axis_video_tdata1__23_carry_i_3
       (.I0(m_axis_video_tdata1_carry__1_n_7),
        .I1(\x_reg_n_0_[4] ),
        .O(m_axis_video_tdata1__23_carry_i_3_n_0));
  LUT6 #(
    .INIT(64'h9CC6633963399CC6)) 
    m_axis_video_tdata1__23_carry_i_4
       (.I0(\x_reg_n_0_[6] ),
        .I1(\x_reg_n_0_[7] ),
        .I2(m_axis_video_tdata1_carry__1_n_7),
        .I3(m_axis_video_tdata1_carry__1_n_5),
        .I4(m_axis_video_tdata1_carry__1_n_6),
        .I5(m_axis_video_tdata1_carry__1_n_4),
        .O(m_axis_video_tdata1__23_carry_i_4_n_0));
  LUT5 #(
    .INIT(32'hB44B4BB4)) 
    m_axis_video_tdata1__23_carry_i_5
       (.I0(\x_reg_n_0_[5] ),
        .I1(m_axis_video_tdata1_carry__1_n_6),
        .I2(\x_reg_n_0_[6] ),
        .I3(m_axis_video_tdata1_carry__1_n_7),
        .I4(m_axis_video_tdata1_carry__1_n_5),
        .O(m_axis_video_tdata1__23_carry_i_5_n_0));
  LUT4 #(
    .INIT(16'h2DD2)) 
    m_axis_video_tdata1__23_carry_i_6
       (.I0(\x_reg_n_0_[4] ),
        .I1(m_axis_video_tdata1_carry__1_n_7),
        .I2(\x_reg_n_0_[5] ),
        .I3(m_axis_video_tdata1_carry__1_n_6),
        .O(m_axis_video_tdata1__23_carry_i_6_n_0));
  LUT2 #(
    .INIT(4'h6)) 
    m_axis_video_tdata1__23_carry_i_7
       (.I0(\x_reg_n_0_[4] ),
        .I1(m_axis_video_tdata1_carry__1_n_7),
        .O(m_axis_video_tdata1__23_carry_i_7_n_0));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 m_axis_video_tdata1_carry
       (.CI(1'b0),
        .CO({m_axis_video_tdata1_carry_n_0,m_axis_video_tdata1_carry_n_1,m_axis_video_tdata1_carry_n_2,m_axis_video_tdata1_carry_n_3}),
        .CYINIT(1'b0),
        .DI({\x_reg_n_0_[1] ,\x_reg_n_0_[0] ,1'b0,1'b1}),
        .O(NLW_m_axis_video_tdata1_carry_O_UNCONNECTED[3:0]),
        .S({m_axis_video_tdata1_carry_i_1_n_0,m_axis_video_tdata1_carry_i_2_n_0,m_axis_video_tdata1_carry_i_3_n_0,\x_reg_n_0_[0] }));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 m_axis_video_tdata1_carry__0
       (.CI(m_axis_video_tdata1_carry_n_0),
        .CO({m_axis_video_tdata1_carry__0_n_0,m_axis_video_tdata1_carry__0_n_1,m_axis_video_tdata1_carry__0_n_2,m_axis_video_tdata1_carry__0_n_3}),
        .CYINIT(1'b0),
        .DI({\x_reg_n_0_[5] ,\x_reg_n_0_[4] ,\x_reg_n_0_[3] ,\x_reg_n_0_[2] }),
        .O(NLW_m_axis_video_tdata1_carry__0_O_UNCONNECTED[3:0]),
        .S({m_axis_video_tdata1_carry__0_i_1_n_0,m_axis_video_tdata1_carry__0_i_2_n_0,m_axis_video_tdata1_carry__0_i_3_n_0,m_axis_video_tdata1_carry__0_i_4_n_0}));
  LUT2 #(
    .INIT(4'h9)) 
    m_axis_video_tdata1_carry__0_i_1
       (.I0(\x_reg_n_0_[5] ),
        .I1(\x_reg_n_0_[7] ),
        .O(m_axis_video_tdata1_carry__0_i_1_n_0));
  LUT2 #(
    .INIT(4'h9)) 
    m_axis_video_tdata1_carry__0_i_2
       (.I0(\x_reg_n_0_[4] ),
        .I1(\x_reg_n_0_[6] ),
        .O(m_axis_video_tdata1_carry__0_i_2_n_0));
  LUT2 #(
    .INIT(4'h9)) 
    m_axis_video_tdata1_carry__0_i_3
       (.I0(\x_reg_n_0_[3] ),
        .I1(\x_reg_n_0_[5] ),
        .O(m_axis_video_tdata1_carry__0_i_3_n_0));
  LUT2 #(
    .INIT(4'h9)) 
    m_axis_video_tdata1_carry__0_i_4
       (.I0(\x_reg_n_0_[2] ),
        .I1(\x_reg_n_0_[4] ),
        .O(m_axis_video_tdata1_carry__0_i_4_n_0));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 m_axis_video_tdata1_carry__1
       (.CI(m_axis_video_tdata1_carry__0_n_0),
        .CO({NLW_m_axis_video_tdata1_carry__1_CO_UNCONNECTED[3],m_axis_video_tdata1_carry__1_n_1,m_axis_video_tdata1_carry__1_n_2,m_axis_video_tdata1_carry__1_n_3}),
        .CYINIT(1'b0),
        .DI({1'b0,\x_reg_n_0_[8] ,\x_reg_n_0_[7] ,\x_reg_n_0_[6] }),
        .O({m_axis_video_tdata1_carry__1_n_4,m_axis_video_tdata1_carry__1_n_5,m_axis_video_tdata1_carry__1_n_6,m_axis_video_tdata1_carry__1_n_7}),
        .S({m_axis_video_tdata1_carry__1_i_1_n_0,m_axis_video_tdata1_carry__1_i_2_n_0,m_axis_video_tdata1_carry__1_i_3_n_0,m_axis_video_tdata1_carry__1_i_4_n_0}));
  LUT1 #(
    .INIT(2'h1)) 
    m_axis_video_tdata1_carry__1_i_1
       (.I0(\x_reg_n_0_[9] ),
        .O(m_axis_video_tdata1_carry__1_i_1_n_0));
  LUT1 #(
    .INIT(2'h1)) 
    m_axis_video_tdata1_carry__1_i_2
       (.I0(\x_reg_n_0_[8] ),
        .O(m_axis_video_tdata1_carry__1_i_2_n_0));
  LUT2 #(
    .INIT(4'h9)) 
    m_axis_video_tdata1_carry__1_i_3
       (.I0(\x_reg_n_0_[7] ),
        .I1(\x_reg_n_0_[9] ),
        .O(m_axis_video_tdata1_carry__1_i_3_n_0));
  LUT2 #(
    .INIT(4'h9)) 
    m_axis_video_tdata1_carry__1_i_4
       (.I0(\x_reg_n_0_[6] ),
        .I1(\x_reg_n_0_[8] ),
        .O(m_axis_video_tdata1_carry__1_i_4_n_0));
  LUT2 #(
    .INIT(4'h9)) 
    m_axis_video_tdata1_carry_i_1
       (.I0(\x_reg_n_0_[1] ),
        .I1(\x_reg_n_0_[3] ),
        .O(m_axis_video_tdata1_carry_i_1_n_0));
  LUT2 #(
    .INIT(4'h9)) 
    m_axis_video_tdata1_carry_i_2
       (.I0(\x_reg_n_0_[0] ),
        .I1(\x_reg_n_0_[2] ),
        .O(m_axis_video_tdata1_carry_i_2_n_0));
  LUT1 #(
    .INIT(2'h1)) 
    m_axis_video_tdata1_carry_i_3
       (.I0(\x_reg_n_0_[1] ),
        .O(m_axis_video_tdata1_carry_i_3_n_0));
  LUT6 #(
    .INIT(64'h00FF00FFEF04BB44)) 
    \m_axis_video_tdata[0]_INST_0 
       (.I0(\x_reg_n_0_[9] ),
        .I1(m_axis_video_tdata1_carry__1_n_4),
        .I2(m_axis_video_tdata1_carry__1_n_6),
        .I3(m_axis_video_tdata1_carry__1_n_7),
        .I4(m_axis_video_tdata1_carry__1_n_5),
        .I5(m_axis_video_tdata1__23_carry__0_n_2),
        .O(m_axis_video_tdata[0]));
  LUT6 #(
    .INIT(64'h0F0F0F0FE00FB40F)) 
    \m_axis_video_tdata[16]_INST_0 
       (.I0(\x_reg_n_0_[9] ),
        .I1(m_axis_video_tdata1_carry__1_n_4),
        .I2(m_axis_video_tdata1_carry__1_n_6),
        .I3(m_axis_video_tdata1_carry__1_n_7),
        .I4(m_axis_video_tdata1_carry__1_n_5),
        .I5(m_axis_video_tdata1__23_carry__0_n_2),
        .O(m_axis_video_tdata[2]));
  LUT6 #(
    .INIT(64'h6333633373332333)) 
    \m_axis_video_tdata[8]_INST_0 
       (.I0(m_axis_video_tdata1__23_carry__0_n_2),
        .I1(m_axis_video_tdata1_carry__1_n_5),
        .I2(m_axis_video_tdata1_carry__1_n_7),
        .I3(m_axis_video_tdata1_carry__1_n_6),
        .I4(m_axis_video_tdata1_carry__1_n_4),
        .I5(\x_reg_n_0_[9] ),
        .O(m_axis_video_tdata[1]));
  (* SOFT_HLUTNM = "soft_lutpair1" *) 
  LUT5 #(
    .INIT(32'h00040000)) 
    m_axis_video_tlast_INST_0
       (.I0(m_axis_video_tlast_INST_0_i_1_n_0),
        .I1(\x_reg_n_0_[6] ),
        .I2(\x_reg_n_0_[7] ),
        .I3(\x_reg_n_0_[8] ),
        .I4(\x_reg_n_0_[9] ),
        .O(m_axis_video_tlast));
  LUT6 #(
    .INIT(64'h7FFFFFFFFFFFFFFF)) 
    m_axis_video_tlast_INST_0_i_1
       (.I0(\x_reg_n_0_[4] ),
        .I1(\x_reg_n_0_[2] ),
        .I2(\x_reg_n_0_[0] ),
        .I3(\x_reg_n_0_[1] ),
        .I4(\x_reg_n_0_[3] ),
        .I5(\x_reg_n_0_[5] ),
        .O(m_axis_video_tlast_INST_0_i_1_n_0));
  (* SOFT_HLUTNM = "soft_lutpair6" *) 
  LUT4 #(
    .INIT(16'h0800)) 
    \m_axis_video_tuser[0]_INST_0 
       (.I0(\m_axis_video_tuser[0]_INST_0_i_1_n_0 ),
        .I1(\m_axis_video_tuser[0]_INST_0_i_2_n_0 ),
        .I2(\y_reg_n_0_[0] ),
        .I3(\m_axis_video_tuser[0]_INST_0_i_3_n_0 ),
        .O(m_axis_video_tuser));
  LUT6 #(
    .INIT(64'h0000000000000001)) 
    \m_axis_video_tuser[0]_INST_0_i_1 
       (.I0(\x_reg_n_0_[0] ),
        .I1(\x_reg_n_0_[1] ),
        .I2(\y_reg_n_0_[7] ),
        .I3(\y_reg_n_0_[8] ),
        .I4(\x_reg_n_0_[3] ),
        .I5(\x_reg_n_0_[2] ),
        .O(\m_axis_video_tuser[0]_INST_0_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h0000000000000001)) 
    \m_axis_video_tuser[0]_INST_0_i_2 
       (.I0(\y_reg_n_0_[3] ),
        .I1(\y_reg_n_0_[4] ),
        .I2(\y_reg_n_0_[1] ),
        .I3(\y_reg_n_0_[2] ),
        .I4(\y_reg_n_0_[6] ),
        .I5(\y_reg_n_0_[5] ),
        .O(\m_axis_video_tuser[0]_INST_0_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h0000000000000001)) 
    \m_axis_video_tuser[0]_INST_0_i_3 
       (.I0(\x_reg_n_0_[6] ),
        .I1(\x_reg_n_0_[7] ),
        .I2(\x_reg_n_0_[4] ),
        .I3(\x_reg_n_0_[5] ),
        .I4(\x_reg_n_0_[9] ),
        .I5(\x_reg_n_0_[8] ),
        .O(\m_axis_video_tuser[0]_INST_0_i_3_n_0 ));
  LUT1 #(
    .INIT(2'h1)) 
    \x[0]_i_1 
       (.I0(\x_reg_n_0_[0] ),
        .O(x[0]));
  (* SOFT_HLUTNM = "soft_lutpair8" *) 
  LUT2 #(
    .INIT(4'h6)) 
    \x[1]_i_1 
       (.I0(\x_reg_n_0_[0] ),
        .I1(\x_reg_n_0_[1] ),
        .O(x[1]));
  (* SOFT_HLUTNM = "soft_lutpair8" *) 
  LUT3 #(
    .INIT(8'h78)) 
    \x[2]_i_1 
       (.I0(\x_reg_n_0_[1] ),
        .I1(\x_reg_n_0_[0] ),
        .I2(\x_reg_n_0_[2] ),
        .O(x[2]));
  (* SOFT_HLUTNM = "soft_lutpair2" *) 
  LUT4 #(
    .INIT(16'h7F80)) 
    \x[3]_i_1 
       (.I0(\x_reg_n_0_[2] ),
        .I1(\x_reg_n_0_[0] ),
        .I2(\x_reg_n_0_[1] ),
        .I3(\x_reg_n_0_[3] ),
        .O(x[3]));
  (* SOFT_HLUTNM = "soft_lutpair2" *) 
  LUT5 #(
    .INIT(32'h7FFF8000)) 
    \x[4]_i_1 
       (.I0(\x_reg_n_0_[3] ),
        .I1(\x_reg_n_0_[1] ),
        .I2(\x_reg_n_0_[0] ),
        .I3(\x_reg_n_0_[2] ),
        .I4(\x_reg_n_0_[4] ),
        .O(x[4]));
  LUT6 #(
    .INIT(64'h7FFFFFFF80000000)) 
    \x[5]_i_1 
       (.I0(\x_reg_n_0_[4] ),
        .I1(\x_reg_n_0_[2] ),
        .I2(\x_reg_n_0_[0] ),
        .I3(\x_reg_n_0_[1] ),
        .I4(\x_reg_n_0_[3] ),
        .I5(\x_reg_n_0_[5] ),
        .O(x[5]));
  LUT2 #(
    .INIT(4'h9)) 
    \x[6]_i_1 
       (.I0(m_axis_video_tlast_INST_0_i_1_n_0),
        .I1(\x_reg_n_0_[6] ),
        .O(x[6]));
  (* SOFT_HLUTNM = "soft_lutpair0" *) 
  LUT5 #(
    .INIT(32'hBBBB4404)) 
    \x[7]_i_1 
       (.I0(m_axis_video_tlast_INST_0_i_1_n_0),
        .I1(\x_reg_n_0_[6] ),
        .I2(\x_reg_n_0_[9] ),
        .I3(\x_reg_n_0_[8] ),
        .I4(\x_reg_n_0_[7] ),
        .O(x[7]));
  (* SOFT_HLUTNM = "soft_lutpair1" *) 
  LUT4 #(
    .INIT(16'hBF40)) 
    \x[8]_i_1 
       (.I0(m_axis_video_tlast_INST_0_i_1_n_0),
        .I1(\x_reg_n_0_[6] ),
        .I2(\x_reg_n_0_[7] ),
        .I3(\x_reg_n_0_[8] ),
        .O(x[8]));
  LUT1 #(
    .INIT(2'h1)) 
    \x[9]_i_1 
       (.I0(aresetn),
        .O(p_0_in));
  (* SOFT_HLUTNM = "soft_lutpair0" *) 
  LUT5 #(
    .INIT(32'hB4F0F0B0)) 
    \x[9]_i_2 
       (.I0(m_axis_video_tlast_INST_0_i_1_n_0),
        .I1(\x_reg_n_0_[6] ),
        .I2(\x_reg_n_0_[9] ),
        .I3(\x_reg_n_0_[8] ),
        .I4(\x_reg_n_0_[7] ),
        .O(x[9]));
  FDRE \x_reg[0] 
       (.C(aclk),
        .CE(m_axis_video_tready),
        .D(x[0]),
        .Q(\x_reg_n_0_[0] ),
        .R(p_0_in));
  FDRE \x_reg[1] 
       (.C(aclk),
        .CE(m_axis_video_tready),
        .D(x[1]),
        .Q(\x_reg_n_0_[1] ),
        .R(p_0_in));
  FDRE \x_reg[2] 
       (.C(aclk),
        .CE(m_axis_video_tready),
        .D(x[2]),
        .Q(\x_reg_n_0_[2] ),
        .R(p_0_in));
  FDRE \x_reg[3] 
       (.C(aclk),
        .CE(m_axis_video_tready),
        .D(x[3]),
        .Q(\x_reg_n_0_[3] ),
        .R(p_0_in));
  FDRE \x_reg[4] 
       (.C(aclk),
        .CE(m_axis_video_tready),
        .D(x[4]),
        .Q(\x_reg_n_0_[4] ),
        .R(p_0_in));
  FDRE \x_reg[5] 
       (.C(aclk),
        .CE(m_axis_video_tready),
        .D(x[5]),
        .Q(\x_reg_n_0_[5] ),
        .R(p_0_in));
  FDRE \x_reg[6] 
       (.C(aclk),
        .CE(m_axis_video_tready),
        .D(x[6]),
        .Q(\x_reg_n_0_[6] ),
        .R(p_0_in));
  FDRE \x_reg[7] 
       (.C(aclk),
        .CE(m_axis_video_tready),
        .D(x[7]),
        .Q(\x_reg_n_0_[7] ),
        .R(p_0_in));
  FDRE \x_reg[8] 
       (.C(aclk),
        .CE(m_axis_video_tready),
        .D(x[8]),
        .Q(\x_reg_n_0_[8] ),
        .R(p_0_in));
  FDRE \x_reg[9] 
       (.C(aclk),
        .CE(m_axis_video_tready),
        .D(x[9]),
        .Q(\x_reg_n_0_[9] ),
        .R(p_0_in));
  (* SOFT_HLUTNM = "soft_lutpair6" *) 
  LUT1 #(
    .INIT(2'h1)) 
    \y[0]_i_1 
       (.I0(\y_reg_n_0_[0] ),
        .O(y[0]));
  LUT6 #(
    .INIT(64'h5A5A5A5A5A5A5A1A)) 
    \y[1]_i_1 
       (.I0(\y_reg_n_0_[1] ),
        .I1(\y_reg_n_0_[6] ),
        .I2(\y_reg_n_0_[0] ),
        .I3(\y[1]_i_2_n_0 ),
        .I4(\y[1]_i_3_n_0 ),
        .I5(\y_reg_n_0_[5] ),
        .O(y[1]));
  LUT2 #(
    .INIT(4'h7)) 
    \y[1]_i_2 
       (.I0(\y_reg_n_0_[7] ),
        .I1(\y_reg_n_0_[8] ),
        .O(\y[1]_i_2_n_0 ));
  LUT4 #(
    .INIT(16'h7FFF)) 
    \y[1]_i_3 
       (.I0(\y_reg_n_0_[3] ),
        .I1(\y_reg_n_0_[4] ),
        .I2(\y_reg_n_0_[1] ),
        .I3(\y_reg_n_0_[2] ),
        .O(\y[1]_i_3_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair7" *) 
  LUT3 #(
    .INIT(8'h78)) 
    \y[2]_i_1 
       (.I0(\y_reg_n_0_[1] ),
        .I1(\y_reg_n_0_[0] ),
        .I2(\y_reg_n_0_[2] ),
        .O(y[2]));
  (* SOFT_HLUTNM = "soft_lutpair7" *) 
  LUT4 #(
    .INIT(16'h7F80)) 
    \y[3]_i_1 
       (.I0(\y_reg_n_0_[2] ),
        .I1(\y_reg_n_0_[0] ),
        .I2(\y_reg_n_0_[1] ),
        .I3(\y_reg_n_0_[3] ),
        .O(y[3]));
  (* SOFT_HLUTNM = "soft_lutpair3" *) 
  LUT5 #(
    .INIT(32'h7FFF8000)) 
    \y[4]_i_1 
       (.I0(\y_reg_n_0_[3] ),
        .I1(\y_reg_n_0_[1] ),
        .I2(\y_reg_n_0_[0] ),
        .I3(\y_reg_n_0_[2] ),
        .I4(\y_reg_n_0_[4] ),
        .O(y[4]));
  (* SOFT_HLUTNM = "soft_lutpair4" *) 
  LUT5 #(
    .INIT(32'hAAAA1555)) 
    \y[5]_i_1 
       (.I0(\y[8]_i_3_n_0 ),
        .I1(\y_reg_n_0_[6] ),
        .I2(\y_reg_n_0_[7] ),
        .I3(\y_reg_n_0_[8] ),
        .I4(\y_reg_n_0_[5] ),
        .O(y[5]));
  (* SOFT_HLUTNM = "soft_lutpair4" *) 
  LUT5 #(
    .INIT(32'hFF0015AA)) 
    \y[6]_i_1 
       (.I0(\y_reg_n_0_[5] ),
        .I1(\y_reg_n_0_[8] ),
        .I2(\y_reg_n_0_[7] ),
        .I3(\y_reg_n_0_[6] ),
        .I4(\y[8]_i_3_n_0 ),
        .O(y[6]));
  (* SOFT_HLUTNM = "soft_lutpair5" *) 
  LUT5 #(
    .INIT(32'hF01CF0F0)) 
    \y[7]_i_1 
       (.I0(\y_reg_n_0_[8] ),
        .I1(\y_reg_n_0_[5] ),
        .I2(\y_reg_n_0_[7] ),
        .I3(\y[8]_i_3_n_0 ),
        .I4(\y_reg_n_0_[6] ),
        .O(y[7]));
  LUT6 #(
    .INIT(64'h0000000004000000)) 
    \y[8]_i_1 
       (.I0(m_axis_video_tlast_INST_0_i_1_n_0),
        .I1(\x_reg_n_0_[6] ),
        .I2(\x_reg_n_0_[8] ),
        .I3(\x_reg_n_0_[9] ),
        .I4(m_axis_video_tready),
        .I5(\x_reg_n_0_[7] ),
        .O(\y[8]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair5" *) 
  LUT5 #(
    .INIT(32'hDFDF2000)) 
    \y[8]_i_2 
       (.I0(\y_reg_n_0_[6] ),
        .I1(\y[8]_i_3_n_0 ),
        .I2(\y_reg_n_0_[7] ),
        .I3(\y_reg_n_0_[5] ),
        .I4(\y_reg_n_0_[8] ),
        .O(y[8]));
  (* SOFT_HLUTNM = "soft_lutpair3" *) 
  LUT5 #(
    .INIT(32'h7FFFFFFF)) 
    \y[8]_i_3 
       (.I0(\y_reg_n_0_[3] ),
        .I1(\y_reg_n_0_[1] ),
        .I2(\y_reg_n_0_[0] ),
        .I3(\y_reg_n_0_[2] ),
        .I4(\y_reg_n_0_[4] ),
        .O(\y[8]_i_3_n_0 ));
  FDRE \y_reg[0] 
       (.C(aclk),
        .CE(\y[8]_i_1_n_0 ),
        .D(y[0]),
        .Q(\y_reg_n_0_[0] ),
        .R(p_0_in));
  FDRE \y_reg[1] 
       (.C(aclk),
        .CE(\y[8]_i_1_n_0 ),
        .D(y[1]),
        .Q(\y_reg_n_0_[1] ),
        .R(p_0_in));
  FDRE \y_reg[2] 
       (.C(aclk),
        .CE(\y[8]_i_1_n_0 ),
        .D(y[2]),
        .Q(\y_reg_n_0_[2] ),
        .R(p_0_in));
  FDRE \y_reg[3] 
       (.C(aclk),
        .CE(\y[8]_i_1_n_0 ),
        .D(y[3]),
        .Q(\y_reg_n_0_[3] ),
        .R(p_0_in));
  FDRE \y_reg[4] 
       (.C(aclk),
        .CE(\y[8]_i_1_n_0 ),
        .D(y[4]),
        .Q(\y_reg_n_0_[4] ),
        .R(p_0_in));
  FDRE \y_reg[5] 
       (.C(aclk),
        .CE(\y[8]_i_1_n_0 ),
        .D(y[5]),
        .Q(\y_reg_n_0_[5] ),
        .R(p_0_in));
  FDRE \y_reg[6] 
       (.C(aclk),
        .CE(\y[8]_i_1_n_0 ),
        .D(y[6]),
        .Q(\y_reg_n_0_[6] ),
        .R(p_0_in));
  FDRE \y_reg[7] 
       (.C(aclk),
        .CE(\y[8]_i_1_n_0 ),
        .D(y[7]),
        .Q(\y_reg_n_0_[7] ),
        .R(p_0_in));
  FDRE \y_reg[8] 
       (.C(aclk),
        .CE(\y[8]_i_1_n_0 ),
        .D(y[8]),
        .Q(\y_reg_n_0_[8] ),
        .R(p_0_in));
endmodule
`ifndef GLBL
`define GLBL
`timescale  1 ps / 1 ps

module glbl ();

    parameter ROC_WIDTH = 100000;
    parameter TOC_WIDTH = 0;
    parameter GRES_WIDTH = 10000;
    parameter GRES_START = 10000;

//--------   STARTUP Globals --------------
    wire GSR;
    wire GTS;
    wire GWE;
    wire PRLD;
    wire GRESTORE;
    tri1 p_up_tmp;
    tri (weak1, strong0) PLL_LOCKG = p_up_tmp;

    wire PROGB_GLBL;
    wire CCLKO_GLBL;
    wire FCSBO_GLBL;
    wire [3:0] DO_GLBL;
    wire [3:0] DI_GLBL;
   
    reg GSR_int;
    reg GTS_int;
    reg PRLD_int;
    reg GRESTORE_int;

//--------   JTAG Globals --------------
    wire JTAG_TDO_GLBL;
    wire JTAG_TCK_GLBL;
    wire JTAG_TDI_GLBL;
    wire JTAG_TMS_GLBL;
    wire JTAG_TRST_GLBL;

    reg JTAG_CAPTURE_GLBL;
    reg JTAG_RESET_GLBL;
    reg JTAG_SHIFT_GLBL;
    reg JTAG_UPDATE_GLBL;
    reg JTAG_RUNTEST_GLBL;

    reg JTAG_SEL1_GLBL = 0;
    reg JTAG_SEL2_GLBL = 0 ;
    reg JTAG_SEL3_GLBL = 0;
    reg JTAG_SEL4_GLBL = 0;

    reg JTAG_USER_TDO1_GLBL = 1'bz;
    reg JTAG_USER_TDO2_GLBL = 1'bz;
    reg JTAG_USER_TDO3_GLBL = 1'bz;
    reg JTAG_USER_TDO4_GLBL = 1'bz;

    assign (strong1, weak0) GSR = GSR_int;
    assign (strong1, weak0) GTS = GTS_int;
    assign (weak1, weak0) PRLD = PRLD_int;
    assign (strong1, weak0) GRESTORE = GRESTORE_int;

    initial begin
	GSR_int = 1'b1;
	PRLD_int = 1'b1;
	#(ROC_WIDTH)
	GSR_int = 1'b0;
	PRLD_int = 1'b0;
    end

    initial begin
	GTS_int = 1'b1;
	#(TOC_WIDTH)
	GTS_int = 1'b0;
    end

    initial begin 
	GRESTORE_int = 1'b0;
	#(GRES_START);
	GRESTORE_int = 1'b1;
	#(GRES_WIDTH);
	GRESTORE_int = 1'b0;
    end

endmodule
`endif
