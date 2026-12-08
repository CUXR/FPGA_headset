-- Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
-- Copyright 2022-2026 Advanced Micro Devices, Inc. All Rights Reserved.
-- --------------------------------------------------------------------------------
-- Tool Version: Vivado v.2026.1 (win64) Build 6511674 Tue Jun 16 11:02:23 MDT 2026
-- Date        : Sun Nov 22 16:57:33 2026
-- Host        : tomtpc running 64-bit major release  (build 9200)
-- Command     : write_vhdl -force -mode funcsim {c:/Users/miket/FPGA
--               Headset.gen/sources_1/bd/HDMI_BLOCK/ip/HDMI_BLOCK_hdmi_axi_test_source_0_0/HDMI_BLOCK_hdmi_axi_test_source_0_0_sim_netlist.vhdl}
-- Design      : HDMI_BLOCK_hdmi_axi_test_source_0_0
-- Purpose     : This VHDL netlist is a functional simulation representation of the design and should not be modified or
--               synthesized. This netlist cannot be used for SDF annotated simulation.
-- Device      : xc7a35tftg256-2
-- --------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity HDMI_BLOCK_hdmi_axi_test_source_0_0_hdmi_axi_test_source is
  port (
    m_axis_video_tlast : out STD_LOGIC;
    m_axis_video_tdata : out STD_LOGIC_VECTOR ( 2 downto 0 );
    m_axis_video_tuser : out STD_LOGIC_VECTOR ( 0 to 0 );
    m_axis_video_tready : in STD_LOGIC;
    aclk : in STD_LOGIC;
    aresetn : in STD_LOGIC
  );
  attribute ORIG_REF_NAME : string;
  attribute ORIG_REF_NAME of HDMI_BLOCK_hdmi_axi_test_source_0_0_hdmi_axi_test_source : entity is "hdmi_axi_test_source";
end HDMI_BLOCK_hdmi_axi_test_source_0_0_hdmi_axi_test_source;

architecture STRUCTURE of HDMI_BLOCK_hdmi_axi_test_source_0_0_hdmi_axi_test_source is
  signal \m_axis_video_tdata1__23_carry__0_i_1_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1__23_carry__0_i_2_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1__23_carry__0_i_3_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1__23_carry__0_i_4_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1__23_carry__0_n_2\ : STD_LOGIC;
  signal \m_axis_video_tdata1__23_carry__0_n_3\ : STD_LOGIC;
  signal \m_axis_video_tdata1__23_carry_i_1_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1__23_carry_i_2_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1__23_carry_i_3_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1__23_carry_i_4_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1__23_carry_i_5_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1__23_carry_i_6_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1__23_carry_i_7_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1__23_carry_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1__23_carry_n_1\ : STD_LOGIC;
  signal \m_axis_video_tdata1__23_carry_n_2\ : STD_LOGIC;
  signal \m_axis_video_tdata1__23_carry_n_3\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__0_i_1_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__0_i_2_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__0_i_3_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__0_i_4_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__0_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__0_n_1\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__0_n_2\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__0_n_3\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__1_i_1_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__1_i_2_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__1_i_3_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__1_i_4_n_0\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__1_n_1\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__1_n_2\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__1_n_3\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__1_n_4\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__1_n_5\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__1_n_6\ : STD_LOGIC;
  signal \m_axis_video_tdata1_carry__1_n_7\ : STD_LOGIC;
  signal m_axis_video_tdata1_carry_i_1_n_0 : STD_LOGIC;
  signal m_axis_video_tdata1_carry_i_2_n_0 : STD_LOGIC;
  signal m_axis_video_tdata1_carry_i_3_n_0 : STD_LOGIC;
  signal m_axis_video_tdata1_carry_n_0 : STD_LOGIC;
  signal m_axis_video_tdata1_carry_n_1 : STD_LOGIC;
  signal m_axis_video_tdata1_carry_n_2 : STD_LOGIC;
  signal m_axis_video_tdata1_carry_n_3 : STD_LOGIC;
  signal m_axis_video_tlast_INST_0_i_1_n_0 : STD_LOGIC;
  signal \m_axis_video_tuser[0]_INST_0_i_1_n_0\ : STD_LOGIC;
  signal \m_axis_video_tuser[0]_INST_0_i_2_n_0\ : STD_LOGIC;
  signal \m_axis_video_tuser[0]_INST_0_i_3_n_0\ : STD_LOGIC;
  signal p_0_in : STD_LOGIC;
  signal x : STD_LOGIC_VECTOR ( 9 downto 0 );
  signal \x_reg_n_0_[0]\ : STD_LOGIC;
  signal \x_reg_n_0_[1]\ : STD_LOGIC;
  signal \x_reg_n_0_[2]\ : STD_LOGIC;
  signal \x_reg_n_0_[3]\ : STD_LOGIC;
  signal \x_reg_n_0_[4]\ : STD_LOGIC;
  signal \x_reg_n_0_[5]\ : STD_LOGIC;
  signal \x_reg_n_0_[6]\ : STD_LOGIC;
  signal \x_reg_n_0_[7]\ : STD_LOGIC;
  signal \x_reg_n_0_[8]\ : STD_LOGIC;
  signal \x_reg_n_0_[9]\ : STD_LOGIC;
  signal y : STD_LOGIC_VECTOR ( 8 downto 0 );
  signal \y[1]_i_2_n_0\ : STD_LOGIC;
  signal \y[1]_i_3_n_0\ : STD_LOGIC;
  signal \y[8]_i_1_n_0\ : STD_LOGIC;
  signal \y[8]_i_3_n_0\ : STD_LOGIC;
  signal \y_reg_n_0_[0]\ : STD_LOGIC;
  signal \y_reg_n_0_[1]\ : STD_LOGIC;
  signal \y_reg_n_0_[2]\ : STD_LOGIC;
  signal \y_reg_n_0_[3]\ : STD_LOGIC;
  signal \y_reg_n_0_[4]\ : STD_LOGIC;
  signal \y_reg_n_0_[5]\ : STD_LOGIC;
  signal \y_reg_n_0_[6]\ : STD_LOGIC;
  signal \y_reg_n_0_[7]\ : STD_LOGIC;
  signal \y_reg_n_0_[8]\ : STD_LOGIC;
  signal \NLW_m_axis_video_tdata1__23_carry_O_UNCONNECTED\ : STD_LOGIC_VECTOR ( 3 downto 0 );
  signal \NLW_m_axis_video_tdata1__23_carry__0_CO_UNCONNECTED\ : STD_LOGIC_VECTOR ( 3 downto 2 );
  signal \NLW_m_axis_video_tdata1__23_carry__0_O_UNCONNECTED\ : STD_LOGIC_VECTOR ( 3 downto 0 );
  signal NLW_m_axis_video_tdata1_carry_O_UNCONNECTED : STD_LOGIC_VECTOR ( 3 downto 0 );
  signal \NLW_m_axis_video_tdata1_carry__0_O_UNCONNECTED\ : STD_LOGIC_VECTOR ( 3 downto 0 );
  signal \NLW_m_axis_video_tdata1_carry__1_CO_UNCONNECTED\ : STD_LOGIC_VECTOR ( 3 to 3 );
  attribute ADDER_THRESHOLD : integer;
  attribute ADDER_THRESHOLD of \m_axis_video_tdata1__23_carry\ : label is 35;
  attribute ADDER_THRESHOLD of \m_axis_video_tdata1__23_carry__0\ : label is 35;
  attribute ADDER_THRESHOLD of m_axis_video_tdata1_carry : label is 35;
  attribute ADDER_THRESHOLD of \m_axis_video_tdata1_carry__0\ : label is 35;
  attribute ADDER_THRESHOLD of \m_axis_video_tdata1_carry__1\ : label is 35;
  attribute SOFT_HLUTNM : string;
  attribute SOFT_HLUTNM of m_axis_video_tlast_INST_0 : label is "soft_lutpair1";
  attribute SOFT_HLUTNM of \m_axis_video_tuser[0]_INST_0\ : label is "soft_lutpair6";
  attribute SOFT_HLUTNM of \x[1]_i_1\ : label is "soft_lutpair8";
  attribute SOFT_HLUTNM of \x[2]_i_1\ : label is "soft_lutpair8";
  attribute SOFT_HLUTNM of \x[3]_i_1\ : label is "soft_lutpair2";
  attribute SOFT_HLUTNM of \x[4]_i_1\ : label is "soft_lutpair2";
  attribute SOFT_HLUTNM of \x[7]_i_1\ : label is "soft_lutpair0";
  attribute SOFT_HLUTNM of \x[8]_i_1\ : label is "soft_lutpair1";
  attribute SOFT_HLUTNM of \x[9]_i_2\ : label is "soft_lutpair0";
  attribute SOFT_HLUTNM of \y[0]_i_1\ : label is "soft_lutpair6";
  attribute SOFT_HLUTNM of \y[2]_i_1\ : label is "soft_lutpair7";
  attribute SOFT_HLUTNM of \y[3]_i_1\ : label is "soft_lutpair7";
  attribute SOFT_HLUTNM of \y[4]_i_1\ : label is "soft_lutpair3";
  attribute SOFT_HLUTNM of \y[5]_i_1\ : label is "soft_lutpair4";
  attribute SOFT_HLUTNM of \y[6]_i_1\ : label is "soft_lutpair4";
  attribute SOFT_HLUTNM of \y[7]_i_1\ : label is "soft_lutpair5";
  attribute SOFT_HLUTNM of \y[8]_i_2\ : label is "soft_lutpair5";
  attribute SOFT_HLUTNM of \y[8]_i_3\ : label is "soft_lutpair3";
begin
\m_axis_video_tdata1__23_carry\: unisim.vcomponents.CARRY4
     port map (
      CI => '0',
      CO(3) => \m_axis_video_tdata1__23_carry_n_0\,
      CO(2) => \m_axis_video_tdata1__23_carry_n_1\,
      CO(1) => \m_axis_video_tdata1__23_carry_n_2\,
      CO(0) => \m_axis_video_tdata1__23_carry_n_3\,
      CYINIT => '0',
      DI(3) => \m_axis_video_tdata1__23_carry_i_1_n_0\,
      DI(2) => \m_axis_video_tdata1__23_carry_i_2_n_0\,
      DI(1) => \m_axis_video_tdata1__23_carry_i_3_n_0\,
      DI(0) => '0',
      O(3 downto 0) => \NLW_m_axis_video_tdata1__23_carry_O_UNCONNECTED\(3 downto 0),
      S(3) => \m_axis_video_tdata1__23_carry_i_4_n_0\,
      S(2) => \m_axis_video_tdata1__23_carry_i_5_n_0\,
      S(1) => \m_axis_video_tdata1__23_carry_i_6_n_0\,
      S(0) => \m_axis_video_tdata1__23_carry_i_7_n_0\
    );
\m_axis_video_tdata1__23_carry__0\: unisim.vcomponents.CARRY4
     port map (
      CI => \m_axis_video_tdata1__23_carry_n_0\,
      CO(3 downto 2) => \NLW_m_axis_video_tdata1__23_carry__0_CO_UNCONNECTED\(3 downto 2),
      CO(1) => \m_axis_video_tdata1__23_carry__0_n_2\,
      CO(0) => \m_axis_video_tdata1__23_carry__0_n_3\,
      CYINIT => '0',
      DI(3 downto 2) => B"00",
      DI(1) => \m_axis_video_tdata1__23_carry__0_i_1_n_0\,
      DI(0) => \m_axis_video_tdata1__23_carry__0_i_2_n_0\,
      O(3 downto 0) => \NLW_m_axis_video_tdata1__23_carry__0_O_UNCONNECTED\(3 downto 0),
      S(3 downto 2) => B"00",
      S(1) => \m_axis_video_tdata1__23_carry__0_i_3_n_0\,
      S(0) => \m_axis_video_tdata1__23_carry__0_i_4_n_0\
    );
\m_axis_video_tdata1__23_carry__0_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"000017C0"
    )
        port map (
      I0 => \m_axis_video_tdata1_carry__1_n_7\,
      I1 => \m_axis_video_tdata1_carry__1_n_4\,
      I2 => \m_axis_video_tdata1_carry__1_n_6\,
      I3 => \m_axis_video_tdata1_carry__1_n_5\,
      I4 => \x_reg_n_0_[8]\,
      O => \m_axis_video_tdata1__23_carry__0_i_1_n_0\
    );
\m_axis_video_tdata1__23_carry__0_i_2\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"00009666"
    )
        port map (
      I0 => \m_axis_video_tdata1_carry__1_n_4\,
      I1 => \m_axis_video_tdata1_carry__1_n_6\,
      I2 => \m_axis_video_tdata1_carry__1_n_5\,
      I3 => \m_axis_video_tdata1_carry__1_n_7\,
      I4 => \x_reg_n_0_[7]\,
      O => \m_axis_video_tdata1__23_carry__0_i_2_n_0\
    );
\m_axis_video_tdata1__23_carry__0_i_3\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"0FA52DF0D20F5A0F"
    )
        port map (
      I0 => \x_reg_n_0_[8]\,
      I1 => \m_axis_video_tdata1_carry__1_n_7\,
      I2 => \x_reg_n_0_[9]\,
      I3 => \m_axis_video_tdata1_carry__1_n_5\,
      I4 => \m_axis_video_tdata1_carry__1_n_6\,
      I5 => \m_axis_video_tdata1_carry__1_n_4\,
      O => \m_axis_video_tdata1__23_carry__0_i_3_n_0\
    );
\m_axis_video_tdata1__23_carry__0_i_4\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"42D4BD2B2BD4D42B"
    )
        port map (
      I0 => \x_reg_n_0_[7]\,
      I1 => \m_axis_video_tdata1_carry__1_n_4\,
      I2 => \m_axis_video_tdata1_carry__1_n_6\,
      I3 => \m_axis_video_tdata1_carry__1_n_5\,
      I4 => \x_reg_n_0_[8]\,
      I5 => \m_axis_video_tdata1_carry__1_n_7\,
      O => \m_axis_video_tdata1__23_carry__0_i_4_n_0\
    );
\m_axis_video_tdata1__23_carry_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"6F"
    )
        port map (
      I0 => \m_axis_video_tdata1_carry__1_n_7\,
      I1 => \m_axis_video_tdata1_carry__1_n_5\,
      I2 => \x_reg_n_0_[6]\,
      O => \m_axis_video_tdata1__23_carry_i_1_n_0\
    );
\m_axis_video_tdata1__23_carry_i_2\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"2"
    )
        port map (
      I0 => \m_axis_video_tdata1_carry__1_n_6\,
      I1 => \x_reg_n_0_[5]\,
      O => \m_axis_video_tdata1__23_carry_i_2_n_0\
    );
\m_axis_video_tdata1__23_carry_i_3\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"B"
    )
        port map (
      I0 => \m_axis_video_tdata1_carry__1_n_7\,
      I1 => \x_reg_n_0_[4]\,
      O => \m_axis_video_tdata1__23_carry_i_3_n_0\
    );
\m_axis_video_tdata1__23_carry_i_4\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"9CC6633963399CC6"
    )
        port map (
      I0 => \x_reg_n_0_[6]\,
      I1 => \x_reg_n_0_[7]\,
      I2 => \m_axis_video_tdata1_carry__1_n_7\,
      I3 => \m_axis_video_tdata1_carry__1_n_5\,
      I4 => \m_axis_video_tdata1_carry__1_n_6\,
      I5 => \m_axis_video_tdata1_carry__1_n_4\,
      O => \m_axis_video_tdata1__23_carry_i_4_n_0\
    );
\m_axis_video_tdata1__23_carry_i_5\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"B44B4BB4"
    )
        port map (
      I0 => \x_reg_n_0_[5]\,
      I1 => \m_axis_video_tdata1_carry__1_n_6\,
      I2 => \x_reg_n_0_[6]\,
      I3 => \m_axis_video_tdata1_carry__1_n_7\,
      I4 => \m_axis_video_tdata1_carry__1_n_5\,
      O => \m_axis_video_tdata1__23_carry_i_5_n_0\
    );
\m_axis_video_tdata1__23_carry_i_6\: unisim.vcomponents.LUT4
    generic map(
      INIT => X"2DD2"
    )
        port map (
      I0 => \x_reg_n_0_[4]\,
      I1 => \m_axis_video_tdata1_carry__1_n_7\,
      I2 => \x_reg_n_0_[5]\,
      I3 => \m_axis_video_tdata1_carry__1_n_6\,
      O => \m_axis_video_tdata1__23_carry_i_6_n_0\
    );
\m_axis_video_tdata1__23_carry_i_7\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"6"
    )
        port map (
      I0 => \x_reg_n_0_[4]\,
      I1 => \m_axis_video_tdata1_carry__1_n_7\,
      O => \m_axis_video_tdata1__23_carry_i_7_n_0\
    );
m_axis_video_tdata1_carry: unisim.vcomponents.CARRY4
     port map (
      CI => '0',
      CO(3) => m_axis_video_tdata1_carry_n_0,
      CO(2) => m_axis_video_tdata1_carry_n_1,
      CO(1) => m_axis_video_tdata1_carry_n_2,
      CO(0) => m_axis_video_tdata1_carry_n_3,
      CYINIT => '0',
      DI(3) => \x_reg_n_0_[1]\,
      DI(2) => \x_reg_n_0_[0]\,
      DI(1 downto 0) => B"01",
      O(3 downto 0) => NLW_m_axis_video_tdata1_carry_O_UNCONNECTED(3 downto 0),
      S(3) => m_axis_video_tdata1_carry_i_1_n_0,
      S(2) => m_axis_video_tdata1_carry_i_2_n_0,
      S(1) => m_axis_video_tdata1_carry_i_3_n_0,
      S(0) => \x_reg_n_0_[0]\
    );
\m_axis_video_tdata1_carry__0\: unisim.vcomponents.CARRY4
     port map (
      CI => m_axis_video_tdata1_carry_n_0,
      CO(3) => \m_axis_video_tdata1_carry__0_n_0\,
      CO(2) => \m_axis_video_tdata1_carry__0_n_1\,
      CO(1) => \m_axis_video_tdata1_carry__0_n_2\,
      CO(0) => \m_axis_video_tdata1_carry__0_n_3\,
      CYINIT => '0',
      DI(3) => \x_reg_n_0_[5]\,
      DI(2) => \x_reg_n_0_[4]\,
      DI(1) => \x_reg_n_0_[3]\,
      DI(0) => \x_reg_n_0_[2]\,
      O(3 downto 0) => \NLW_m_axis_video_tdata1_carry__0_O_UNCONNECTED\(3 downto 0),
      S(3) => \m_axis_video_tdata1_carry__0_i_1_n_0\,
      S(2) => \m_axis_video_tdata1_carry__0_i_2_n_0\,
      S(1) => \m_axis_video_tdata1_carry__0_i_3_n_0\,
      S(0) => \m_axis_video_tdata1_carry__0_i_4_n_0\
    );
\m_axis_video_tdata1_carry__0_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"9"
    )
        port map (
      I0 => \x_reg_n_0_[5]\,
      I1 => \x_reg_n_0_[7]\,
      O => \m_axis_video_tdata1_carry__0_i_1_n_0\
    );
\m_axis_video_tdata1_carry__0_i_2\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"9"
    )
        port map (
      I0 => \x_reg_n_0_[4]\,
      I1 => \x_reg_n_0_[6]\,
      O => \m_axis_video_tdata1_carry__0_i_2_n_0\
    );
\m_axis_video_tdata1_carry__0_i_3\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"9"
    )
        port map (
      I0 => \x_reg_n_0_[3]\,
      I1 => \x_reg_n_0_[5]\,
      O => \m_axis_video_tdata1_carry__0_i_3_n_0\
    );
\m_axis_video_tdata1_carry__0_i_4\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"9"
    )
        port map (
      I0 => \x_reg_n_0_[2]\,
      I1 => \x_reg_n_0_[4]\,
      O => \m_axis_video_tdata1_carry__0_i_4_n_0\
    );
\m_axis_video_tdata1_carry__1\: unisim.vcomponents.CARRY4
     port map (
      CI => \m_axis_video_tdata1_carry__0_n_0\,
      CO(3) => \NLW_m_axis_video_tdata1_carry__1_CO_UNCONNECTED\(3),
      CO(2) => \m_axis_video_tdata1_carry__1_n_1\,
      CO(1) => \m_axis_video_tdata1_carry__1_n_2\,
      CO(0) => \m_axis_video_tdata1_carry__1_n_3\,
      CYINIT => '0',
      DI(3) => '0',
      DI(2) => \x_reg_n_0_[8]\,
      DI(1) => \x_reg_n_0_[7]\,
      DI(0) => \x_reg_n_0_[6]\,
      O(3) => \m_axis_video_tdata1_carry__1_n_4\,
      O(2) => \m_axis_video_tdata1_carry__1_n_5\,
      O(1) => \m_axis_video_tdata1_carry__1_n_6\,
      O(0) => \m_axis_video_tdata1_carry__1_n_7\,
      S(3) => \m_axis_video_tdata1_carry__1_i_1_n_0\,
      S(2) => \m_axis_video_tdata1_carry__1_i_2_n_0\,
      S(1) => \m_axis_video_tdata1_carry__1_i_3_n_0\,
      S(0) => \m_axis_video_tdata1_carry__1_i_4_n_0\
    );
\m_axis_video_tdata1_carry__1_i_1\: unisim.vcomponents.LUT1
    generic map(
      INIT => X"1"
    )
        port map (
      I0 => \x_reg_n_0_[9]\,
      O => \m_axis_video_tdata1_carry__1_i_1_n_0\
    );
\m_axis_video_tdata1_carry__1_i_2\: unisim.vcomponents.LUT1
    generic map(
      INIT => X"1"
    )
        port map (
      I0 => \x_reg_n_0_[8]\,
      O => \m_axis_video_tdata1_carry__1_i_2_n_0\
    );
\m_axis_video_tdata1_carry__1_i_3\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"9"
    )
        port map (
      I0 => \x_reg_n_0_[7]\,
      I1 => \x_reg_n_0_[9]\,
      O => \m_axis_video_tdata1_carry__1_i_3_n_0\
    );
\m_axis_video_tdata1_carry__1_i_4\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"9"
    )
        port map (
      I0 => \x_reg_n_0_[6]\,
      I1 => \x_reg_n_0_[8]\,
      O => \m_axis_video_tdata1_carry__1_i_4_n_0\
    );
m_axis_video_tdata1_carry_i_1: unisim.vcomponents.LUT2
    generic map(
      INIT => X"9"
    )
        port map (
      I0 => \x_reg_n_0_[1]\,
      I1 => \x_reg_n_0_[3]\,
      O => m_axis_video_tdata1_carry_i_1_n_0
    );
m_axis_video_tdata1_carry_i_2: unisim.vcomponents.LUT2
    generic map(
      INIT => X"9"
    )
        port map (
      I0 => \x_reg_n_0_[0]\,
      I1 => \x_reg_n_0_[2]\,
      O => m_axis_video_tdata1_carry_i_2_n_0
    );
m_axis_video_tdata1_carry_i_3: unisim.vcomponents.LUT1
    generic map(
      INIT => X"1"
    )
        port map (
      I0 => \x_reg_n_0_[1]\,
      O => m_axis_video_tdata1_carry_i_3_n_0
    );
\m_axis_video_tdata[0]_INST_0\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"00FF00FFEF04BB44"
    )
        port map (
      I0 => \x_reg_n_0_[9]\,
      I1 => \m_axis_video_tdata1_carry__1_n_4\,
      I2 => \m_axis_video_tdata1_carry__1_n_6\,
      I3 => \m_axis_video_tdata1_carry__1_n_7\,
      I4 => \m_axis_video_tdata1_carry__1_n_5\,
      I5 => \m_axis_video_tdata1__23_carry__0_n_2\,
      O => m_axis_video_tdata(0)
    );
\m_axis_video_tdata[16]_INST_0\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"0F0F0F0FE00FB40F"
    )
        port map (
      I0 => \x_reg_n_0_[9]\,
      I1 => \m_axis_video_tdata1_carry__1_n_4\,
      I2 => \m_axis_video_tdata1_carry__1_n_6\,
      I3 => \m_axis_video_tdata1_carry__1_n_7\,
      I4 => \m_axis_video_tdata1_carry__1_n_5\,
      I5 => \m_axis_video_tdata1__23_carry__0_n_2\,
      O => m_axis_video_tdata(2)
    );
\m_axis_video_tdata[8]_INST_0\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"6333633373332333"
    )
        port map (
      I0 => \m_axis_video_tdata1__23_carry__0_n_2\,
      I1 => \m_axis_video_tdata1_carry__1_n_5\,
      I2 => \m_axis_video_tdata1_carry__1_n_7\,
      I3 => \m_axis_video_tdata1_carry__1_n_6\,
      I4 => \m_axis_video_tdata1_carry__1_n_4\,
      I5 => \x_reg_n_0_[9]\,
      O => m_axis_video_tdata(1)
    );
m_axis_video_tlast_INST_0: unisim.vcomponents.LUT5
    generic map(
      INIT => X"00040000"
    )
        port map (
      I0 => m_axis_video_tlast_INST_0_i_1_n_0,
      I1 => \x_reg_n_0_[6]\,
      I2 => \x_reg_n_0_[7]\,
      I3 => \x_reg_n_0_[8]\,
      I4 => \x_reg_n_0_[9]\,
      O => m_axis_video_tlast
    );
m_axis_video_tlast_INST_0_i_1: unisim.vcomponents.LUT6
    generic map(
      INIT => X"7FFFFFFFFFFFFFFF"
    )
        port map (
      I0 => \x_reg_n_0_[4]\,
      I1 => \x_reg_n_0_[2]\,
      I2 => \x_reg_n_0_[0]\,
      I3 => \x_reg_n_0_[1]\,
      I4 => \x_reg_n_0_[3]\,
      I5 => \x_reg_n_0_[5]\,
      O => m_axis_video_tlast_INST_0_i_1_n_0
    );
\m_axis_video_tuser[0]_INST_0\: unisim.vcomponents.LUT4
    generic map(
      INIT => X"0800"
    )
        port map (
      I0 => \m_axis_video_tuser[0]_INST_0_i_1_n_0\,
      I1 => \m_axis_video_tuser[0]_INST_0_i_2_n_0\,
      I2 => \y_reg_n_0_[0]\,
      I3 => \m_axis_video_tuser[0]_INST_0_i_3_n_0\,
      O => m_axis_video_tuser(0)
    );
\m_axis_video_tuser[0]_INST_0_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"0000000000000001"
    )
        port map (
      I0 => \x_reg_n_0_[0]\,
      I1 => \x_reg_n_0_[1]\,
      I2 => \y_reg_n_0_[7]\,
      I3 => \y_reg_n_0_[8]\,
      I4 => \x_reg_n_0_[3]\,
      I5 => \x_reg_n_0_[2]\,
      O => \m_axis_video_tuser[0]_INST_0_i_1_n_0\
    );
\m_axis_video_tuser[0]_INST_0_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"0000000000000001"
    )
        port map (
      I0 => \y_reg_n_0_[3]\,
      I1 => \y_reg_n_0_[4]\,
      I2 => \y_reg_n_0_[1]\,
      I3 => \y_reg_n_0_[2]\,
      I4 => \y_reg_n_0_[6]\,
      I5 => \y_reg_n_0_[5]\,
      O => \m_axis_video_tuser[0]_INST_0_i_2_n_0\
    );
\m_axis_video_tuser[0]_INST_0_i_3\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"0000000000000001"
    )
        port map (
      I0 => \x_reg_n_0_[6]\,
      I1 => \x_reg_n_0_[7]\,
      I2 => \x_reg_n_0_[4]\,
      I3 => \x_reg_n_0_[5]\,
      I4 => \x_reg_n_0_[9]\,
      I5 => \x_reg_n_0_[8]\,
      O => \m_axis_video_tuser[0]_INST_0_i_3_n_0\
    );
\x[0]_i_1\: unisim.vcomponents.LUT1
    generic map(
      INIT => X"1"
    )
        port map (
      I0 => \x_reg_n_0_[0]\,
      O => x(0)
    );
\x[1]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"6"
    )
        port map (
      I0 => \x_reg_n_0_[0]\,
      I1 => \x_reg_n_0_[1]\,
      O => x(1)
    );
\x[2]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"78"
    )
        port map (
      I0 => \x_reg_n_0_[1]\,
      I1 => \x_reg_n_0_[0]\,
      I2 => \x_reg_n_0_[2]\,
      O => x(2)
    );
\x[3]_i_1\: unisim.vcomponents.LUT4
    generic map(
      INIT => X"7F80"
    )
        port map (
      I0 => \x_reg_n_0_[2]\,
      I1 => \x_reg_n_0_[0]\,
      I2 => \x_reg_n_0_[1]\,
      I3 => \x_reg_n_0_[3]\,
      O => x(3)
    );
\x[4]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"7FFF8000"
    )
        port map (
      I0 => \x_reg_n_0_[3]\,
      I1 => \x_reg_n_0_[1]\,
      I2 => \x_reg_n_0_[0]\,
      I3 => \x_reg_n_0_[2]\,
      I4 => \x_reg_n_0_[4]\,
      O => x(4)
    );
\x[5]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"7FFFFFFF80000000"
    )
        port map (
      I0 => \x_reg_n_0_[4]\,
      I1 => \x_reg_n_0_[2]\,
      I2 => \x_reg_n_0_[0]\,
      I3 => \x_reg_n_0_[1]\,
      I4 => \x_reg_n_0_[3]\,
      I5 => \x_reg_n_0_[5]\,
      O => x(5)
    );
\x[6]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"9"
    )
        port map (
      I0 => m_axis_video_tlast_INST_0_i_1_n_0,
      I1 => \x_reg_n_0_[6]\,
      O => x(6)
    );
\x[7]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"BBBB4404"
    )
        port map (
      I0 => m_axis_video_tlast_INST_0_i_1_n_0,
      I1 => \x_reg_n_0_[6]\,
      I2 => \x_reg_n_0_[9]\,
      I3 => \x_reg_n_0_[8]\,
      I4 => \x_reg_n_0_[7]\,
      O => x(7)
    );
\x[8]_i_1\: unisim.vcomponents.LUT4
    generic map(
      INIT => X"BF40"
    )
        port map (
      I0 => m_axis_video_tlast_INST_0_i_1_n_0,
      I1 => \x_reg_n_0_[6]\,
      I2 => \x_reg_n_0_[7]\,
      I3 => \x_reg_n_0_[8]\,
      O => x(8)
    );
\x[9]_i_1\: unisim.vcomponents.LUT1
    generic map(
      INIT => X"1"
    )
        port map (
      I0 => aresetn,
      O => p_0_in
    );
\x[9]_i_2\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"B4F0F0B0"
    )
        port map (
      I0 => m_axis_video_tlast_INST_0_i_1_n_0,
      I1 => \x_reg_n_0_[6]\,
      I2 => \x_reg_n_0_[9]\,
      I3 => \x_reg_n_0_[8]\,
      I4 => \x_reg_n_0_[7]\,
      O => x(9)
    );
\x_reg[0]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => m_axis_video_tready,
      D => x(0),
      Q => \x_reg_n_0_[0]\,
      R => p_0_in
    );
\x_reg[1]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => m_axis_video_tready,
      D => x(1),
      Q => \x_reg_n_0_[1]\,
      R => p_0_in
    );
\x_reg[2]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => m_axis_video_tready,
      D => x(2),
      Q => \x_reg_n_0_[2]\,
      R => p_0_in
    );
\x_reg[3]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => m_axis_video_tready,
      D => x(3),
      Q => \x_reg_n_0_[3]\,
      R => p_0_in
    );
\x_reg[4]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => m_axis_video_tready,
      D => x(4),
      Q => \x_reg_n_0_[4]\,
      R => p_0_in
    );
\x_reg[5]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => m_axis_video_tready,
      D => x(5),
      Q => \x_reg_n_0_[5]\,
      R => p_0_in
    );
\x_reg[6]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => m_axis_video_tready,
      D => x(6),
      Q => \x_reg_n_0_[6]\,
      R => p_0_in
    );
\x_reg[7]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => m_axis_video_tready,
      D => x(7),
      Q => \x_reg_n_0_[7]\,
      R => p_0_in
    );
\x_reg[8]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => m_axis_video_tready,
      D => x(8),
      Q => \x_reg_n_0_[8]\,
      R => p_0_in
    );
\x_reg[9]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => m_axis_video_tready,
      D => x(9),
      Q => \x_reg_n_0_[9]\,
      R => p_0_in
    );
\y[0]_i_1\: unisim.vcomponents.LUT1
    generic map(
      INIT => X"1"
    )
        port map (
      I0 => \y_reg_n_0_[0]\,
      O => y(0)
    );
\y[1]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"5A5A5A5A5A5A5A1A"
    )
        port map (
      I0 => \y_reg_n_0_[1]\,
      I1 => \y_reg_n_0_[6]\,
      I2 => \y_reg_n_0_[0]\,
      I3 => \y[1]_i_2_n_0\,
      I4 => \y[1]_i_3_n_0\,
      I5 => \y_reg_n_0_[5]\,
      O => y(1)
    );
\y[1]_i_2\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"7"
    )
        port map (
      I0 => \y_reg_n_0_[7]\,
      I1 => \y_reg_n_0_[8]\,
      O => \y[1]_i_2_n_0\
    );
\y[1]_i_3\: unisim.vcomponents.LUT4
    generic map(
      INIT => X"7FFF"
    )
        port map (
      I0 => \y_reg_n_0_[3]\,
      I1 => \y_reg_n_0_[4]\,
      I2 => \y_reg_n_0_[1]\,
      I3 => \y_reg_n_0_[2]\,
      O => \y[1]_i_3_n_0\
    );
\y[2]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"78"
    )
        port map (
      I0 => \y_reg_n_0_[1]\,
      I1 => \y_reg_n_0_[0]\,
      I2 => \y_reg_n_0_[2]\,
      O => y(2)
    );
\y[3]_i_1\: unisim.vcomponents.LUT4
    generic map(
      INIT => X"7F80"
    )
        port map (
      I0 => \y_reg_n_0_[2]\,
      I1 => \y_reg_n_0_[0]\,
      I2 => \y_reg_n_0_[1]\,
      I3 => \y_reg_n_0_[3]\,
      O => y(3)
    );
\y[4]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"7FFF8000"
    )
        port map (
      I0 => \y_reg_n_0_[3]\,
      I1 => \y_reg_n_0_[1]\,
      I2 => \y_reg_n_0_[0]\,
      I3 => \y_reg_n_0_[2]\,
      I4 => \y_reg_n_0_[4]\,
      O => y(4)
    );
\y[5]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAA1555"
    )
        port map (
      I0 => \y[8]_i_3_n_0\,
      I1 => \y_reg_n_0_[6]\,
      I2 => \y_reg_n_0_[7]\,
      I3 => \y_reg_n_0_[8]\,
      I4 => \y_reg_n_0_[5]\,
      O => y(5)
    );
\y[6]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"FF0015AA"
    )
        port map (
      I0 => \y_reg_n_0_[5]\,
      I1 => \y_reg_n_0_[8]\,
      I2 => \y_reg_n_0_[7]\,
      I3 => \y_reg_n_0_[6]\,
      I4 => \y[8]_i_3_n_0\,
      O => y(6)
    );
\y[7]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"F01CF0F0"
    )
        port map (
      I0 => \y_reg_n_0_[8]\,
      I1 => \y_reg_n_0_[5]\,
      I2 => \y_reg_n_0_[7]\,
      I3 => \y[8]_i_3_n_0\,
      I4 => \y_reg_n_0_[6]\,
      O => y(7)
    );
\y[8]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"0000000004000000"
    )
        port map (
      I0 => m_axis_video_tlast_INST_0_i_1_n_0,
      I1 => \x_reg_n_0_[6]\,
      I2 => \x_reg_n_0_[8]\,
      I3 => \x_reg_n_0_[9]\,
      I4 => m_axis_video_tready,
      I5 => \x_reg_n_0_[7]\,
      O => \y[8]_i_1_n_0\
    );
\y[8]_i_2\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"DFDF2000"
    )
        port map (
      I0 => \y_reg_n_0_[6]\,
      I1 => \y[8]_i_3_n_0\,
      I2 => \y_reg_n_0_[7]\,
      I3 => \y_reg_n_0_[5]\,
      I4 => \y_reg_n_0_[8]\,
      O => y(8)
    );
\y[8]_i_3\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"7FFFFFFF"
    )
        port map (
      I0 => \y_reg_n_0_[3]\,
      I1 => \y_reg_n_0_[1]\,
      I2 => \y_reg_n_0_[0]\,
      I3 => \y_reg_n_0_[2]\,
      I4 => \y_reg_n_0_[4]\,
      O => \y[8]_i_3_n_0\
    );
\y_reg[0]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => \y[8]_i_1_n_0\,
      D => y(0),
      Q => \y_reg_n_0_[0]\,
      R => p_0_in
    );
\y_reg[1]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => \y[8]_i_1_n_0\,
      D => y(1),
      Q => \y_reg_n_0_[1]\,
      R => p_0_in
    );
\y_reg[2]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => \y[8]_i_1_n_0\,
      D => y(2),
      Q => \y_reg_n_0_[2]\,
      R => p_0_in
    );
\y_reg[3]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => \y[8]_i_1_n_0\,
      D => y(3),
      Q => \y_reg_n_0_[3]\,
      R => p_0_in
    );
\y_reg[4]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => \y[8]_i_1_n_0\,
      D => y(4),
      Q => \y_reg_n_0_[4]\,
      R => p_0_in
    );
\y_reg[5]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => \y[8]_i_1_n_0\,
      D => y(5),
      Q => \y_reg_n_0_[5]\,
      R => p_0_in
    );
\y_reg[6]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => \y[8]_i_1_n_0\,
      D => y(6),
      Q => \y_reg_n_0_[6]\,
      R => p_0_in
    );
\y_reg[7]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => \y[8]_i_1_n_0\,
      D => y(7),
      Q => \y_reg_n_0_[7]\,
      R => p_0_in
    );
\y_reg[8]\: unisim.vcomponents.FDRE
     port map (
      C => aclk,
      CE => \y[8]_i_1_n_0\,
      D => y(8),
      Q => \y_reg_n_0_[8]\,
      R => p_0_in
    );
end STRUCTURE;
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity HDMI_BLOCK_hdmi_axi_test_source_0_0 is
  port (
    aclk : in STD_LOGIC;
    aresetn : in STD_LOGIC;
    m_axis_video_tdata : out STD_LOGIC_VECTOR ( 23 downto 0 );
    m_axis_video_tvalid : out STD_LOGIC;
    m_axis_video_tready : in STD_LOGIC;
    m_axis_video_tlast : out STD_LOGIC;
    m_axis_video_tuser : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
  attribute NotValidForBitStream : boolean;
  attribute NotValidForBitStream of HDMI_BLOCK_hdmi_axi_test_source_0_0 : entity is true;
  attribute CHECK_LICENSE_TYPE : string;
  attribute CHECK_LICENSE_TYPE of HDMI_BLOCK_hdmi_axi_test_source_0_0 : entity is "HDMI_BLOCK_hdmi_axi_test_source_0_0,hdmi_axi_test_source,{}";
  attribute DowngradeIPIdentifiedWarnings : string;
  attribute DowngradeIPIdentifiedWarnings of HDMI_BLOCK_hdmi_axi_test_source_0_0 : entity is "yes";
  attribute IP_DEFINITION_SOURCE : string;
  attribute IP_DEFINITION_SOURCE of HDMI_BLOCK_hdmi_axi_test_source_0_0 : entity is "module_ref";
  attribute X_CORE_INFO : string;
  attribute X_CORE_INFO of HDMI_BLOCK_hdmi_axi_test_source_0_0 : entity is "hdmi_axi_test_source,Vivado 2026.1";
end HDMI_BLOCK_hdmi_axi_test_source_0_0;

architecture STRUCTURE of HDMI_BLOCK_hdmi_axi_test_source_0_0 is
  signal \^aresetn\ : STD_LOGIC;
  signal \^m_axis_video_tdata\ : STD_LOGIC_VECTOR ( 16 downto 0 );
  attribute X_INTERFACE_INFO : string;
  attribute X_INTERFACE_INFO of aclk : signal is "xilinx.com:signal:clock:1.0 aclk CLK";
  attribute X_INTERFACE_MODE : string;
  attribute X_INTERFACE_MODE of aclk : signal is "slave";
  attribute X_INTERFACE_PARAMETER : string;
  attribute X_INTERFACE_PARAMETER of aclk : signal is "XIL_INTERFACENAME aclk, ASSOCIATED_BUSIF m_axis_video, ASSOCIATED_RESET aresetn, FREQ_HZ 25200000, FREQ_TOLERANCE_HZ 0, PHASE 0.0, CLK_DOMAIN /clk_wiz_0_clk_out1, INSERT_VIP 0";
  attribute X_INTERFACE_INFO of aresetn : signal is "xilinx.com:signal:reset:1.0 aresetn RST";
  attribute X_INTERFACE_MODE of aresetn : signal is "slave";
  attribute X_INTERFACE_PARAMETER of aresetn : signal is "XIL_INTERFACENAME aresetn, POLARITY ACTIVE_LOW, INSERT_VIP 0";
  attribute X_INTERFACE_INFO of m_axis_video_tlast : signal is "xilinx.com:interface:axis:1.0 m_axis_video TLAST";
  attribute X_INTERFACE_INFO of m_axis_video_tready : signal is "xilinx.com:interface:axis:1.0 m_axis_video TREADY";
  attribute X_INTERFACE_INFO of m_axis_video_tvalid : signal is "xilinx.com:interface:axis:1.0 m_axis_video TVALID";
  attribute X_INTERFACE_INFO of m_axis_video_tdata : signal is "xilinx.com:interface:axis:1.0 m_axis_video TDATA";
  attribute X_INTERFACE_MODE of m_axis_video_tdata : signal is "master";
  attribute X_INTERFACE_PARAMETER of m_axis_video_tdata : signal is "XIL_INTERFACENAME m_axis_video, TDATA_NUM_BYTES 3, TDEST_WIDTH 0, TID_WIDTH 0, TUSER_WIDTH 1, HAS_TREADY 1, HAS_TSTRB 0, HAS_TKEEP 0, HAS_TLAST 1, FREQ_HZ 25200000, PHASE 0.0, CLK_DOMAIN /clk_wiz_0_clk_out1, LAYERED_METADATA undef, INSERT_VIP 0";
  attribute X_INTERFACE_INFO of m_axis_video_tuser : signal is "xilinx.com:interface:axis:1.0 m_axis_video TUSER";
begin
  \^aresetn\ <= aresetn;
  m_axis_video_tdata(23) <= \^m_axis_video_tdata\(16);
  m_axis_video_tdata(22) <= \^m_axis_video_tdata\(16);
  m_axis_video_tdata(21) <= \^m_axis_video_tdata\(16);
  m_axis_video_tdata(20) <= \^m_axis_video_tdata\(16);
  m_axis_video_tdata(19) <= \^m_axis_video_tdata\(16);
  m_axis_video_tdata(18) <= \^m_axis_video_tdata\(16);
  m_axis_video_tdata(17) <= \^m_axis_video_tdata\(16);
  m_axis_video_tdata(16) <= \^m_axis_video_tdata\(16);
  m_axis_video_tdata(15) <= \^m_axis_video_tdata\(8);
  m_axis_video_tdata(14) <= \^m_axis_video_tdata\(8);
  m_axis_video_tdata(13) <= \^m_axis_video_tdata\(8);
  m_axis_video_tdata(12) <= \^m_axis_video_tdata\(8);
  m_axis_video_tdata(11) <= \^m_axis_video_tdata\(8);
  m_axis_video_tdata(10) <= \^m_axis_video_tdata\(8);
  m_axis_video_tdata(9) <= \^m_axis_video_tdata\(8);
  m_axis_video_tdata(8) <= \^m_axis_video_tdata\(8);
  m_axis_video_tdata(7) <= \^m_axis_video_tdata\(0);
  m_axis_video_tdata(6) <= \^m_axis_video_tdata\(0);
  m_axis_video_tdata(5) <= \^m_axis_video_tdata\(0);
  m_axis_video_tdata(4) <= \^m_axis_video_tdata\(0);
  m_axis_video_tdata(3) <= \^m_axis_video_tdata\(0);
  m_axis_video_tdata(2) <= \^m_axis_video_tdata\(0);
  m_axis_video_tdata(1) <= \^m_axis_video_tdata\(0);
  m_axis_video_tdata(0) <= \^m_axis_video_tdata\(0);
  m_axis_video_tvalid <= \^aresetn\;
inst: entity work.HDMI_BLOCK_hdmi_axi_test_source_0_0_hdmi_axi_test_source
     port map (
      aclk => aclk,
      aresetn => \^aresetn\,
      m_axis_video_tdata(2) => \^m_axis_video_tdata\(16),
      m_axis_video_tdata(1) => \^m_axis_video_tdata\(8),
      m_axis_video_tdata(0) => \^m_axis_video_tdata\(0),
      m_axis_video_tlast => m_axis_video_tlast,
      m_axis_video_tready => m_axis_video_tready,
      m_axis_video_tuser(0) => m_axis_video_tuser(0)
    );
end STRUCTURE;
