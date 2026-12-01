%ifdef CONFIG
{
  "RegData": {
    "RBX": "0x0100404001000145",
    "RCX": "0x0100400000004500",
    "RDX": "0x0100400000000100",
    "RSI": "0x0000000001004000",
    "R8":  "0x0000010040000100"
  }
}
%endif

%include "x87cw.mac"

; With 53 bits of precision, a compare gives the same flags for doubles and for values that are not doubles.

; Appends CF, PF and ZF to the register in the argument
%macro append_eflags 1
  pushfq
  pop rax
  and eax, 0x45
  shl %1, 8
  or %1, rax
%endmacro

; Appends C0, C2 and C3 to the register in the argument
%macro append_status 1
  fnstsw ax
  and eax, 0x4500
  shl %1, 16
  or %1, rax
%endmacro

mov rsp, 0xe000_1000

finit
set_cw_precision_rounding x87_prec_64, x87_round_nearest

mov ebx, 0
mov ecx, 0
mov edx, 0
mov esi, 0
mov r8d, 0

; 1.0 < 2.0
fld qword [rel .two]
fld qword [rel .one]
fcomip st0, st1
append_eflags rbx
fstp st0

; 2.0 > 1.0
fld qword [rel .one]
fld qword [rel .two]
fcomip st0, st1
append_eflags rbx
fstp st0

; 1.0 == 1.0
fld qword [rel .one]
fld qword [rel .one]
fcomip st0, st1
append_eflags rbx
fstp st0

; +0.0 == -0.0
fld qword [rel .neg_zero]
fldz
fcomip st0, st1
append_eflags rbx
fstp st0

; -1.0 < 1.0
fld qword [rel .one]
fld qword [rel .neg_one]
fcomip st0, st1
append_eflags rbx
fstp st0

; pi > 3.0, and pi is not a double
fld qword [rel .three]
fldpi
fcomip st0, st1
append_eflags rbx
fstp st0

; 3.0 < pi
fldpi
fld qword [rel .three]
fcomip st0, st1
append_eflags rbx
fstp st0

; A NaN is unordered
fld qword [rel .one]
fld qword [rel .qnan]
fucomip st0, st1
append_eflags rbx
fstp st0

; 1.0 / 3.0 with 53 bits < 1.0 / 3.0 with 64 bits
fld tword [rel .third]
fld qword [rel .one]
fdiv qword [rel .three]
fcomip st0, st1
append_eflags rsi
fstp st0

; 1.0 / 3.0 with 64 bits > 1.0 / 3.0 with 53 bits
fld qword [rel .one]
fdiv qword [rel .three]
fld tword [rel .third]
fcomip st0, st1
append_eflags rsi
fstp st0

; A result == its copy
fld qword [rel .one]
fdiv qword [rel .three]
fld st0
fcomip st0, st1
append_eflags rsi
fstp st0

; Infinity > the largest double
fld qword [rel .max]
fld qword [rel .inf]
fcomip st0, st1
append_eflags rsi
fstp st0

; 1.5 < double 2.0
fld qword [rel .one_and_half]
fcom qword [rel .two]
append_status rcx

; 1.5 == double 1.5
fcom qword [rel .one_and_half]
append_status rcx

; 1.5 > float 1.0
fcom dword [rel .float_one]
append_status rcx

; 1.5 and a NaN are unordered
fcomp qword [rel .qnan]
append_status rcx

; -1.5 < 0.0
fld qword [rel .neg_one_and_half]
ftst
append_status rdx
fstp st0

; +0.0 == 0.0
fldz
ftst
append_status rdx
fstp st0

; 1.5 > 0.0
fld qword [rel .one_and_half]
ftst
append_status rdx

; 1.5 < integer 2
ficom word [rel .int16_two]
append_status rdx

; 1.5 > integer 1
ficomp dword [rel .int32_one]
append_status r8

; 1.5 < 2.0
fld qword [rel .two]
fld qword [rel .one_and_half]
fcompp
append_status r8

; 1.5 == 1.5
fld qword [rel .one_and_half]
fld qword [rel .one_and_half]
fucompp
append_status r8

; 3.0 < pi
fldpi
fld qword [rel .three]
fcompp
append_status r8

hlt

align 4096
.one:
dq 1.0
.neg_one:
dq -1.0
.one_and_half:
dq 1.5
.neg_one_and_half:
dq -1.5
.two:
dq 2.0
.three:
dq 3.0
.neg_zero:
dq -0.0
.max:
dq 0x7fefffffffffffff
.inf:
dq 0x7ff0000000000000
.qnan:
dq 0x7ff8000000000001
.third:
dq 0xaaaaaaaaaaaaaaab
dw 0x3ffd
.float_one:
dd 1.0
.int32_one:
dd 1
.int16_two:
dw 2
