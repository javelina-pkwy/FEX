%ifdef CONFIG
{
  "RegData": {
    "XMM0":  ["0xaaaaaaaaaaaaa800", "0x3ffd"],
    "XMM1":  ["0xaaaaaaaaaaaab000", "0xbffd"],
    "XMM2":  ["0xb504f333f9de6000", "0x3fff"],
    "XMM3":  ["0x9999999999999800", "0x3ffd"],
    "XMM4":  ["0x8f5c28f5c28f5800", "0x3ffb"],
    "XMM5":  ["0xaaaaaaaaaaaab000", "0x3ffd"],
    "XMM6":  ["0xaaaaaaaaaaaaa800", "0xbffd"],
    "XMM7":  ["0xb504f333f9de6800", "0x3fff"],
    "XMM8":  ["0x999999999999a000", "0x3ffd"],
    "XMM9":  ["0x8f5c28f5c28f6000", "0x3ffb"],
    "XMM10": ["0xaaaaaaaaaaaaa800", "0x3ffd"],
    "XMM11": ["0xaaaaaaaaaaaaa800", "0xbffd"],
    "XMM12": ["0xb504f333f9de6000", "0x3fff"],
    "XMM13": ["0x9999999999999800", "0x3ffd"],
    "XMM14": ["0x8f5c28f5c28f5800", "0x3ffb"],
    "XMM15": ["0x0000000000000000", "0x8000"]
  }
}
%endif

%include "x87cw.mac"

; With 53 bits of precision, each result rounds to a double in the direction of the rounding control.

; Args: the index of the first of five results
%macro round_results 1
  ; 1.0 / 3.0
  fld qword [rel .one]
  fdiv qword [rel .three]
  fstp tword [rel .result_0 + (%1 + 0) * 16]

  ; -1.0 / 3.0
  fld qword [rel .neg_one]
  fdiv qword [rel .three]
  fstp tword [rel .result_0 + (%1 + 1) * 16]

  ; sqrt(2.0)
  fld qword [rel .two]
  fsqrt
  fstp tword [rel .result_0 + (%1 + 2) * 16]

  ; 0.1 + 0.2
  fld qword [rel .tenth]
  fadd qword [rel .fifth]
  fstp tword [rel .result_0 + (%1 + 3) * 16]

  ; 0.1 * 0.7
  fld qword [rel .tenth]
  fmul qword [rel .seven_tenths]
  fstp tword [rel .result_0 + (%1 + 4) * 16]
%endmacro

mov rsp, 0xe000_1000

finit

set_cw_precision_rounding x87_prec_64, x87_round_down
round_results 0

set_cw_precision_rounding x87_prec_64, x87_round_up
round_results 5

set_cw_precision_rounding x87_prec_64, x87_round_towards_zero
round_results 10

; With round down, x - x is -0.0
set_cw_precision_rounding x87_prec_64, x87_round_down
fld qword [rel .tenth]
fsub qword [rel .tenth]
fstp tword [rel .result_15]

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
movups xmm13, [rel .result_13]
movups xmm14, [rel .result_14]
movups xmm15, [rel .result_15]

hlt

align 4096
.one:
dq 1.0
.neg_one:
dq -1.0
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
.result_13:
dq 0, 0
.result_14:
dq 0, 0
.result_15:
dq 0, 0
