%ifdef CONFIG
{
  "RegData": {
    "XMM0":  ["0xccccccd333333000", "0x3ffe"],
    "XMM1":  ["0x9999999333333000", "0x3ffe"],
    "XMM2":  ["0x9999999333333000", "0xbffe"],
    "XMM3":  ["0x8f5c291999999800", "0x3ffb"],
    "XMM4":  ["0xdfffffc800000800", "0x4001"],
    "XMM5":  ["0x924924b6db6db800", "0x3ffc"],
    "XMM6":  ["0xf666666666666800", "0x4001"],
    "XMM7":  ["0xc34fa66666666800", "0xc00f"],
    "XMM8":  ["0xc999999999999800", "0x4001"],
    "XMM9":  ["0xb3333331ccccc800", "0x401d"],
    "XMM10": ["0xeeeeeeeeeeeee800", "0x3ffc"],
    "XMM11": ["0x8924924924924800", "0x4001"],
    "XMM12": ["0xccccccccccccc800", "0x3ffe"],
    "XMM13": ["0x9999999999999800", "0xbffe"],
    "XMM14": ["0x9249249249249800", "0x3ffc"],
    "XMM15": ["0x8f5c28f5c28f5800", "0x3ffb"]
  }
}
%endif

%include "x87cw.mac"

; With 53 bits of precision, the memory forms of the arithmetic instructions round to a double.
; Each case has st0 = 0.7.

mov rsp, 0xe000_1000

finit
set_cw_precision_rounding x87_prec_64, x87_round_nearest

; Float operand
fld qword [rel .b]
fadd dword [rel .float]
fstp tword [rel .result_0]

fld qword [rel .b]
fsub dword [rel .float]
fstp tword [rel .result_1]

fld qword [rel .b]
fsubr dword [rel .float]
fstp tword [rel .result_2]

fld qword [rel .b]
fmul dword [rel .float]
fstp tword [rel .result_3]

fld qword [rel .b]
fdiv dword [rel .float]
fstp tword [rel .result_4]

fld qword [rel .b]
fdivr dword [rel .float]
fstp tword [rel .result_5]

; Integer operand
fld qword [rel .b]
fiadd word [rel .int16]
fstp tword [rel .result_6]

fld qword [rel .b]
fisub dword [rel .int32]
fstp tword [rel .result_7]

fld qword [rel .b]
fisubr word [rel .int16]
fstp tword [rel .result_8]

fld qword [rel .b]
fimul dword [rel .int32_max]
fstp tword [rel .result_9]

fld qword [rel .b]
fidiv word [rel .int16_3]
fstp tword [rel .result_10]

fld qword [rel .b]
fidivr dword [rel .int32_3]
fstp tword [rel .result_11]

; Double operand
fld qword [rel .b]
fadd qword [rel .a]
fstp tword [rel .result_12]

fld qword [rel .b]
fsubr qword [rel .a]
fstp tword [rel .result_13]

fld qword [rel .b]
fdivr qword [rel .a]
fstp tword [rel .result_14]

fld qword [rel .b]
fmul qword [rel .a]
fstp tword [rel .result_15]

movups xmm0, [rel .result_0]
movups xmm1, [rel .result_1]
movups xmm2, [rel .result_2]
movups xmm3, [rel .result_3]
movups xmm4, [rel .result_4]
movups xmm5, [rel .result_5]
movups xmm6, [rel .result_6]
movups xmm7, [rel .result_7]
movups xmm8, [rel .result_8]
movups xmm9, [rel .result_9]
movups xmm10, [rel .result_10]
movups xmm11, [rel .result_11]
movups xmm12, [rel .result_12]
movups xmm13, [rel .result_13]
movups xmm14, [rel .result_14]
movups xmm15, [rel .result_15]

hlt

align 4096
.a:
dq 0.1
.b:
dq 0.7
.float:
dd 0.1
.int32:
dd 100000
.int32_max:
dd 0x7fffffff
.int32_3:
dd 3
.int16:
dw 7
.int16_3:
dw 3

align 16
.result_0:
dq 0, 0
.result_1:
dq 0, 0
.result_2:
dq 0, 0
.result_3:
dq 0, 0
.result_4:
dq 0, 0
.result_5:
dq 0, 0
.result_6:
dq 0, 0
.result_7:
dq 0, 0
.result_8:
dq 0, 0
.result_9:
dq 0, 0
.result_10:
dq 0, 0
.result_11:
dq 0, 0
.result_12:
dq 0, 0
.result_13:
dq 0, 0
.result_14:
dq 0, 0
.result_15:
dq 0, 0
