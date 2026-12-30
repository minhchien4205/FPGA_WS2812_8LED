
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_ws2812_core is
end tb_ws2812_core;

architecture Behavioral of tb_ws2812_core is

    signal clk      : STD_LOGIC := '0';
    signal resetn   : STD_LOGIC := '0';
    signal start    : STD_LOGIC := '0';

    signal led_data : STD_LOGIC_VECTOR(191 downto 0)
                      := (others => '0');

    signal busy     : STD_LOGIC;
    signal ws_data  : STD_LOGIC;

begin

    uut: entity work.ws2812_core
        port map (
            clk      => clk,
            resetn   => resetn,
            start    => start,
            led_data => led_data,
            busy     => busy,
            ws_data  => ws_data
        );

    clk <= not clk after 5 ns;

    stimulus: process
    begin

        resetn <= '0';
        wait for 100 ns;

        resetn <= '1';

        wait until busy = '0';

        led_data <=
            x"00FF00" &  -- LED 1: Red
            x"FF0000" &  -- LED 2: Green
            x"0000FF" &  -- LED 3: Blue
            x"FFFF00" &  -- LED 4: Yellow
            x"FF00FF" &  -- LED 5: Cyan
            x"00FFFF" &  -- LED 6: Magenta
            x"FFFFFF" &  -- LED 7: White
            x"000000";   -- LED 8: OFF

        wait for 20 ns;

        start <= '1';
        wait for 10 ns;
        start <= '0';

        wait until busy = '0';

        wait;

    end process;

end Behavioral;
