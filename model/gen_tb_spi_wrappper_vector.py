import numpy as np
import random as rd
import os
print("Gerador de vetores de testes para o tb_spi_wrapper")
print("// Formato: {RWb[39], ADDR[38:33], RSV[32], DATA[31:0]}")


REGISTERS ={
0x00:"KEY1          ",
0x01:"KEY2          ",
0x02:"KEY3          ",
0x03:"KEY4          ",
0x04:"IV0           ",
0x05:"IV1           ",
0x06:"IV2           ",
0x07:"IV3           ",
0x08:"COUNTER_HI    ",
0x09:"COUNTER_LO    ",
0x0A:"NUM_BLOCKS    ",
0x0B:"AES_CONTROL   ",
0x0C:"AES_STATUS    ",
0x0D:"VERSION       ",
0x0E:"SYSTEM_CONTROL",
0x0F:"SYSTEM_STATUS ",
0x3F:"NOP           "}

REGISTERS_ =[
0x00,
0x01,
0x02,
0x03,
0x04,
0x05,
0x06,
0x07,
0x08,
0x09,
0x0A,
0x0B,
0x0C]
    
print("//39          38:33   32      31:0                               ")
print("//+-----------+-------+-------+--------------------------------+ ")
print("//| RWb | ADDR | RSV | DATA[31:0] |                              ") 
print("//+-----------+-------+-------+--------------------------------+ ")
print("// 1 bit 6 bit 1 bit 32 bit                                      ")     

ADDR_SEQ = 0
def vector_gen_key_write():
     global ADDR_SEQ
     DATA =int(rd.randint(0,2**32-1))
     ADDR =REGISTERS_[rd.randint(0,12)]
     RWb = 0x1
     RSV = 0x0
     #ADDR_SEQ+=1
     if(ADDR_SEQ ==3):
        ADDR_SEQ = 0

     #print(f"{DATA:x} ,{ADDR:x} ,{RWb:x} ,{RSV:x} ")
     return [RWb << 39 | ADDR << 33 | RSV << 31| DATA << 0,0 << 39 | ADDR << 33 | RSV << 31| DATA << 0]
     

file = open("../tb/spi_wrapper_vector.mem","+w")
file.write("//39          38:33   32      31:0                               \n")
file.write("//+-----------+-------+-------+--------------------------------+ \n")
file.write("//| RWb | ADDR | RSV | DATA[31:0] |                              \n") 
file.write("//+-----------+-------+-------+--------------------------------+ \n")
file.write("// 1 bit 6 bit  1 bit        32 bit                              \n")   
N=10000
for i in range(N):
    key = vector_gen_key_write()
    file.write(f"{key[0]:x}\n")
    file.write(f"{key[1]:x}\n")
for i in range(N):
    key = vector_gen_key_write()
    file.write(f"{key[1]:x}\n")
