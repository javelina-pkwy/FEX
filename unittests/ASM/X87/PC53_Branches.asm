%ifdef CONFIG
{
  "RegData": {
    "RBX":  "0x1",
    "XMM0": ["0xfffffffffffff800", "0x3ffe"],
    "XMM1": ["0xbffffffffffff800", "0x4000"],
    "XMM2": ["0xaaaaaaaaaaaaa800", "0x3ffd"],
    "XMM3": ["0xaaaaaaaaaaaaaaab", "0x3ffd"]
  }
}
%endif

%include "x87cw.mac"

; With 53 bits of precision, x87 values stay correct across branches, a loop, a call and a return.

mov rsp, 0xe000_1000

finit
set_cw_precision_rounding x87_prec_64, x87_round_nearest

; The sum of ten 0.1 is not 1.0
fldz
mov ecx, 10
.sum_loop:
fadd qword [rel .tenth]
dec ecx
jnz .sum_loop
fld st0
fstp tword [rel .result_0]

; A branch on a compare: 1.0 > the sum
mov ebx, 0
fld1
fcomip st0, st1
jbe .not_above
mov ebx, 1
.not_above:

; The sum * 3.0 in a function
call .triple
fstp tword [rel .result_1]

; The same code does 1.0 / 3.0 with 53 bits, then with 64 bits
lea rdi, [rel .result_2]
mov ecx, 2
.precision_loop:
fld qword [rel .one]
fdiv qword [rel .three]
fstp tword [rdi]
add rdi, 16
set_cw_precision_rounding x87_prec_80, x87_round_nearest
dec ecx
jnz .precision_loop

movups xmm0, [rel .result_0]
movups xmm1, [rel .result_1]
movups xmm2, [rel .result_2]
movups xmm3, [rel .result_3]

hlt

.triple:
fmul qword [rel .three]
ret

align 4096
.one:
dq 1.0
.three:
dq 3.0
.tenth:
dq 0.1

.result_0:
dq 0, 0
.result_1:
dq 0, 0
.result_2:
dq 0, 0
.result_3:
dq 0, 0
