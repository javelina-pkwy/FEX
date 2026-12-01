%ifdef CONFIG
{
  "RegData": {
    "XMM0": ["0xaaaaaaaaaaaaa801", "0x3ffd"],
    "XMM1": ["0x999999999999a000", "0x3ffd"],
    "XMM2": ["0xa3d70a3d70a3e000", "0x3ff8"],
    "XMM3": ["0xe666666666666800", "0x3ffe"],
    "XMM4": ["0xb504f333f9de6800", "0x3fff"],
    "XMM5": ["0x8000000000000000", "0x3fff"],
    "XMM6": ["0xd5119ce075f70000", "0x3ffe"],
    "XMM7": ["0xc1848f353fbf3800", "0x3ffd"]
  }
}
%endif

%include "x87cw.mac"

; With 53 bits of precision, each result is the exact result rounded to a double.

mov rsp, 0xe000_1000

finit
set_cw_precision_rounding x87_prec_64, x87_round_nearest

; 1.0 / 3.0
fld qword [rel .one]
fdiv qword [rel .three]
fstp tword [rel .result_0]

; 0.1 + 0.2
fld qword [rel .tenth]
fadd qword [rel .fifth]
fstp tword [rel .result_1]

; 0.1 * 0.1
fld qword [rel .tenth]
fmul qword [rel .tenth]
fstp tword [rel .result_2]

; 1.0 - 0.1
fld qword [rel .one]
fsub qword [rel .tenth]
fstp tword [rel .result_3]

; sqrt(2.0)
fld qword [rel .two]
fsqrt
fstp tword [rel .result_4]

; (1.0 / 3.0) * 3.0 rounds to 1.0
fld qword [rel .one]
fdiv qword [rel .three]
fmul qword [rel .three]
fstp tword [rel .result_5]

; ((0.1 * 0.7 + 0.2) * 0.7 + 1.0) * 0.7, each step rounds
fld qword [rel .tenth]
fmul qword [rel .seven_tenths]
fadd qword [rel .fifth]
fmul qword [rel .seven_tenths]
fadd qword [rel .one]
fmul qword [rel .seven_tenths]
fstp tword [rel .result_6]

; sqrt(0.1 / 0.7)
fld qword [rel .tenth]
fdiv qword [rel .seven_tenths]
fsqrt
fstp tword [rel .result_7]

movups xmm0, [rel .result_0]
movups xmm1, [rel .result_1]
movups xmm2, [rel .result_2]
movups xmm3, [rel .result_3]
movups xmm4, [rel .result_4]
movups xmm5, [rel .result_5]
movups xmm6, [rel .result_6]
movups xmm7, [rel .result_7]

hlt

align 4096
.one:
dq 1.0
.two:
dq 2.0
.three:
dq 3.0
.tenth:
dq 0.1
.fifth:
dq 0.2
.seven_tenths:
dq 0.7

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
