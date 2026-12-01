%ifdef CONFIG
{
  "RegData": {
    "MM7": ["0xe000000000000000", "0xc001"],
    "MM6": ["0xc000000000000000", "0x3fff"],
    "MM5": ["0xdecbe3f9990e9000", "0x4001"],
    "MM4": ["0x9487ed5110b46000", "0xc001"]
  }
}
%endif

%include "x87cw.mac"

; With 53 bits of precision, the stack instructions move doubles and values that are not doubles between the registers.
; The results stay in the x87 registers.

mov rsp, 0xe000_1000

finit
set_cw_precision_rounding x87_prec_64, x87_round_nearest

; mm7 = 1.5
fld qword [rel .one_and_half]
; mm6 = pi, which is not a double
fldpi
; mm6 = 1.5, mm7 = pi
fxch st1
; mm5 = pi
fld st1
; mm5 = pi + 1.5, which rounds to a double
fadd st0, st1
; mm7 = pi + 1.5
fst st2
; mm4 = 1.0
fld1
; st0 is mm5
fincstp
; mm5 = (pi + 1.5) * 1.5
fmul st0, st1
; st0 is mm4
fdecstp
; mm4 = pi + 1.5, mm7 = 1.0
fxch st3
; mm3 = -7.0
fild dword [rel .int32]
; mm7 = -7.0
fstp st4
; mm4 = -(pi + 1.5)
fchs

hlt

align 4096
.one_and_half:
dq 1.5
.int32:
dd -7
