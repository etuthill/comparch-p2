
#define CELLS ((volatile unsigned char *)0xFFFFFF00)
#define REFRESH (*(volatile unsigned int *)0xFFFFFF40)

unsigned char next[64];

void clear_board(void)
{
    for (int i = 0; i < 64; i++) {
        CELLS[i] = 0;
    }
}

// glider
void set_shape(void)
{
    CELLS[9] = 1;
    CELLS[18] = 1;
    CELLS[24] = 1;
    CELLS[25] = 1;
    CELLS[26] = 1;
}


// plus
// void set_shape(void)
// {
//     CELLS[19] = 1;
//     CELLS[26] = 1;
//     CELLS[27] = 1;
//     CELLS[28] = 1;
//     CELLS[35] = 1;
// }

// double blinker
// void set_shape(void)
// {
//     // B 1
//     CELLS[9]  = 1;
//     CELLS[10] = 1;
//     CELLS[11] = 1;

//     // B 2
//     CELLS[53] = 1;
//     CELLS[54] = 1;
//     CELLS[55] = 1;
// }


// toad
// void set_shape(void)
// {
//     CELLS[42] = 1;
//     CELLS[43] = 1;
//     CELLS[44] = 1;
//     CELLS[49] = 1;
//     CELLS[50] = 1;
//     CELLS[51] = 1;
// }

int count_neighbors(int row, int col)
{
    int count = 0;

    for (int dr = -1; dr <= 1; dr++) {
        for (int dc = -1; dc <= 1; dc++) {
            if (dr == 0 && dc == 0) {
                continue;
            }

            int r = (row + dr + 8) % 8;
            int c = (col + dc + 8) % 8;

            count += CELLS[r * 8 + c];
        }
    }

    return count;
}

void update_generation(void)
{
    for (int row = 0; row < 8; row++) {
        for (int col = 0; col < 8; col++) {
            int index = row * 8 + col;
            int neighbors = count_neighbors(row, col);

            if (CELLS[index] == 1) {
                next[index] = (neighbors == 2 || neighbors == 3);
            } else {
                next[index] = (neighbors == 3);
            }
        }
    }

    for (int i = 0; i < 64; i++) {
        CELLS[i] = next[i];
    }

    REFRESH = 1;
}

int main(void)
{
    clear_board();
    set_shape();
    REFRESH = 1;

    while (1) {
        for (volatile int delay = 0; delay < 240000; delay++);

        update_generation();
    }
}
