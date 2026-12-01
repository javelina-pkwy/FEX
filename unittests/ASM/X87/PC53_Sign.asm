%ifdef CONFIG
{
  "RegData": {
    "XMM0":  ["0xc000000000000000", "0xbfff"],
    "XMM1":  ["0xc000000000000000", "0x3fff"],
    "XMM2":  ["0x0000000000000000", "0x8000"],
    "XMM3":  ["0x0000000000000000", "0x0000"],
    "XMM4":  ["0xc90fdaa22168c235", "0xc000"],
    "XMM5":  ["0xc90fdaa22168c235", "0x4000"],
    "XMM6":  ["0x8000000000000000", "0xffff"],
    "XMM7":  ["0xc000000000000000", "0x7fff"],
    "XMM8":  ["0x8000000000000000", "0x3ffe"],
    "XMM9":  ["0x0000000000000000", "0x0000"],
    "XMM10": ["0x9000000000000000", "0xc000"],
    "XMM11": ["0xc90fdaa22168c000", "0x4000"]
  }
}
%endif

%include "x87cw.mac"

; With 53 bits of precision, fchs and fabs change only the sign, for doubles and for values that are not doubles.

mov rsp, 0xe000_1000

finit
set_cw_precision_rounding x87_prec_64, x87_round_nearest

; -(1.5)
fld qword [rel .pos]
fchs
fstp tword [rel .result_0]

; |-1.5|
fld qword [rel .neg]
fabs
fstp tword [rel .result_1]

; -(+0.0)
fldz
fchs
fstp tword [rel .result_2]

; |-0.0|
fld qword [rel .neg_zero]
fabs
fstp tword [rel .result_3]

; -(pi), which is not a double
fldpi
fchs
fstp tword [rel .result_4]

; |-pi|, which is not a double
fld tword [rel .neg_pi]
fabs
fstp tword [rel .result_5]

; -(infinity)
fld qword [rel .inf]
fchs
fstp tword [rel .result_6]

; |NaN| clears the sign
fld qword [rel .neg_qnan]
fabs
fstp tword [rel .result_7]

; -(1.5) + 2.0
fld qword [rel .pos]
fchs
fadd qword [rel .two]
fstp tword [rel .result_8]

; -(pi) + pi is +0.0
fldpi
fchs
fldpi
faddp st1, st0
fstp tword [rel .result_9]

; -|1.5| * 1.5
fld qword [rel .pos]
fabs
fchs
fmul qword [rel .pos]
fstp tword [rel .result_10]

; |pi| + 0.0 rounds pi to a double
fldpi
fabs
fadd qword [rel .zero]
fstp tword [rel .result_11]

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
.pos:
dq 1.5
.neg:
dq -1.5
.two:
dq 2.0
.zero:
dq 0.0
.neg_zero:
dq -0.0
.inf:
dq 0x7ff0000000000000
.neg_qnan:
dq 0xfff8000000000000
.neg_pi:
dq 0xc90fdaa22168c235
dw 0xc000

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
