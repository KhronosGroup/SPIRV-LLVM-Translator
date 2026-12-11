; OpenCL mul_hi only covers 8, 16, 32 and 64-bit integers, so other widths
; use the high half of OpUMulExtended / OpSMulExtended.

; RUN: llvm-spirv %s --spirv-ext=+SPV_ALTERA_arbitrary_precision_integers -o %t.spv
; RUN: llvm-spirv %t.spv -to-text -o - | FileCheck %s
; RUN: spirv-val %t.spv

target datalayout = "e-i64:64-v16:16-v24:32-v32:32-v48:64-v96:128-v192:256-v256:256-v512:512-v1024:1024"
target triple = "spir64-unknown-unknown"

; CHECK-DAG: TypeInt [[i24:[0-9]+]] 24 0
; CHECK-DAG: TypeStruct [[i24x2:[0-9]+]] [[i24]] [[i24]]

; CHECK: Function [[i24]] {{[0-9]+}}
; CHECK-NEXT: FunctionParameter [[i24]] [[a:[0-9]+]]
; CHECK-NEXT: FunctionParameter [[i24]] [[b:[0-9]+]]
; CHECK-EMPTY:
; CHECK-NEXT: Label
; CHECK-NEXT: UMulExtended [[i24x2]] [[mul:[0-9]+]] [[a]] [[b]]
; CHECK-NEXT: CompositeExtract [[i24]] [[hi:[0-9]+]] [[mul]] 1
; CHECK-NEXT: ReturnValue [[hi]]

define spir_func i24 @test_umulh_i24(i24 %a, i24 %b) {
  %r = call i24 @llvm.umulh.i24(i24 %a, i24 %b)
  ret i24 %r
}

; CHECK: Function [[i24]] {{[0-9]+}}
; CHECK-NEXT: FunctionParameter [[i24]] [[a:[0-9]+]]
; CHECK-NEXT: FunctionParameter [[i24]] [[b:[0-9]+]]
; CHECK-EMPTY:
; CHECK-NEXT: Label
; CHECK-NEXT: SMulExtended [[i24x2]] [[mul:[0-9]+]] [[a]] [[b]]
; CHECK-NEXT: CompositeExtract [[i24]] [[hi:[0-9]+]] [[mul]] 1
; CHECK-NEXT: ReturnValue [[hi]]

define spir_func i24 @test_smulh_i24(i24 %a, i24 %b) {
  %r = call i24 @llvm.smulh.i24(i24 %a, i24 %b)
  ret i24 %r
}
