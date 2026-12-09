; Extract and insert a component of a cooperative matrix of i4 by value, so the
; access chain the translator emits points to the i4 component.

; RUN: llvm-spirv %s --spirv-ext=+SPV_KHR_cooperative_matrix,+SPV_INTEL_int4 -o %t.spv
; RUN: llvm-spirv %t.spv -to-text -o %t.spt
; RUN: FileCheck < %t.spt %s --check-prefixes=CHECK-SPIRV,CHECK-SPIRV-TYPED-PTR
; RUN: %if spirv-tools %{ spirv-val %t.spv %}

; RUN: llvm-spirv -r %t.spv -o %t.rev.bc
; RUN: llvm-dis < %t.rev.bc | FileCheck %s --check-prefix=CHECK-LLVM

; RUN: llvm-spirv %s --spirv-ext=+SPV_KHR_cooperative_matrix,+SPV_INTEL_int4,+SPV_KHR_untyped_pointers -o %t.spv
; RUN: llvm-spirv %t.spv -to-text -o %t.spt
; RUN: FileCheck < %t.spt %s --check-prefixes=CHECK-SPIRV,CHECK-SPIRV-UNTYPED-PTR
; RUN: %if spirv-tools %{ spirv-val %t.spv %}

; CHECK-SPIRV-NOT: LinkageAttributes {{.*}} Import
; CHECK-SPIRV-DAG: TypeInt [[#Int4:]] 4 0
; CHECK-SPIRV-DAG: TypeCooperativeMatrixKHR [[#Matrix:]] [[#Int4]]
; CHECK-SPIRV-DAG: TypePointer [[#MatrixPtr:]] 7 [[#Matrix]]
; CHECK-SPIRV-TYPED-PTR-DAG: TypePointer [[#Int4Ptr:]] 7 [[#Int4]]
; CHECK-SPIRV-UNTYPED-PTR-DAG: TypeUntypedPointerKHR [[#Ptr:]] 7

; CHECK-SPIRV: Function
; CHECK-SPIRV: Variable [[#MatrixPtr]] [[#ExtractVar:]] 7
; CHECK-SPIRV: Variable [[#MatrixPtr]] [[#InsertVar:]] 7
; CHECK-SPIRV: Store [[#ExtractVar]] [[#M:]]
; CHECK-SPIRV-TYPED-PTR: AccessChain [[#Int4Ptr]] [[#Elem:]] [[#ExtractVar]] [[#I:]]
; CHECK-SPIRV-UNTYPED-PTR: UntypedAccessChainKHR [[#Ptr]] [[#Elem:]] [[#Matrix]] [[#ExtractVar]] [[#I:]]
; CHECK-SPIRV: Load [[#Int4]] [[#Val:]] [[#Elem]]
; CHECK-SPIRV: BitwiseXor [[#Int4]] [[#New:]] [[#Val]]
; CHECK-SPIRV: Store [[#InsertVar]] [[#M]]
; CHECK-SPIRV-TYPED-PTR: AccessChain [[#Int4Ptr]] [[#Elem2:]] [[#InsertVar]] [[#I]]
; CHECK-SPIRV-UNTYPED-PTR: UntypedAccessChainKHR [[#Ptr]] [[#Elem2:]] [[#Matrix]] [[#InsertVar]] [[#I]]
; CHECK-SPIRV: Store [[#Elem2]] [[#New]]
; CHECK-SPIRV: Load [[#Matrix]] [[#]] [[#InsertVar]]

; CHECK-LLVM-NOT: CooperativeMatrix{{Extract|Insert}}Element
; CHECK-LLVM: [[ELEM:%[A-Za-z0-9.]+]] = call spir_func ptr @_Z19__spirv_AccessChain
; CHECK-LLVM: [[VAL:%[A-Za-z0-9.]+]] = load i4, ptr [[ELEM]]
; CHECK-LLVM: [[NEW:%[A-Za-z0-9.]+]] = xor i4 [[VAL]], 1
; CHECK-LLVM: [[ELEM2:%[A-Za-z0-9.]+]] = call spir_func ptr @_Z19__spirv_AccessChain
; CHECK-LLVM: store i4 [[NEW]], ptr [[ELEM2]]

target datalayout = "e-i64:64-v16:16-v24:32-v32:32-v48:64-v96:128-v192:256-v256:256-v512:512-v1024:1024-n8:16:32:64"
target triple = "spir64-unknown-unknown"

; Flip bit 0 of component I.
define spir_func target("spirv.CooperativeMatrixKHR", i4, 3, 8, 64, 0) @flip(target("spirv.CooperativeMatrixKHR", i4, 3, 8, 64, 0) %M, i64 %I) {
entry:
  %Val = call spir_func zeroext i4 @_Z47__builtin_spirv_CooperativeMatrixExtractElementIDU4_N4sycl3_V13ext6oneapi12experimental10fp4_e2m1_xILm2EEELm8ELm64ELN5__spv9MatrixUseE0ELNS8_5Scope4FlagE3EET_PNS8_28__spirv_CooperativeMatrixKHRIT0_XT4_EXT1_EXT2_EXT3_EEEm(target("spirv.CooperativeMatrixKHR", i4, 3, 8, 64, 0) %M, i64 %I)
  %New = xor i4 %Val, 1
  %Res = call spir_func target("spirv.CooperativeMatrixKHR", i4, 3, 8, 64, 0) @_Z46__builtin_spirv_CooperativeMatrixInsertElementIDU4_N4sycl3_V13ext6oneapi12experimental10fp4_e2m1_xILm2EEELm8ELm64ELN5__spv9MatrixUseE0ELNS8_5Scope4FlagE3EEPNS8_28__spirv_CooperativeMatrixKHRIT0_XT4_EXT1_EXT2_EXT3_EEESF_mT_(target("spirv.CooperativeMatrixKHR", i4, 3, 8, 64, 0) %M, i64 %I, i4 zeroext %New)
  ret target("spirv.CooperativeMatrixKHR", i4, 3, 8, 64, 0) %Res
}

declare spir_func zeroext i4 @_Z47__builtin_spirv_CooperativeMatrixExtractElementIDU4_N4sycl3_V13ext6oneapi12experimental10fp4_e2m1_xILm2EEELm8ELm64ELN5__spv9MatrixUseE0ELNS8_5Scope4FlagE3EET_PNS8_28__spirv_CooperativeMatrixKHRIT0_XT4_EXT1_EXT2_EXT3_EEEm(target("spirv.CooperativeMatrixKHR", i4, 3, 8, 64, 0), i64)

declare spir_func target("spirv.CooperativeMatrixKHR", i4, 3, 8, 64, 0) @_Z46__builtin_spirv_CooperativeMatrixInsertElementIDU4_N4sycl3_V13ext6oneapi12experimental10fp4_e2m1_xILm2EEELm8ELm64ELN5__spv9MatrixUseE0ELNS8_5Scope4FlagE3EEPNS8_28__spirv_CooperativeMatrixKHRIT0_XT4_EXT1_EXT2_EXT3_EEESF_mT_(target("spirv.CooperativeMatrixKHR", i4, 3, 8, 64, 0), i64, i4)
