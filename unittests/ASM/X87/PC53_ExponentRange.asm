%ifdef CONFIG
{
  "RegData": {
    "XMM0":  ["0xfffffffffffff800", "0x43ff"],
    "XMM1":  ["0xfffffffffffff800", "0x43fe"],
    "XMM2":  ["0xfffffffffffff800", "0x43ff"],
    "XMM3":  ["0x8000000000000000", "0x3c00"],
    "XMM4":  ["0x8000000000000000", "0x3803"],
    "XMM5":  ["0x8000000000000000", "0x3c01"],
    "XMM6":  ["0x8000000000000000", "0x3bce"],
    "XMM7":  ["0x8000000000000800", "0x3c01"],
    "XMM8":  ["0xfffffffffffff000", "0x47fe"],
    "XMM9":  ["0x8000000000000000", "0xbbcd"],
    "XMM10": ["0x0000000000000000", "0x0000"],
    "XMM11": ["0x0000000000000000", "0x8000"],
    "XMM12": ["0x0000000000000000", "0x8000"]
  }
}
%endif

%include "x87cw.mac"

; With 53 bits of precision, x87 keeps the exponent range of the 80-bit format.
; A result that is not a normal double must keep its exact x87 value.

mov rsp, 0xe000_1000

finit
set_cw_precision_rounding x87_prec_64, x87_round_nearest

; The largest double * 2.0 does not overflow
fld qword [rel .max]
fmul qword [rel .two]
fstp tword [rel .result_0]

; The largest double * 2.0 / 2.0 is the largest double
fld qword [rel .max]
fmul qword [rel .two]
fdiv qword [rel .two]
fstp tword [rel .result_1]

; The largest double + the largest double
fld qword [rel .max]
fadd qword [rel .max]
fstp tword [rel .result_2]

; The smallest normal double / 2.0 does not become a denormal
fld qword [rel .min]
fdiv qword [rel .two]
fstp tword [rel .result_3]

; The smallest normal double squared does not underflow
fld qword [rel .min]
fmul qword [rel .min]
fstp tword [rel .result_4]

; The smallest normal double / 2.0 * 2.0 is the smallest normal double
fld qword [rel .min]
fdiv qword [rel .two]
fmul qword [rel .two]
fstp tword [rel .result_5]

; The smallest denormal double * 2.0
fld qword [rel .denormal]
fmul qword [rel .two]
fstp tword [rel .result_6]

; The smallest denormal double + the smallest normal double
fld qword [rel .denormal]
fadd qword [rel .min]
fstp tword [rel .result_7]

; The largest double squared
fld qword [rel .max]
fmul qword [rel .max]
fstp tword [rel .result_8]

; A difference of two normal doubles that is smaller than a normal double
fld qword [rel .min]
fadd qword [rel .denormal]
fsubr qword [rel .min]
fstp tword [rel .result_9]

; x - x is +0.0
fld qword [rel .tenth]
fsub qword [rel .tenth]
fstp tword [rel .result_10]

; -1.0 * 0.0 is -0.0
fld qword [rel .neg_one]
fmul qword [rel .zero]
fstp tword [rel .result_11]

; 0.0 / -3.0 is -0.0
fldz
fdiv qword [rel .neg_three]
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
.max:
dq 0x7fefffffffffffff
.min:
dq 0x0010000000000000
.denormal:
dq 0x0000000000000001
.two:
dq 2.0
.tenth:
dq 0.1
.zero:
dq 0.0
.neg_one:
dq -1.0
.neg_three:
dq -3.0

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
