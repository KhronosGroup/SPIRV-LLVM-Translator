; Without SPV_INTEL_blocking_pipes the builtin stays a call; its declaration must precede @h.
; RUN: llvm-spirv %s -o %t.spv
; RUN: llvm-spirv %t.spv -to-text -o - | FileCheck %s
; RUN: spirv-val %t.spv
; RUN: llvm-spirv -r %t.spv -o %t.rev.bc
; RUN: llvm-dis %t.rev.bc -o - | FileCheck %s --check-prefix=CHECK-LLVM

; CHECK-DAG: Name [[#H:]] "h"
; CHECK-DAG: Name [[#RD:]] "_Z29__spirv_ReadPipeBlockingINTELIiEv8ocl_pipePiii"
; CHECK: Function [[#]] [[#RD]]
; CHECK: Function [[#]] [[#H]]

; CHECK-LLVM-DAG: define spir_func void @h(
; CHECK-LLVM-DAG: declare spir_func void @__read_pipe_2_bl(

target datalayout = "e-i64:64-n8:16:32:64-G1"
target triple = "spirv64-unknown-unknown"

declare spir_func void @_Z29__spirv_ReadPipeBlockingINTELIiEv8ocl_pipePiii(target("spirv.Pipe", 0), ptr addrspace(4), i32, i32)

define spir_func void @h(target("spirv.Pipe", 0) %pipe, ptr addrspace(4) %dst) {
  call spir_func void @_Z29__spirv_ReadPipeBlockingINTELIiEv8ocl_pipePiii(target("spirv.Pipe", 0) %pipe, ptr addrspace(4) %dst, i32 4, i32 4)
  ret void
}
