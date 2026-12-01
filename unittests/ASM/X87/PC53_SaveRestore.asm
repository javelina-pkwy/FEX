%ifdef CONFIG
{
  "RegData": {
    "XMM0": ["0x8000000000000000", "0x3fff"],
    "XMM1": ["0xc90fdaa22168c235", "0x4000"],
    "XMM2": ["0x9000000000000000", "0x4001"],
    "XMM3": ["0xb000000000000000", "0x4001"],
    "XMM4": ["0xc90fdaa22168c235", "0x4000"],
    "XMM5": ["0xc000000000000800", "0x4000"],
    "XMM6": ["0xc000000000000000", "0x0"]
  }
}
%endif

%include "x87cw.mac"

; With 53 bits of precision, the instructions that save and restore the x87 registers keep the values.
; MMX reads the significand of an x87 register.

mov rsp, 0xe000_1000

finit
set_cw_precision_rounding x87_prec_64, x87_round_nearest

; st2 = 1.5 * 3.0, st1 = pi, st0 = 1.0
fld qword [rel .one_and_half]
fmul qword [rel .three]
fldpi
fld1

; fxsave writes the three registers. fxrstor after fninit reads them, and the precision control.
fxsave [rel .fxsave_area]
fninit
fxrstor [rel .fxsave_area]

; 4.5 + 1.0
faddp st2, st0
fxch st1
fstp tword [rel .result_3]
fstp tword [rel .result_4]

; (0.1 + 0.2) * 10.0 with fnsave and frstor between the operations
fld qword [rel .tenth]
fadd qword [rel .fifth]
fnsave [rel .fnsave_area]
frstor [rel .fnsave_area]
fmul qword [rel .ten]
fstp tword [rel .result_5]

; MMX reads the significand of 1.5 + 1.5
fld qword [rel .one_and_half]
fadd qword [rel .one_and_half]
movq2dq xmm6, mm7

; The three registers that fxsave wrote
movups xmm0, [rel .fxsave_area + 32]
movups xmm1, [rel .fxsave_area + 48]
movups xmm2, [rel .fxsave_area + 64]

movups xmm3, [rel .result_3]
movups xmm4, [rel .result_4]
movups xmm5, [rel .result_5]

hlt

align 4096
.one_and_half:
dq 1.5
.three:
dq 3.0
.ten:
dq 10.0
.tenth:
dq 0.1
.fifth:
dq 0.2

.result_3:
dq 0, 0
.result_4:
dq 0, 0
.result_5:
dq 0, 0

align 16
.fxsave_area:
times 512 db 0

.fnsave_area:
times 108 db 0
