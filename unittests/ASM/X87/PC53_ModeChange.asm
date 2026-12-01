%ifdef CONFIG
{
  "RegData": {
    "XMM0":  ["0xaaaaaaaaaaaaa800", "0x3ffd"],
    "XMM1":  ["0xfffffffffffffc00", "0x3ffe"],
    "XMM2":  ["0xaaaaaaaaaaaaaaab", "0x3ffd"],
    "XMM3":  ["0xaaaaab0000000000", "0x3ffd"],
    "XMM4":  ["0x8000000000000000", "0x3fff"],
    "XMM5":  ["0x8000000000000000", "0x3fff"],
    "XMM6":  ["0xaaaaaaaaaaaaa800", "0x3fff"],
    "XMM7":  ["0xaaaaaaaaaaaaaaab", "0x3fff"],
    "XMM8":  ["0xaaaaaaaaaaaaa800", "0x3ffd"],
    "XMM9":  ["0xaaaaaaaaaaaaaaab", "0x3ffd"],
    "XMM10": ["0xaaaaaaaaaaaaaaab", "0x3ffd"],
    "XMM11": ["0xaaaaaaaaaaaaa800", "0x3ffd"]
  }
}
%endif

%include "x87cw.mac"

; A change of the precision control between operations changes how the next operations round.
; Values from one precision are operands at a different precision.

mov rsp, 0xe000_1000

finit

; 53 bits: 1.0 / 3.0. The result stays on the stack.
set_cw_precision_rounding x87_prec_64, x87_round_nearest
fld qword [rel .one]
fdiv qword [rel .three]
fld st0
fstp tword [rel .result_0]

; 64 bits: the 53-bit result * 3.0 is not 1.0
set_cw_precision_rounding x87_prec_80, x87_round_nearest
fld st0
fmul qword [rel .three]
fstp tword [rel .result_1]

; 64 bits: 1.0 / 3.0. The result stays on the stack.
fld qword [rel .one]
fdiv qword [rel .three]
fld st0
fstp tword [rel .result_2]

; 24 bits: 1.0 / 3.0
set_cw_precision_rounding x87_prec_32, x87_round_nearest
fld qword [rel .one]
fdiv qword [rel .three]
fstp tword [rel .result_3]

; 24 bits: the 53-bit result * 3.0 rounds to 1.0
fld st1
fmul qword [rel .three]
fstp tword [rel .result_4]

; 53 bits: the 53-bit result * 3.0 rounds to 1.0
set_cw_precision_rounding x87_prec_64, x87_round_nearest
fld st1
fmul qword [rel .three]
fstp tword [rel .result_5]

; 53 bits: the 64-bit result + 1.0 rounds to a double
fld st0
fadd qword [rel .one]
fstp tword [rel .result_6]

; 64 bits: the 64-bit result + 1.0
set_cw_precision_rounding x87_prec_80, x87_round_nearest
fadd qword [rel .one]
fstp tword [rel .result_7]

; The 53-bit result did not change
fstp tword [rel .result_8]

; fninit after a 53-bit operation sets 64 bits
set_cw_precision_rounding x87_prec_64, x87_round_nearest
fld qword [rel .one]
fdiv qword [rel .three]
fstp st0
fninit
fld qword [rel .one]
fdiv qword [rel .three]
fstp tword [rel .result_9]

; fnsave after a 53-bit operation sets 64 bits
set_cw_precision_rounding x87_prec_64, x87_round_nearest
fld qword [rel .one]
fdiv qword [rel .three]
fstp st0
fnsave [rel .fnsave_area]
fld qword [rel .one]
fdiv qword [rel .three]
fstp tword [rel .result_10]

; The rounding control in MXCSR does not change a 53-bit operation
set_cw_precision_rounding x87_prec_64, x87_round_nearest
fld qword [rel .one]
fdiv qword [rel .three]
fstp st0
ldmxcsr [rel .mxcsr_round_up]
fld qword [rel .one]
fdiv qword [rel .three]
fstp tword [rel .result_11]
ldmxcsr [rel .mxcsr_default]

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
.three:
dq 3.0
.mxcsr_round_up:
dd 0x5f80
.mxcsr_default:
dd 0x1f80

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

.fnsave_area:
times 108 db 0
