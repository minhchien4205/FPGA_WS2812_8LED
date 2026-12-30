
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_ws2812_ip is
end tb_ws2812_ip;

architecture Behavioral of tb_ws2812_ip is

    constant CLK_PERIOD : time := 10 ns;

    -- Clock and Reset
    signal clk    : std_logic := '0';
    signal resetn : std_logic := '0';

    -- AXI Write Address Channel
    signal awaddr  : std_logic_vector(5 downto 0)
                     := (others => '0');
    signal awprot  : std_logic_vector(2 downto 0)
                     := (others => '0');
    signal awvalid : std_logic := '0';
    signal awready : std_logic;

    -- AXI Write Data Channel
    signal wdata   : std_logic_vector(31 downto 0)
                     := (others => '0');
    signal wstrb   : std_logic_vector(3 downto 0)
                     := (others => '0');
    signal wvalid  : std_logic := '0';
    signal wready  : std_logic;

    -- AXI Write Response Channel
    signal bresp   : std_logic_vector(1 downto 0);
    signal bvalid  : std_logic;
    signal bready  : std_logic := '0';

    -- AXI Read Address Channel
    signal araddr  : std_logic_vector(5 downto 0)
                     := (others => '0');
    signal arprot  : std_logic_vector(2 downto 0)
                     := (others => '0');
    signal arvalid : std_logic := '0';
    signal arready : std_logic;

    -- AXI Read Data Channel
    signal rdata   : std_logic_vector(31 downto 0);
    signal rresp   : std_logic_vector(1 downto 0);
    signal rvalid  : std_logic;
    signal rready  : std_logic := '0';

    -- WS2812 Output
    signal ws_data : std_logic;

begin

    -- Clock generation
    clk <= not clk after CLK_PERIOD / 2;

    -- Device Under Test
    DUT : entity work.ws2812_v1_0
        generic map (
            C_S00_AXI_DATA_WIDTH => 32,
            C_S00_AXI_ADDR_WIDTH => 6
        )
        port map (
            ws_data         => ws_data,

            s00_axi_aclk    => clk,
            s00_axi_aresetn => resetn,

            s00_axi_awaddr  => awaddr,
            s00_axi_awprot  => awprot,
            s00_axi_awvalid => awvalid,
            s00_axi_awready => awready,

            s00_axi_wdata   => wdata,
            s00_axi_wstrb   => wstrb,
            s00_axi_wvalid  => wvalid,
            s00_axi_wready  => wready,

            s00_axi_bresp   => bresp,
            s00_axi_bvalid  => bvalid,
            s00_axi_bready  => bready,

            s00_axi_araddr  => araddr,
            s00_axi_arprot  => arprot,
            s00_axi_arvalid => arvalid,
            s00_axi_arready => arready,

            s00_axi_rdata   => rdata,
            s00_axi_rresp   => rresp,
            s00_axi_rvalid  => rvalid,
            s00_axi_rready  => rready
        );

    stim_proc : process

        ----------------------------------------
        -- AXI WRITE PROCEDURE
        ----------------------------------------
        procedure axi_write (
            constant addr : in natural;
            constant data : in std_logic_vector(31 downto 0)
        ) is
            variable aw_done : boolean := false;
            variable w_done  : boolean := false;
        begin

            awaddr <= std_logic_vector(
                          to_unsigned(addr, awaddr'length));

            awvalid <= '1';

            wdata  <= data;
            wstrb  <= "1111";
            wvalid <= '1';

            bready <= '0';

            for i in 1 to 100 loop

                wait until rising_edge(clk);

                if awvalid = '1' and awready = '1' then
                    awvalid <= '0';
                    aw_done := true;
                end if;

                if wvalid = '1' and wready = '1' then
                    wvalid <= '0';
                    w_done := true;
                end if;

                exit when aw_done and w_done;

            end loop;

            assert aw_done and w_done
                report "AXI WRITE HANDSHAKE TIMEOUT"
                severity failure;

            bready <= '1';

            wait until rising_edge(clk)
                and bvalid = '1' for 1 us;

            assert bvalid = '1'
                report "AXI WRITE RESPONSE TIMEOUT"
                severity failure;

            assert bresp = "00"
                report "AXI WRITE RESPONSE ERROR"
                severity failure;

            bready <= '0';
            wstrb  <= "0000";

            report "AXI WRITE PASS - Address: "
                   & integer'image(addr)
                   severity note;

            wait for 100 ns;

        end procedure;

        ----------------------------------------
        -- AXI READ PROCEDURE
        ----------------------------------------
        procedure axi_read (
            constant addr : in natural;
            constant expected_data :
                in std_logic_vector(31 downto 0)
        ) is
            variable ar_done : boolean := false;
            variable r_done  : boolean := false;
            variable read_value :
                std_logic_vector(31 downto 0);
        begin

            -- Send read address
            araddr <= std_logic_vector(
                          to_unsigned(addr, araddr'length));

            arvalid <= '1';
            rready  <= '0';

            -- Wait for address handshake
            for i in 1 to 100 loop

                wait until rising_edge(clk);

                if arvalid = '1' and arready = '1' then
                    arvalid <= '0';
                    ar_done := true;
                    exit;
                end if;

            end loop;

            assert ar_done
                report "AXI READ ADDRESS TIMEOUT"
                severity failure;

            -- Accept read data
            rready <= '1';

            for i in 1 to 100 loop

                wait until rising_edge(clk);

                if rvalid = '1' and rready = '1' then

                    read_value := rdata;

                    assert rresp = "00"
                        report "AXI READ RESPONSE ERROR"
                        severity failure;

                    r_done := true;
                    exit;

                end if;

            end loop;

            assert r_done
                report "AXI READ DATA TIMEOUT"
                severity failure;

            rready <= '0';

            -- Compare actual and expected data
            assert read_value = expected_data
                report "AXI READ DATA MISMATCH - Address: "
                       & integer'image(addr)
                severity failure;

            report "AXI READ PASS - Address: "
                   & integer'image(addr)
                   severity note;

            wait for 100 ns;

        end procedure;

    begin

        ----------------------------------------
        -- SYSTEM RESET
        ----------------------------------------
        resetn <= '0';
        wait for 100 ns;

        resetn <= '1';

        wait for 310 us;

        ----------------------------------------
        -- TEST 1: AXI WRITE
        ----------------------------------------
        report "START AXI WRITE TEST"
            severity note;

        axi_write(16#08#, x"0000FF00");
        axi_write(16#0C#, x"00FF0000");
        axi_write(16#10#, x"000000FF");
        axi_write(16#14#, x"00FFFF00");
        axi_write(16#18#, x"00FF00FF");
        axi_write(16#1C#, x"0000FFFF");
        axi_write(16#20#, x"00FFFFFF");
        axi_write(16#24#, x"00000000");

        report "ALL AXI WRITE TRANSACTIONS COMPLETED"
            severity note;

        wait for 1 us;

        ----------------------------------------
        -- TEST 2: AXI READ LED REGISTERS
        ----------------------------------------
        report "START AXI READ TEST"
            severity note;

        axi_read(16#08#, x"0000FF00");
        axi_read(16#0C#, x"00FF0000");
        axi_read(16#10#, x"000000FF");
        axi_read(16#14#, x"00FFFF00");
        axi_read(16#18#, x"00FF00FF");
        axi_read(16#1C#, x"0000FFFF");
        axi_read(16#20#, x"00FFFFFF");
        axi_read(16#24#, x"00000000");

        report "ALL LED REGISTER READ TESTS PASSED"
            severity note;

        ----------------------------------------
        -- TEST 3: READ STATUS REGISTER
        ----------------------------------------
        axi_read(16#04#, x"00000000");

        report "STATUS REGISTER PASS - BUSY = 0"
            severity note;

       
        report "ALL AXI READ TESTS PASSED"
            severity note;

        ----------------------------------------
        -- TEST 4: WS2812 START AND BUSY
        ----------------------------------------

        wait for 1 us;

        report "START WS2812 FUNCTIONAL TEST"
            severity note;

        -- Check BUSY before START
        axi_read(16#04#, x"00000000");

        report "BEFORE START: BUSY = 0"
            severity note;

        -- Start WS2812 transmission
        axi_write(16#00#, x"00000001");

        report "START COMMAND SENT"
            severity note;

        -- Check BUSY during transmission
        axi_read(16#04#, x"00000001");

        report "TRANSMISSION: BUSY = 1"
            severity note;

        ----------------------------------------
        -- TEST 5: CHECK BUSY DURING RESET_LOW
        ----------------------------------------

        wait for 250 us;

        axi_read(16#04#, x"00000001");

        report "RESET_LOW: BUSY = 1"
            severity note;

        ----------------------------------------
        -- TEST 6: CHECK TRANSMISSION COMPLETE
        ----------------------------------------

        wait for 300 us;

        axi_read(16#04#, x"00000000");

        report "TRANSMISSION COMPLETE: BUSY = 0"
            severity note;

        assert ws_data = '0'
            report "WS2812 OUTPUT IDLE ERROR"
            severity failure;

        report "WS2812 OUTPUT IDLE PASS"
            severity note;

        report "ALL WS2812 FUNCTIONAL TESTS PASSED"
            severity note;

        wait;

    end process;

end Behavioral;

