; When the caller is a vector compute function, the helper must be a VectorCompute
; function too, and it must be a separate helper from the one used by non-VC callers
; in the same module.

; RUN: llvm-as %s -o %t.bc
; RUN: llvm-spirv %t.bc --spirv-ext=+SPV_INTEL_vector_compute -spirv-text -o %t.spt
; RUN: FileCheck %s --input-file %t.spt --check-prefix=CHECK-SPIRV
; RUN: FileCheck %s --input-file %t.spt --check-prefix=CHECK-VC-DECOR
; RUN: llvm-spirv %t.bc --spirv-ext=+SPV_INTEL_vector_compute -o %t.spv
; RUN: llvm-spirv -r %t.spv -o %t.rev.bc
; RUN: llvm-dis %t.rev.bc -o %t.rev.ll
; RUN: FileCheck %s --input-file %t.rev.ll --check-prefix=CHECK-LLVM --implicit-check-not=spirv.llvm_

; CHECK-SPIRV-DAG: EntryPoint [[#]] [[#FOO_VC:]] "foo_vc"
; CHECK-SPIRV-DAG: EntryPoint [[#]] [[#FOO:]] "foo"
; CHECK-SPIRV-DAG: Name [[#MEMSET_VC:]] "spirv.llvm_memset_p1_i64.vc"
; CHECK-SPIRV-DAG: Name [[#MEMSET:]] "spirv.llvm_memset_p1_i64"
; CHECK-SPIRV-DAG: Name [[#UMUL_VC:]] "spirv.llvm_umul_with_overflow_i32.vc"
; CHECK-SPIRV-DAG: Name [[#UMUL:]] "spirv.llvm_umul_with_overflow_i32"
; CHECK-SPIRV-DAG: Name [[#BITREV_VC:]] "llvm_bitreverse_i32.vc"
; CHECK-SPIRV-DAG: Name [[#BITREV:]] "llvm_bitreverse_i32"
; CHECK-SPIRV-DAG: Decorate [[#FOO_VC]] VectorComputeFunctionINTEL
; CHECK-SPIRV-DAG: Decorate [[#MEMSET_VC]] VectorComputeFunctionINTEL
; CHECK-SPIRV-DAG: Decorate [[#UMUL_VC]] VectorComputeFunctionINTEL
; CHECK-SPIRV-DAG: Decorate [[#BITREV_VC]] VectorComputeFunctionINTEL

; Each kernel passes its own values to its own helpers.
; CHECK-SPIRV: Function [[#]] [[#FOO_VC]]
; CHECK-SPIRV-NEXT: FunctionParameter [[#]] [[#PTR_VC:]]
; CHECK-SPIRV-NEXT: FunctionParameter [[#]] [[#LEN_VC:]]
; CHECK-SPIRV-NEXT: FunctionParameter [[#]] [[#A_VC:]]
; CHECK-SPIRV-NEXT: FunctionParameter [[#]] [[#B_VC:]]
; CHECK-SPIRV: FunctionCall [[#]] [[#]] [[#MEMSET_VC]] [[#PTR_VC]] [[#]] [[#LEN_VC]] [[#]]
; CHECK-SPIRV: FunctionCall [[#]] [[#MUL_VC:]] [[#UMUL_VC]] [[#A_VC]] [[#B_VC]]
; CHECK-SPIRV: CompositeExtract [[#]] [[#V_VC:]] [[#MUL_VC]] 0
; CHECK-SPIRV: FunctionCall [[#]] [[#]] [[#BITREV_VC]] [[#V_VC]]
; CHECK-SPIRV: Function [[#]] [[#FOO]]
; CHECK-SPIRV-NEXT: FunctionParameter [[#]] [[#PTR:]]
; CHECK-SPIRV-NEXT: FunctionParameter [[#]] [[#LEN:]]
; CHECK-SPIRV-NEXT: FunctionParameter [[#]] [[#A:]]
; CHECK-SPIRV-NEXT: FunctionParameter [[#]] [[#B:]]
; CHECK-SPIRV: FunctionCall [[#]] [[#]] [[#MEMSET]] [[#PTR]] [[#]] [[#LEN]] [[#]]
; CHECK-SPIRV: FunctionCall [[#]] [[#MUL:]] [[#UMUL]] [[#A]] [[#B]]
; CHECK-SPIRV: CompositeExtract [[#]] [[#V:]] [[#MUL]] 0
; CHECK-SPIRV: FunctionCall [[#]] [[#]] [[#BITREV]] [[#V]]

; Exactly the VC kernel and its three helpers are vector compute functions.
; CHECK-VC-DECOR-COUNT-4: VectorComputeFunctionINTEL
; CHECK-VC-DECOR-NOT: VectorComputeFunctionINTEL

; memset and umul read back as intrinsics; bitreverse stays a function per mode.
; CHECK-LLVM: define spir_kernel void @foo_vc({{.*}}) #[[#ATTR_VC:]] {
; CHECK-LLVM: call void @llvm.memset.p1.i64(ptr addrspace(1) %p, i8 0, i64 %n, i1 false)
; CHECK-LLVM: call { i32, i1 } @llvm.umul.with.overflow.i32(i32 %a, i32 %b)
; CHECK-LLVM: call spir_func i32 @llvm_bitreverse_i32.vc(i32 %v)
; CHECK-LLVM: define spir_kernel void @foo({{.*}}) #[[#ATTR:]]
; CHECK-LLVM: call void @llvm.memset.p1.i64(ptr addrspace(1) %p, i8 0, i64 %n, i1 false)
; CHECK-LLVM: call { i32, i1 } @llvm.umul.with.overflow.i32(i32 %a, i32 %b)
; CHECK-LLVM: call spir_func i32 @llvm_bitreverse_i32(i32 %v)

; Only the VC kernel is a vector compute function, as in the input. Functions
; with equal attributes share a group, so check each kernel's own group.
; CHECK-LLVM: attributes #[[#ATTR_VC]] = { {{.*}}"VCFunction"
; CHECK-LLVM: attributes #[[#ATTR]] = {
; CHECK-LLVM-NOT: "VCFunction"
; CHECK-LLVM-SAME: }

target datalayout = "e-i64:64-v16:16-v24:32-v32:32-v48:64-v96:128-v192:256-v256:256-v512:512-v1024:1024-n8:16:32:64"
target triple = "spir64-unknown-unknown"

define spir_kernel void @foo_vc(ptr addrspace(1) %p, i64 %n, i32 %a, i32 %b) #0 {
  call void @llvm.memset.p1.i64(ptr addrspace(1) %p, i8 0, i64 %n, i1 false)
  %r = call { i32, i1 } @llvm.umul.with.overflow.i32(i32 %a, i32 %b)
  %v = extractvalue { i32, i1 } %r, 0
  %rev = call i32 @llvm.bitreverse.i32(i32 %v)
  store i32 %rev, ptr addrspace(1) %p
  ret void
}

define spir_kernel void @foo(ptr addrspace(1) %p, i64 %n, i32 %a, i32 %b) {
  call void @llvm.memset.p1.i64(ptr addrspace(1) %p, i8 0, i64 %n, i1 false)
  %r = call { i32, i1 } @llvm.umul.with.overflow.i32(i32 %a, i32 %b)
  %v = extractvalue { i32, i1 } %r, 0
  %rev = call i32 @llvm.bitreverse.i32(i32 %v)
  store i32 %rev, ptr addrspace(1) %p
  ret void
}

declare void @llvm.memset.p1.i64(ptr addrspace(1), i8, i64, i1 immarg)
declare { i32, i1 } @llvm.umul.with.overflow.i32(i32, i32)
declare i32 @llvm.bitreverse.i32(i32)

attributes #0 = { "VCFunction" }
