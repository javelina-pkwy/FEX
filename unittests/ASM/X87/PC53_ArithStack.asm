%ifdef CONFIG
{
  "RegData": {
    "XMM0":  ["0xccccccccccccc800", "0x3ffe"],
    "XMM1":  ["0x9999999999999800", "0xbffe"],
    "XMM2":  ["0x9999999999999800", "0x3ffe"],
    "XMM3":  ["0x8f5c28f5c28f5800", "0x3ffb"],
    "XMM4":  ["0x9249249249249800", "0x3ffc"],
    "XMM5":  ["0xdffffffffffff800", "0x4001"],
    "XMM6":  ["0xccccccccccccc800", "0x3ffe"],
    "XMM7":  ["0x9999999999999800", "0xbffe"],
    "XMM8":  ["0x9249249249249800", "0x3ffc"],
    "XMM9":  ["0xfae147ae147ad800", "0x3ffd"],
    "XMM10": ["0x9249249249249800", "0x3ffc"],
    "XMM11": ["0x9999999999999800", "0x3ffe"]
  }
}
%endif

%include "x87cw.mac"

; With 53 bits of precision, the register forms of the arithmetic instructions round to a double.
; Each case has st1 = 0.1 and st0 = 0.7.

mov rsp, 0xe000_1000

finit
set_cw_precision_rounding x87_prec_64, x87_round_nearest

; st1 + st0
fld qword [rel .a]
fld qword [rel .b]
faddp st1, st0
fstp tword [rel .result_0]

; st1 - st0
fld qword [rel .a]
fld qword [rel .b]
fsubp st1, st0
fstp tword [rel .result_1]

; st0 - st1
fld qword [rel .a]
fld qword [rel .b]
fsubrp st1, st0
fstp tword [rel .result_2]

; st1 * st0
fld qword [rel .a]
fld qword [rel .b]
fmulp st1, st0
fstp tword [rel .result_3]

; st1 / st0
fld qword [rel .a]
fld qword [rel .b]
fdivp st1, st0
fstp tword [rel .result_4]

; st0 / st1
fld qword [rel .a]
fld qword [rel .b]
fdivrp st1, st0
fstp tword [rel .result_5]

; st0 = st0 + st1
fld qword [rel .a]
fld qword [rel .b]
fadd st0, st1
fstp tword [rel .result_6]
fstp st0

; st1 = st1 - st0
fld qword [rel .a]
fld qword [rel .b]
fsub st1, st0
fstp st0
fstp tword [rel .result_7]

; st0 = st1 / st0
fld qword [rel .a]
fld qword [rel .b]
fdivr st0, st1
fstp tword [rel .result_8]
fstp st0

; st0 = st0 * st0
fld qword [rel .b]
fmul st0, st0
fstp tword [rel .result_9]

; st1 = st1 / st0
fld qword [rel .a]
fld qword [rel .b]
fdiv st1, st0
fstp st0
fstp tword [rel .result_10]

; st0 = st0 - st1
fld qword [rel .a]
fld qword [rel .b]
fsub st0, st1
fstp tword [rel .result_11]
fstp st0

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

hlt

align 4096
.a:
dq 0.1
.b:
dq 0.7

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
