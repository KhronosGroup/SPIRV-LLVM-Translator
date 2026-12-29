; RUN: llvm-as %s -o %t.bc
; RUN: llvm-spirv %t.bc -spirv-ext=+SPV_INTEL_function_pointers -o %t.spv
; RUN: spirv-val %t.spv
; RUN: llvm-spirv %t.spv -to-text -o - | FileCheck %s --check-prefixes=CHECK-SPIRV,CHECK-SPIRV-TYPED
; RUN: llvm-spirv -r %t.spv -o - | llvm-dis | FileCheck %s --check-prefix=CHECK-LLVM

; RUN: llvm-spirv %t.bc -spirv-ext=+SPV_INTEL_function_pointers,+SPV_KHR_untyped_pointers -o %t.u.spv
; RUN: spirv-val %t.u.spv
; RUN: llvm-spirv %t.u.spv -to-text -o - | FileCheck %s --check-prefixes=CHECK-SPIRV,CHECK-SPIRV-UNTYPED
; RUN: llvm-spirv -r %t.u.spv -o - | llvm-dis | FileCheck %s --check-prefix=CHECK-LLVM

target triple = "spir64"

; CHECK-SPIRV: Name [[#ARR:]] "arr"
; CHECK-SPIRV: TypeFunction [[#FN_TY:]]
; CHECK-SPIRV-TYPED: TypePointer [[#FN_PTR_TY:]] [[#]] [[#FN_TY]]
; CHECK-SPIRV-UNTYPED: TypeUntypedPointerKHR [[#FN_PTR_TY:]]
; CHECK-SPIRV: TypeArray [[#ARR_TY:]] [[#FN_PTR_TY]]
; CHECK-SPIRV: TypePointer [[#ARR_PTR_TY:]] 5 [[#ARR_TY]]
; CHECK-SPIRV: ConstantFunctionPointerINTEL [[#FN_PTR_TY]] [[#F1:]]
; CHECK-SPIRV: ConstantFunctionPointerINTEL [[#FN_PTR_TY]] [[#F2:]]
; CHECK-SPIRV: ConstantComposite [[#ARR_TY]] [[#INIT:]] [[#F1]] [[#F2]]
; CHECK-SPIRV: Variable [[#ARR_PTR_TY]] [[#ARR]] 5 [[#INIT]]

; CHECK-LLVM: @arr = addrspace(1) global [2 x ptr] [ptr @f1, ptr @f2]
; CHECK-LLVM: @nested = addrspace(1) global [2 x [1 x ptr]] {{\[}}[1 x ptr] [ptr @f1], [1 x ptr] zeroinitializer]

@arr = addrspace(1) global [2 x ptr] [ptr @f1, ptr @f2]
@nested = addrspace(1) global [2 x [1 x ptr]] [[1 x ptr] [ptr @f1], [1 x ptr] zeroinitializer]

define spir_func i32 @f1(i32 %x) {
  ret i32 %x
}

define spir_func i32 @f2(i32 %x) {
  ret i32 %x
}
