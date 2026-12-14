
$ErrorActionPreference = "Stop"

Set-Location $PSScriptRoot

$toolBin = "$HOME\Downloads\xpack-riscv-none-elf-gcc-15.2.0-1-win32-x64\xpack-riscv-none-elf-gcc-15.2.0-1\bin"
$env:Path = "$toolBin;" + $env:Path

riscv-none-elf-gcc -march=rv32i -mabi=ilp32 -O1 -ffreestanding -fno-builtin -nostdlib -T linker.ld start.S game_of_life.c "-Wl,-e,_start" -o game_of_life.elf

riscv-none-elf-objcopy -O binary .\game_of_life.elf .\game_of_life.bin

$data = [System.IO.File]::ReadAllBytes("$PSScriptRoot\game_of_life.bin")

$lanes = @(
    [System.Collections.Generic.List[string]]::new(),
    [System.Collections.Generic.List[string]]::new(),
    [System.Collections.Generic.List[string]]::new(),
    [System.Collections.Generic.List[string]]::new()
)

for ($i = 0; $i -lt $data.Length; $i += 4) {
    for ($lane = 0; $lane -lt 4; $lane++) {
        $lanes[$lane].Add($data[$i + $lane].ToString("x2"))
    }
}

for ($lane = 0; $lane -lt 4; $lane++) {
    [System.IO.File]::WriteAllLines(
        "$PSScriptRoot\program$lane.txt",
        $lanes[$lane]
    )
}

Write-Host "Built $($data.Length) bytes ($($data.Length / 4) instructions)"
