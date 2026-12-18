; A pointer parameter without an align attribute gets Alignment 1 if it is
; accessed with less alignment than its inferred pointee type.

; RUN: llvm-spirv %s -spirv-text -o - | FileCheck %s --check-prefixes=CHECK-SPIRV,CHECK-DEC
; RUN: llvm-spirv %s --spirv-ext=+SPV_KHR_untyped_pointers -spirv-text -o - | FileCheck %s --check-prefix=CHECK-DEC
; RUN: llvm-spirv %s -o %t.spv
; RUN: spirv-val %t.spv
; RUN: llvm-spirv -r %t.spv -o - | llvm-dis | FileCheck %s --check-prefix=CHECK-LLVM

target datalayout = "e-i64:64-v16:16-v24:32-v32:32-v48:64-v96:128-v192:256-v256:256-v512:512-v1024:1024-n8:16:32:64"
target triple = "spir64-unknown-unknown"

; CHECK-DEC: Name [[MIXED:[0-9]+]] "mixed"
; CHECK-DEC: Name [[MEMSET:[0-9]+]] "memset"
; CHECK-DEC: Name [[ATOMIC:[0-9]+]] "atomic"
; CHECK-DEC: Name [[SELECT:[0-9]+]] "select"
; CHECK-DEC-NOT: Alignment
; CHECK-DEC: Decorate [[MIXED]] Alignment 1
; CHECK-DEC-NEXT: Decorate [[MEMSET]] Alignment 1
; CHECK-DEC-NEXT: Decorate [[ATOMIC]] Alignment 1
; CHECK-DEC-NEXT: Decorate [[SELECT]] Alignment 1
; CHECK-DEC-NOT: Alignment

; CHECK-SPIRV: TypeInt [[INT:[0-9]+]] 32 0
; CHECK-SPIRV: TypePointer [[INTPTR:[0-9]+]] 5 [[INT]]
; CHECK-SPIRV: FunctionParameter [[INTPTR]] [[MIXED]]

; CHECK-LLVM: ptr addrspace(1) align 1 %mixed

define spir_kernel void @test_mixed(ptr addrspace(1) %mixed, <4 x i8> %v, i64 %id) {
entry:
  %vec.ptr = getelementptr inbounds i32, ptr addrspace(1) %mixed, i64 %id
  store <4 x i8> %v, ptr addrspace(1) %vec.ptr, align 4
  %byte.ptr = getelementptr inbounds i8, ptr addrspace(1) %mixed, i64 %id
  store i8 0, ptr addrspace(1) %byte.ptr, align 1
  ret void
}

define spir_kernel void @test_memset(ptr addrspace(1) %memset, i64 %id) {
entry:
  %ptr = getelementptr inbounds i32, ptr addrspace(1) %memset, i64 %id
  store i32 0, ptr addrspace(1) %ptr, align 4
  call void @llvm.memset.p1.i64(ptr addrspace(1) %memset, i8 0, i64 4, i1 false)
  ret void
}

define spir_kernel void @test_atomic(ptr addrspace(1) %atomic, i64 %id) {
entry:
  %ptr = getelementptr inbounds i32, ptr addrspace(1) %atomic, i64 %id
  store i32 0, ptr addrspace(1) %ptr, align 4
  %old = atomicrmw add ptr addrspace(1) %atomic, i32 1 seq_cst, align 2
  ret void
}

define spir_kernel void @test_select(ptr addrspace(1) %select, i1 %c, i64 %id) {
entry:
  %ptr = getelementptr inbounds i32, ptr addrspace(1) %select, i64 %id
  store i32 0, ptr addrspace(1) %ptr, align 4
  %byte.ptr = getelementptr inbounds i8, ptr addrspace(1) %select, i64 %id
  %sel = select i1 %c, ptr addrspace(1) %select, ptr addrspace(1) %byte.ptr
  store i8 0, ptr addrspace(1) %sel, align 1
  ret void
}

declare void @llvm.memset.p1.i64(ptr addrspace(1), i8, i64, i1)

!opencl.spir.version = !{!0}
!spirv.Source = !{!1}

!0 = !{i32 1, i32 2}
!1 = !{i32 4, i32 100000}
