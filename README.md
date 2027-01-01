# nnc

A small compiler for neural networks (work in progress).
It reads a network description and will generate C, then MIPS.

## Build
    make
    ./nnc weights.txt < banknote.nn

## Roadmap
- [x] Read the network description (Flex + Bison)
- [x] Store the layers in memory (IR)
- [x] Load trained weights
- [ ] Generate float C and compare with the NumPy model
- [ ] Quantize to integers and measure accuracy / memory
- [ ] Generate MIPS
