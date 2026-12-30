
#include "xparameters.h"
#include "xil_io.h"
#include "xil_types.h"
#include "sleep.h"

#define WS2812_BASEADDR  0x44A00000U

#define CONTROL_OFFSET   0x00U
#define STATUS_OFFSET    0x04U
#define LED_OFFSET       0x08U

#define LED_COUNT        8

// Kiem tra trang thai BUSY
void WS2812_WaitReady(void)
{
    while (Xil_In32(WS2812_BASEADDR +
                    STATUS_OFFSET) & 0x01U)
    {
    }
}

// Ghi mau cho mot LED
void WS2812_SetLED(u8 index, u8 red,
                   u8 green, u8 blue)
{
    u32 color;
    u32 offset;

    if (index >= LED_COUNT)
        return;

    // Ghep du lieu theo thu tu GRB
    color = ((u32)green << 16) |
            ((u32)red << 8) |
            (u32)blue;

    offset = LED_OFFSET + index * 4;

    Xil_Out32(WS2812_BASEADDR + offset,
              color);
}

// Bat dau truyen du lieu
void WS2812_Show(void)
{
    WS2812_WaitReady();

    Xil_Out32(WS2812_BASEADDR +
              CONTROL_OFFSET, 0x01U);
}

// Dat cung mot mau cho 8 LED
void WS2812_SetAll(u8 red, u8 green,
                   u8 blue)
{
    u8 i;

    WS2812_WaitReady();

    for (i = 0; i < LED_COUNT; i++)
    {
        WS2812_SetLED(i, red, green, blue);
    }

    WS2812_Show();
}

int main(void)
{
    WS2812_WaitReady();

    while (1)
    {
        // Mau do
        WS2812_SetAll(20, 0, 0);
        sleep(1);

        // Mau xanh la
        WS2812_SetAll(0, 20, 0);
        sleep(1);

        // Mau xanh duong
        WS2812_SetAll(0, 0, 20);
        sleep(1);

        // Tat tat ca LED
        WS2812_SetAll(0, 0, 0);
        sleep(1);
    }

    return 0;
}
//int main(void)
//{
//    u8 i, j;
//
//    WS2812_WaitReady();
//
//    while (1)
//    {
//        for (i = 0; i < LED_COUNT; i++)
//        {
//            WS2812_WaitReady();
//
//            // Dat du lieu tat cho ca 8 LED
//            for (j = 0; j < LED_COUNT; j++)
//            {
//                WS2812_SetLED(j, 0, 0, 0);
//            }
//
//            // Dat LED thu i thanh mau do
//            WS2812_SetLED(i, 20, 0, 0);
//
//            // Truyen du lieu cho 8 LED
//            WS2812_Show();
//
//            // Doi 1 giay
//            sleep(1);
//        }
//    }
//
//    return 0;
//}
