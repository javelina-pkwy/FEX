%ifdef CONFIG
{
  "RegData": {
    "RBX":   "0x0400060040000500",
    "XMM0":  ["0x8000000000000000", "0x4000"],
    "XMM1":  ["0xa000000000000000", "0x4000"],
    "XMM2":  ["0xc000000000000000", "0x3fff"],
    "XMM3":  ["0x8000000000000000", "0xbffe"],
    "XMM4":  ["0xc000000000000000", "0x4002"],
    "XMM5":  ["0xc000000000000000", "0x3fff"],
    "XMM6":  ["0xc000000000000000", "0x4000"],
    "XMM7":  ["0x9487ed5110b46000", "0x4001"],
    "XMM8":  ["0x8000000000000000", "0x4001"],
    "XMM9":  ["0xc000000000000000", "0x4000"],
    "XMM10": ["0xe2dfc48da77b5800", "0x3fff"],
    "XMM11": ["0x0000000000000000", "0x0000"],
    "XMM12": ["0x8000000000000000", "0x3fff"]
  }
}
%endif

%include "x87cw.mac"

; With 53 bits of precision, the instructions other than add, subtract, multiply, divide and square root
; give the same results as with 64 bits of precision when the results are exact.

mov rsp, 0xe000_1000

finit
set_cw_precision_rounding x87_prec_64, x87_round_nearest

; frndint, then an add
fld qword [rel .two_and_half]
frndint
fld st0
fstp tword [rel .result_0]
fadd qword [rel .half]
fstp tword [rel .result_1]

; fprem: 5.5 and 2.0
fld qword [rel .two]
fld qword [rel .five_and_half]
fprem
fstp tword [rel .result_2]
fstp st0

; fprem1: 5.5 and 2.0
fld qword [rel .two]
fld qword [rel .five_and_half]
fprem1
fstp tword [rel .result_3]
fstp st0

; fscale: 1.5 * 2^3
fld qword [rel .three]
fld qword [rel .one_and_half]
fscale
fstp tword [rel .result_4]
fstp st0

; fxtract: 12.0 gives the significand 1.5 and the exponent 3.0
fld qword [rel .twelve]
fxtract
fstp tword [rel .result_5]
fstp tword [rel .result_6]

; fxam: 1.5, -1.5, +0.0, infinity
mov ebx, 0
fld qword [rel .one_and_half]
fxam
fnstsw ax
and eax, 0x4700
shl rbx, 16
or rbx, rax
fchs
fxam
fnstsw ax
and eax, 0x4700
shl rbx, 16
or rbx, rax
fstp st0
fldz
fxam
fnstsw ax
and eax, 0x4700
shl rbx, 16
or rbx, rax
fstp st0
fld qword [rel .inf]
fxam
fnstsw ax
and eax, 0x4700
shl rbx, 16
or rbx, rax
fstp st0

; fcmovb moves pi, which is not a double, on 1.5, then an add
fldpi
fld qword [rel .one_and_half]
stc
fcmovb st0, st1
fadd qword [rel .one_and_half]
fstp tword [rel .result_7]
fstp st0

; fcmovb does not move, then a multiply
fld qword [rel .one_and_half]
fld qword [rel .two]
clc
fcmovb st0, st1
fmul qword [rel .two]
fstp tword [rel .result_8]
fstp st0

; fcmovb moves 1.5 on pi, then an add
fld qword [rel .one_and_half]
fldpi
stc
fcmovb st0, st1
fadd qword [rel .one_and_half]
fstp tword [rel .result_9]
fstp st0

; sqrt(pi) rounds to a double
fldpi
fsqrt
fstp tword [rel .result_10]

; sin(0.0)
fldz
fsin
fstp tword [rel .result_11]

; cos(0.0)
fldz
fcos
fstp tword [rel .result_12]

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

hlt

align 4096
.half:
dq 0.5
.one_and_half:
dq 1.5
.two:
dq 2.0
.two_and_half:
dq 2.5
.three:
dq 3.0
.five_and_half:
dq 5.5
.twelve:
dq 12.0
.inf:
dq 0x7ff0000000000000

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
