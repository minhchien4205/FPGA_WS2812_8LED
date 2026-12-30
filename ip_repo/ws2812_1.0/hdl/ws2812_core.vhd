
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ws2812_core is
    Port (
        clk       : in  STD_LOGIC;
        resetn    : in  STD_LOGIC;
        start     : in  STD_LOGIC;
        led_data  : in  STD_LOGIC_VECTOR(191 downto 0);
        busy      : out STD_LOGIC;
        ws_data   : out STD_LOGIC
    );
end ws2812_core;

architecture Behavioral of ws2812_core is

    constant T0H : integer := 40;
    constant T0L : integer := 85;
    constant T1H : integer := 80;
    constant T1L : integer := 45;

    constant TRESET : integer := 30000;

    type state_type is (
        IDLE,
        SEND_HIGH,
        SEND_LOW,
        RESET_LOW
    );

    signal state : state_type := RESET_LOW;

    signal data_reg : STD_LOGIC_VECTOR(191 downto 0)
                      := (others => '0');

    signal bit_index : integer range 0 to 191 := 191;

    signal counter : integer range 0 to TRESET-1 := 0;

    signal high_time : integer range 40 to 80;
    signal low_time  : integer range 45 to 85;

begin

    high_time <= T1H when data_reg(bit_index) = '1'
                 else T0H;

    low_time <= T1L when data_reg(bit_index) = '1'
                else T0L;

    busy <= '0' when state = IDLE else '1';

    ws_data <= '1' when state = SEND_HIGH else '0';

    process(clk)
    begin
        if rising_edge(clk) then

        if resetn = '0' then

                state <= RESET_LOW;
                counter <= 0;
                bit_index <= 191;
                data_reg <= (others => '0');

         else

                case state is

                    when IDLE =>

                        counter <= 0;

                        if start = '1' then

                            data_reg <= led_data;
                            bit_index <= 191;
                            state <= SEND_HIGH;

                        end if;

                    when SEND_HIGH =>

                        if counter = high_time - 1 then

                            counter <= 0;
                            state <= SEND_LOW;

                        else

                            counter <= counter + 1;

                        end if;

                    when SEND_LOW =>

                        if counter = low_time - 1 then

                            counter <= 0;

                            if bit_index = 0 then

                                state <= RESET_LOW;

                            else

                                bit_index <= bit_index - 1;
                                state <= SEND_HIGH;

                            end if;

                        else

                            counter <= counter + 1;

                        end if;

                    when RESET_LOW =>

                        if counter = TRESET - 1 then

                            counter <= 0;
                            state <= IDLE;

                        else

                            counter <= counter + 1;

                        end if;

                end case;

            end if;

        end if;

    end process;

end Behavioral;
