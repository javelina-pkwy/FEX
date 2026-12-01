%ifdef CONFIG
{
  "RegData": {
    "XMM0":  ["0x8000000000000000", "0x7fff"],
    "XMM1":  ["0xc000000000000000", "0xffff"],
    "XMM2":  ["0x8000000000000000", "0x7fff"],
    "XMM3":  ["0x8000000000000000", "0xffff"],
    "XMM4":  ["0xc000000000000000", "0xffff"],
    "XMM5":  ["0xc000000000000000", "0xffff"],
    "XMM6":  ["0xc000000000000800", "0x7fff"],
    "XMM7":  ["0xc000000000000800", "0x7fff"],
    "XMM8":  ["0xc000000000000000", "0xffff"],
    "XMM9":  ["0x8000000000000000", "0x7fff"],
    "XMM10": ["0xc000000000000800", "0x7fff"],
    "XMM11": ["0xc000000000000000", "0xffff"]
  }
}
%endif

%include "x87cw.mac"

; With 53 bits of precision, an infinity or a NaN gives the same result as with 64 bits of precision.

mov rsp, 0xe000_1000

finit
set_cw_precision_rounding x87_prec_64, x87_round_nearest

; Infinity + 1.0
fld qword [rel .inf]
fadd qword [rel .one]
fstp tword [rel .result_0]

; Infinity - infinity is the default NaN
fld qword [rel .inf]
fsub qword [rel .inf]
fstp tword [rel .result_1]

; 1.0 / 0.0
fld qword [rel .one]
fdiv qword [rel .zero]
fstp tword [rel .result_2]

; -1.0 / 0.0
fld qword [rel .neg_one]
fdiv qword [rel .zero]
fstp tword [rel .result_3]

; 0.0 / 0.0 is the default NaN
fldz
fdiv qword [rel .zero]
fstp tword [rel .result_4]

; sqrt(-1.0) is the default NaN
fld qword [rel .neg_one]
fsqrt
fstp tword [rel .result_5]

; A quiet NaN keeps its payload
fld qword [rel .qnan]
fadd qword [rel .one]
fstp tword [rel .result_6]

; A load of a signaling NaN gives a quiet NaN
fld qword [rel .snan]
fstp tword [rel .result_7]

; Infinity * 0.0 is the default NaN
fld qword [rel .inf]
fmul qword [rel .zero]
fstp tword [rel .result_8]

; sqrt(infinity)
fld qword [rel .inf]
fsqrt
fstp tword [rel .result_9]

; 1.0 + a quiet NaN from memory
fld qword [rel .one]
fadd qword [rel .qnan]
fstp tword [rel .result_10]

; -Infinity + infinity is the default NaN
fld qword [rel .neg_inf]
fadd qword [rel .inf]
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
.one:
dq 1.0
.neg_one:
dq -1.0
.zero:
dq 0.0
.inf:
dq 0x7ff0000000000000
.neg_inf:
dq 0xfff0000000000000
.qnan:
dq 0x7ff8000000000001
.snan:
dq 0x7ff0000000000001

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
