; The decoration must stay on the pointer the callee consumes, not on a copy
; that is then cast to the callee's pointer parameter type. @test calls a
; builtin, whose parameter type comes from its mangled name. @test_defined
; calls a function defined before it, whose body uses the pointer as i8 while
; its mangled name says int*: its parameter type comes from the body.

; RUN: llvm-spirv --spirv-ext=+SPV_INTEL_cache_controls,+SPV_INTEL_subgroups -spirv-text %s -o - | FileCheck %s --check-prefix=CHECK-SPIRV
; RUN: llvm-spirv --spirv-ext=+SPV_INTEL_cache_controls,+SPV_INTEL_subgroups %s -o %t.spv
; RUN: llvm-spirv -r %t.spv --spirv-target-env=SPV-IR -o - | llvm-dis -o - | FileCheck %s --check-prefix=CHECK-LLVM

; CHECK-SPIRV: Name [[#Foo:]] "_Z3fooPU3AS1i"
; CHECK-SPIRV-DAG: Decorate [[#GEP:]] CacheControlLoadINTEL 0 0
; CHECK-SPIRV-DAG: Decorate [[#GEP2:]] CacheControlLoadINTEL 0 0
; CHECK-SPIRV-DAG: TypeInt [[#Int8Ty:]] 8 0
; CHECK-SPIRV-DAG: TypeInt [[#Int32Ty:]] 32 0
; CHECK-SPIRV-DAG: TypePointer [[#Int8PtrTy:]] [[#]] [[#Int8Ty]]
; CHECK-SPIRV-DAG: TypePointer [[#Int32PtrTy:]] [[#]] [[#Int32Ty]]
; CHECK-SPIRV: Function [[#]] [[#Foo]]
; CHECK-SPIRV: FunctionEnd
; CHECK-SPIRV: PtrAccessChain [[#Int32PtrTy]] [[#GEP]] [[#]] [[#]]
; CHECK-SPIRV-NOT: Bitcast
; CHECK-SPIRV: SubgroupBlockReadINTEL [[#Int32Ty]] [[#]] [[#GEP]]
; CHECK-SPIRV: PtrAccessChain [[#Int8PtrTy]] [[#GEP2]] [[#]] [[#]]
; CHECK-SPIRV-NOT: Bitcast
; CHECK-SPIRV: FunctionCall [[#]] [[#]] [[#Foo]] [[#GEP2]]

; CHECK-LLVM: %[[#GEP:]] = getelementptr i32, ptr addrspace(1) %buffer, i32 0, !spirv.Decorations ![[#Cache:]]
; CHECK-LLVM: call spir_func i32 @_Z35__spirv_SubgroupBlockReadINTEL_RintPU3AS1Kj(ptr addrspace(1) %[[#GEP]])
; CHECK-LLVM: %[[#GEP2:]] = getelementptr i8, ptr addrspace(1) %buffer, i32 0, !spirv.Decorations ![[#Cache]]
; CHECK-LLVM: call spir_func i8 @_Z3fooPU3AS1i(ptr addrspace(1) %[[#GEP2]])
; CHECK-LLVM: ![[#Cache]] = !{![[#LoadCache:]]}
; CHECK-LLVM: ![[#LoadCache]] = !{i32 6442, i32 0, i32 0}

target triple = "spir64-unknown-unknown"

define spir_func i8 @_Z3fooPU3AS1i(ptr addrspace(1) %p) {
entry:
  %v = load i8, ptr addrspace(1) %p
  ret i8 %v
}

define spir_kernel void @test(ptr addrspace(1) %buffer, ptr addrspace(1) %out) {
entry:
  %v = call spir_func i32 @_Z29intel_sub_group_block_read_uiPU3AS1j(ptr addrspace(1) %buffer), !spirv.DecorationCacheControlINTEL !3
  store i32 %v, ptr addrspace(1) %out
  ret void
}

declare spir_func i32 @_Z29intel_sub_group_block_read_uiPU3AS1j(ptr addrspace(1))

define spir_kernel void @test_defined(ptr addrspace(1) %buffer, ptr addrspace(1) %out) {
entry:
  %v = call spir_func i8 @_Z3fooPU3AS1i(ptr addrspace(1) %buffer), !spirv.DecorationCacheControlINTEL !3
  store i8 %v, ptr addrspace(1) %out
  ret void
}

!spirv.MemoryModel = !{!0}
!spirv.Source = !{!1}
!opencl.spir.version = !{!2}
!opencl.ocl.version = !{!2}

!0 = !{i32 2, i32 2}
!1 = !{i32 3, i32 102000}
!2 = !{i32 1, i32 2}
!3 = !{!4}
!4 = !{i32 6442, i32 0, i32 0, i32 0}
