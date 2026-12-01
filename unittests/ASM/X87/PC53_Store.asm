%ifdef CONFIG
{
  "RegData": {
    "RAX": "0x000000003dcccccd",
    "RBX": "0x3fd5555555555555",
    "RCX": "0x000000007f800000",
    "RDX": "0x00000000000116c2",
    "RSI": "0x400921fb54442d18",
    "RDI": "0x0000000040490fdb",
    "R8":  "0x7ff0000000000000",
    "R9":  "0x0008000000000000",
    "R10": "0x0000000000000002",
    "R11": "0xfffffffffffffffe",
    "R12": "0x000000003dcccccc",
    "R13": "0x00000000bdcccccc",
    "R14": "0x8000000000000000",
    "R15": "0x000000003fc00000"
  }
}
%endif

%include "x87cw.mac"

; With 53 bits of precision, a store rounds the value to the format in memory with the rounding control.

mov rsp, 0xe000_1000

finit
set_cw_precision_rounding x87_prec_64, x87_round_nearest

; 0.1 as a float
fld qword [rel .tenth]
fstp dword [rel .result_0]

; 1.0 / 3.0 as a double
fld qword [rel .one]
fdiv qword [rel .three]
fstp qword [rel .result_1]

; A double that is too large for a float gives infinity
fld qword [rel .large]
fstp dword [rel .result_2]

; A double that is too small for a normal float gives a denormal float
fld qword [rel .small]
fstp dword [rel .result_3]

; pi, which is not a double, as a double
fldpi
fstp qword [rel .result_4]

; pi as a float
fldpi
fstp dword [rel .result_5]

; The largest double * 2.0 as a double gives infinity
fld qword [rel .max]
fmul qword [rel .two]
fstp qword [rel .result_6]

; The smallest normal double / 2.0 as a double gives a denormal double
fld qword [rel .min]
fdiv qword [rel .two]
fstp qword [rel .result_7]

; 2.5 as an integer rounds to even
fld qword [rel .two_and_half]
fistp dword [rel .result_8]

; -2.5 as a 64-bit integer rounds to even
fld qword [rel .neg_two_and_half]
fistp qword [rel .result_9]

; 0.1 as a float with round down
set_cw_precision_rounding x87_prec_64, x87_round_down
fld qword [rel .tenth]
fstp dword [rel .result_10]

; -0.1 as a float with round up
set_cw_precision_rounding x87_prec_64, x87_round_up
fld qword [rel .neg_tenth]
fstp dword [rel .result_11]

; -0.0 as a double
set_cw_precision_rounding x87_prec_64, x87_round_nearest
fldz
fchs
fstp qword [rel .result_12]

; 1.5 as a float, and the value stays on the stack
fld qword [rel .one_and_half]
fst dword [rel .result_13]
fstp st0

mov rax, [rel .result_0]
mov rbx, [rel .result_1]
mov rcx, [rel .result_2]
mov rdx, [rel .result_3]
mov rsi, [rel .result_4]
mov rdi, [rel .result_5]
mov r8, [rel .result_6]
mov r9, [rel .result_7]
mov r10, [rel .result_8]
mov r11, [rel .result_9]
mov r12, [rel .result_10]
mov r13, [rel .result_11]
mov r14, [rel .result_12]
mov r15, [rel .result_13]

hlt

align 4096
.one:
dq 1.0
.one_and_half:
dq 1.5
.two:
dq 2.0
.two_and_half:
dq 2.5
.neg_two_and_half:
dq -2.5
.three:
dq 3.0
.tenth:
dq 0.1
.neg_tenth:
dq -0.1
.large:
dq 1.0e300
.small:
dq 1.0e-40
.max:
dq 0x7fefffffffffffff
.min:
dq 0x0010000000000000

.result_0:
dq 0
.result_1:
dq 0
.result_2:
dq 0
.result_3:
dq 0
.result_4:
dq 0
.result_5:
dq 0
.result_6:
dq 0
.result_7:
dq 0
.result_8:
dq 0
.result_9:
dq 0
.result_10:
dq 0
.result_11:
dq 0
.result_12:
dq 0
.result_13:
dq 0
