; Function declarations must precede definitions with function pointers.
; RUN: llvm-spirv %s -spirv-ext=+SPV_INTEL_function_pointers -o %t.spv
; RUN: llvm-spirv %t.spv -to-text -o - | FileCheck %s
; RUN: spirv-val %t.spv
; RUN: llvm-spirv -r %t.spv -o %t.rev.bc
; RUN: llvm-dis %t.rev.bc -o - | FileCheck %s --check-prefix=CHECK-LLVM

; CHECK-DAG: Name [[#F:]] "f"
; CHECK-DAG: Name [[#G:]] "g"
; CHECK-DAG: Function [[#]] [[#G]]
; CHECK: Function [[#]] [[#F]]

; CHECK-LLVM: @t = addrspace(1) constant [2 x ptr] [ptr @f, ptr @g]
; CHECK-LLVM-DAG: define spir_func void @f(
; CHECK-LLVM-DAG: declare spir_func void @g()

target datalayout = "e-i64:64-n8:16:32:64-G1"
target triple = "spirv64-unknown-unknown"

@t = addrspace(1) constant [2 x ptr] [ptr @f, ptr @g]

declare spir_func void @g()

define spir_func void @f() {
  ret void
}
