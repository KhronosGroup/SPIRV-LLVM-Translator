; Pointer parameters that get no new Alignment decoration.

; RUN: llvm-spirv %s -spirv-text -o - | FileCheck %s
; RUN: llvm-spirv %s -o %t.spv
; RUN: spirv-val %t.spv

target datalayout = "e-i64:64-v16:16-v24:32-v32:32-v48:64-v96:128-v192:256-v256:256-v512:512-v1024:1024-n8:16:32:64"
target triple = "spir64-unknown-unknown"

%struct.S = type { i32, i32 }

; CHECK: Name [[ATTR:[0-9]+]] "attr"
; CHECK: Name [[ALIGNED_ARG:[0-9]+]] "aligned.arg"
; CHECK-NOT: Alignment
; CHECK: Decorate [[ATTR]] Alignment 2
; CHECK-NOT: Alignment
; CHECK: Decorate [[ALIGNED_ARG]] Alignment 4
; CHECK-NOT: Alignment

define spir_kernel void @test_aligned(ptr addrspace(1) %aligned, i64 %id) {
entry:
  %ptr = getelementptr inbounds i32, ptr addrspace(1) %aligned, i64 %id
  store i32 0, ptr addrspace(1) %ptr, align 4
  ret void
}

define spir_kernel void @test_bytes(ptr addrspace(1) %bytes, i64 %id) {
entry:
  %ptr = getelementptr inbounds i8, ptr addrspace(1) %bytes, i64 %id
  store i8 0, ptr addrspace(1) %ptr, align 1
  ret void
}

define spir_kernel void @test_attr(ptr addrspace(1) align 2 %attr, i64 %id) {
entry:
  %ptr = getelementptr inbounds i32, ptr addrspace(1) %attr, i64 %id
  store i32 0, ptr addrspace(1) %ptr, align 4
  %byte.ptr = getelementptr inbounds i8, ptr addrspace(1) %attr, i64 %id
  store i8 0, ptr addrspace(1) %byte.ptr, align 1
  ret void
}

define spir_func void @test_byval(ptr byval(%struct.S) %byval, i64 %id) {
entry:
  store i32 0, ptr %byval, align 4
  %byte.ptr = getelementptr inbounds i8, ptr %byval, i64 %id
  store i8 0, ptr %byte.ptr, align 1
  ret void
}

define spir_kernel void @test_call_aligned(ptr addrspace(1) %call.aligned, i64 %id) {
entry:
  %ptr = getelementptr inbounds i32, ptr addrspace(1) %call.aligned, i64 %id
  store i32 0, ptr addrspace(1) %ptr, align 4
  call spir_func void @aligned_helper(ptr addrspace(1) %call.aligned, i64 %id)
  ret void
}

define internal spir_func void @aligned_helper(ptr addrspace(1) align 4 %aligned.arg, i64 %id) #0 {
entry:
  %byte.ptr = getelementptr inbounds i8, ptr addrspace(1) %aligned.arg, i64 %id
  store i8 0, ptr addrspace(1) %byte.ptr, align 1
  ret void
}

attributes #0 = { noinline }

!opencl.spir.version = !{!0}
!spirv.Source = !{!1}

!0 = !{i32 1, i32 2}
!1 = !{i32 4, i32 100000}
