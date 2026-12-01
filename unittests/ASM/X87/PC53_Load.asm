%ifdef CONFIG
{
  "RegData": {
    "XMM0":  ["0xcccccd0000000000", "0x3ffb"],
    "XMM1":  ["0x8000000000000000", "0x3f6a"],
    "XMM2":  ["0x0000000000000000", "0x8000"],
    "XMM3":  ["0x8000000000000000", "0x7fff"],
    "XMM4":  ["0xc000010000000000", "0x7fff"],
    "XMM5":  ["0xccccccccccccd000", "0x3ffb"],
    "XMM6":  ["0xfffffffffffff000", "0x3c00"],
    "XMM7":  ["0x8000000000000000", "0xc00e"],
    "XMM8":  ["0xfffffffe00000000", "0x401d"],
    "XMM9":  ["0xfffffffffffffffe", "0x403d"],
    "XMM10": ["0x8000000000000000", "0x403e"],
    "XMM11": ["0x8000000000000000", "0x3fff"],
    "XMM12": ["0x0000000000000000", "0x0000"],
    "XMM13": ["0xc90fdaa22168c235", "0x4000"],
    "XMM14": ["0xc90fdaa22168c000", "0x4000"],
    "XMM15": ["0x0000000000000000", "0x0000"]
  }
}
%endif

%include "x87cw.mac"

; With 53 bits of precision, a load gives the exact value from memory. Only the arithmetic rounds.

mov rsp, 0xe000_1000

finit
set_cw_precision_rounding x87_prec_64, x87_round_nearest

; Float 0.1
fld dword [rel .float]
fstp tword [rel .result_0]

; The smallest denormal float
fld dword [rel .float_denormal]
fstp tword [rel .result_1]

; Float -0.0
fld dword [rel .float_neg_zero]
fstp tword [rel .result_2]

; Float infinity
fld dword [rel .float_inf]
fstp tword [rel .result_3]

; Float quiet NaN
fld dword [rel .float_qnan]
fstp tword [rel .result_4]

; Double 0.1
fld qword [rel .double]
fstp tword [rel .result_5]

; The largest denormal double
fld qword [rel .double_denormal]
fstp tword [rel .result_6]

; 16-bit integer
fild word [rel .int16]
fstp tword [rel .result_7]

; 32-bit integer
fild dword [rel .int32]
fstp tword [rel .result_8]

; A 64-bit integer that is not a double. The load does not round.
fild qword [rel .int64]
fstp tword [rel .result_9]

; The same integer + 0.0 rounds to a double
fild qword [rel .int64]
fldz
faddp st1, st0
fstp tword [rel .result_10]

; 1.0
fld1
fstp tword [rel .result_11]

; +0.0
fldz
fstp tword [rel .result_12]

; pi. The load does not round.
fldpi
fstp tword [rel .result_13]

; pi + 0.0 rounds to a double
fldpi
fldz
faddp st1, st0
fstp tword [rel .result_14]

; Integer 0
fild word [rel .int16_zero]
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
.double:
dq 0.1
.double_denormal:
dq 0x000fffffffffffff
.int64:
dq 0x7fffffffffffffff
.float:
dd 0.1
.float_denormal:
dd 0x00000001
.float_neg_zero:
dd 0x80000000
.float_inf:
dd 0x7f800000
.float_qnan:
dd 0x7fc00001
.int32:
dd 0x7fffffff
.int16:
dw -32768
.int16_zero:
dw 0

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
