library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity PMODI2S2_CONTROL_UNIT is
    Port (
        RESET          : in  STD_LOGIC;
        SCLK           : in  STD_LOGIC;
        PU_OE          : in  STD_LOGIC;

        ADC_OE         : out STD_LOGIC;
        PU_LOAD        : out STD_LOGIC;
        DAC_LOAD       : out STD_LOGIC;

        ADC_OE_VISU    : out STD_LOGIC;
        PU_LOAD_VISU   : out STD_LOGIC;
        PU_OE_VISU     : out STD_LOGIC;
        DAC_LOAD_VISU  : out STD_LOGIC
    );
end PMODI2S2_CONTROL_UNIT;

architecture Behavioral of PMODI2S2_CONTROL_UNIT is

    type t_etat_ctrl is (
        ATTENTE,
        ETAT_ADC_OE,
        ETAT_PU_LOAD,
        ATTENTE_PU_OE,
        ETAT_DAC_LOAD
    );

    signal etat_courant  : t_etat_ctrl := ATTENTE;
    signal pu_oe_prev    : STD_LOGIC   := '0';
    signal adc_oe_s      : STD_LOGIC   := '0';
    signal pu_load_s     : STD_LOGIC   := '0';
    signal dac_load_s    : STD_LOGIC   := '0';

begin

    ADC_OE        <= adc_oe_s;
    PU_LOAD       <= pu_load_s;
    DAC_LOAD      <= dac_load_s;

    ADC_OE_VISU   <= adc_oe_s;
    PU_LOAD_VISU  <= pu_load_s;
    PU_OE_VISU    <= PU_OE;
    DAC_LOAD_VISU <= dac_load_s;

    process(SCLK, RESET)
    begin
        if RESET = '1' then
            etat_courant <= ATTENTE;
            pu_oe_prev   <= '0';
            adc_oe_s     <= '0';
            pu_load_s    <= '0';
            dac_load_s   <= '0';

        elsif rising_edge(SCLK) then

            pu_oe_prev <= PU_OE;

            adc_oe_s   <= '0';
            pu_load_s  <= '0';
            dac_load_s <= '0';

            case etat_courant is

                when ATTENTE =>
                    etat_courant <= ETAT_ADC_OE;

                when ETAT_ADC_OE =>
                    adc_oe_s     <= '1';
                    etat_courant <= ETAT_PU_LOAD;

                when ETAT_PU_LOAD =>
                    pu_load_s    <= '1';
                    etat_courant <= ATTENTE_PU_OE;

                when ATTENTE_PU_OE =>
                    if (PU_OE = '1' and pu_oe_prev = '0') then
                        etat_courant <= ETAT_DAC_LOAD;
                    end if;

                when ETAT_DAC_LOAD =>
                    dac_load_s   <= '1';
                    etat_courant <= ATTENTE;

            end case;
        end if;
    end process;

end Behavioral;
